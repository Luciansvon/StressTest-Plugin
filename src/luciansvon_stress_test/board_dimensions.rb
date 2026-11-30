# frozen_string_literal: true

module Luciansvon
  module StressTest
    # Validates the active selection and reads board dimensions in millimeters
    # from the object's local bounding box multiplied by instance axis scales.
    module BoardDimensions
      INCH_TO_MM = 25.4

      module_function

      def inspect_selection(selection)
        if selection.nil? || selection.empty?
          return failure(
            :empty,
            "Belum ada objek yang dipilih.\n\n" \
            'Pilih tepat satu Group atau Component terlebih dahulu, lalu klik Cek Dimensi.'
          )
        end

        if selection.length > 1
          return failure(
            :multiple,
            "Terlalu banyak objek yang dipilih (#{selection.length} objek).\n\n" \
            'Pilih tepat satu Group atau Component saja, lalu klik Cek Dimensi.'
          )
        end

        entity = selection.first
        unless entity.is_a?(Sketchup::Group) || entity.is_a?(Sketchup::ComponentInstance)
          return failure(
            :invalid_type,
            "Pilihan bukan Group atau Component.\n\n" \
            'Pilih tepat satu Group atau Component utuh (bukan garis atau bidang lepas), lalu klik Cek Dimensi.'
          )
        end

        if entity.definition.bounds.empty?
          return failure(
            :empty_geometry,
            "Group atau Component yang dipilih tidak memiliki geometri.\n\n" \
            'Pilih objek yang berisi bentuk untuk diukur.'
          )
        end

        measured = measure_entity(entity)
        measured.merge(ok: true, message: format_result_message(measured))
      end

      def measure_entity(entity)
        bounds = entity.definition.bounds
        local_x = (bounds.max.x - bounds.min.x).abs.to_f
        local_y = (bounds.max.y - bounds.min.y).abs.to_f
        local_z = (bounds.max.z - bounds.min.z).abs.to_f

        # Read axis scale factors from the 4x4 column-major matrix, accounting for m[15].
        m = entity.transformation.to_a
        w = m[15].to_f
        w_abs = w.zero? ? 1.0 : w.abs
        scale_x = Math.sqrt(m[0]**2 + m[1]**2 + m[2]**2) / w_abs
        scale_y = Math.sqrt(m[4]**2 + m[5]**2 + m[6]**2) / w_abs
        scale_z = Math.sqrt(m[8]**2 + m[9]**2 + m[10]**2) / w_abs

        x_mm = local_x * scale_x * INCH_TO_MM
        y_mm = local_y * scale_y * INCH_TO_MM
        z_mm = local_z * scale_z * INCH_TO_MM

        panjang_mm, lebar_mm, tebal_mm = [x_mm, y_mm, z_mm].sort.reverse

        kind = entity.is_a?(Sketchup::ComponentInstance) ? 'Component' : 'Group'
        name = entity.name.to_s.strip
        name = entity.definition.name.to_s.strip if name.empty? && entity.is_a?(Sketchup::ComponentInstance)

        {
          kind: kind,
          name: name,
          panjang_mm: panjang_mm,
          lebar_mm: lebar_mm,
          tebal_mm: tebal_mm,
          local_xyz_mm: [x_mm, y_mm, z_mm]
        }
      end

      def format_mm(value_mm)
        rounded = value_mm.to_f.round(2)
        rounded = 0.0 if rounded.zero?
        formatted = format('%.2f', rounded).sub(/0+\z/, '').sub(/\.\z/, '')
        "#{formatted} mm"
      end

      def format_result_message(result)
        name = result[:name].to_s.strip
        header = if name.empty?
                   "Dimensi papan terpilih (#{result[:kind]}):"
                 else
                   "Dimensi papan terpilih (#{result[:kind]}: #{name}):"
                 end

        "#{header}\n\n" \
          "Panjang : #{format_mm(result[:panjang_mm])}\n" \
          "Lebar   : #{format_mm(result[:lebar_mm])}\n" \
          "Tebal   : #{format_mm(result[:tebal_mm])}"
      end

      def failure(reason, message)
        { ok: false, reason: reason, message: message }
      end
      private_class_method :failure
    end
  end
end
