# frozen_string_literal: true

require_relative 'board_dimensions'

module Luciansvon
  module StressTest
    # Manages permanent group/component naming and dimension-based duplicate
    # auto-numbering ("Part A", "Part A-1", "Part A-2", ...) in SketchUp.
    module GroupNaming
      module_function

      def collect_parts(model)
        return [] if model.nil?

        entities = model.active_entities
        return [] if entities.nil?

        parts = []
        entities.each do |entity|
          next unless valid_part_entity?(entity)

          measured = BoardDimensions.measure_entity(entity)
          bb = entity.bounds
          pid = entity.persistent_id
          display_kind = entity.is_a?(Sketchup::ComponentInstance) ? 'Komponen' : 'Grup'

          parts << {
            entity: entity,
            pid: pid,
            kind: measured[:kind],
            display_kind: display_kind,
            name: measured[:name],
            has_name: !measured[:name].empty?,
            size_key: BoardDimensions.size_key_for(measured),
            dimensions_label: BoardDimensions.format_dimensions_label(measured),
            sort_key: [
              bb.min.x.to_f.round(2),
              bb.min.y.to_f.round(2),
              bb.min.z.to_f.round(2),
              pid
            ]
          }
        end

        parts.sort_by { |part| part[:sort_key] }
      end

      def valid_part_entity?(entity)
        return false unless entity.is_a?(Sketchup::Group) || entity.is_a?(Sketchup::ComponentInstance)
        return false unless entity.valid?
        return false if entity.respond_to?(:deleted?) && entity.deleted?

        !entity.definition.bounds.empty?
      end

      def normalize_name(raw_name)
        raw_name.to_s.strip.gsub(/\s+/, ' ')
      end

      def parse_numbered_name(name)
        match = /\A(.+)-([1-9]\d*)\z/.match(name.to_s)
        return [name.to_s, nil] unless match

        [match[1], match[2].to_i]
      end

      def next_available_suffix(base_name, used_keys)
        index = 1
        loop do
          candidate = "#{base_name}-#{index}"
          key = candidate.downcase
          unless used_keys[key]
            used_keys[key] = true
            return candidate
          end
          index += 1
        end
      end

      def next_auto_base_name(used_keys)
        index = 1
        loop do
          candidate = "Part #{index}"
          prefix = "#{candidate.downcase}-"
          taken = used_keys[candidate.downcase] || used_keys.keys.any? { |k| k.start_with?(prefix) }
          unless taken
            used_keys[candidate.downcase] = true
            return candidate
          end
          index += 1
        end
      end

      def rename_entity_with_duplicates(model, target_entity, raw_new_name)
        return { ok: false, kind: 'warn', message: 'Tidak ada model SketchUp aktif.' } if model.nil?
        unless valid_part_entity?(target_entity)
          return { ok: false, kind: 'warn', message: 'Pilih satu Grup atau Komponen yang valid terlebih dahulu.' }
        end

        new_name = normalize_name(raw_new_name)
        return { ok: false, kind: 'warn', message: 'Nama bagian tidak boleh kosong.' } if new_name.empty?

        all_parts = collect_parts(model)
        target_part = all_parts.find { |part| part[:pid] == target_entity.persistent_id }
        unless target_part
          return {
            ok: false,
            kind: 'warn',
            message: 'Bagian yang dipilih berada di luar konteks aktif atau tidak memiliki geometri.'
          }
        end

        changes = plan_rename_changes(all_parts, target_part, new_name)
        if changes.empty?
          return {
            ok: true,
            kind: 'info',
            renamed_count: 0,
            duplicate_count: 0,
            assigned_names: [],
            message: "Nama \"#{new_name}\" sudah sesuai (tidak ada duplikat baru untuk dirapikan)."
          }
        end

        apply_name_changes(model, 'StressTest: Namai Grup', changes)

        dup_changes = changes.reject { |item| item[:pid] == target_part[:pid] }
        message = format_rename_feedback(new_name, dup_changes)
        {
          ok: true,
          kind: 'ok',
          renamed_count: changes.size,
          duplicate_count: dup_changes.size,
          assigned_names: changes.map { |item| item[:to] },
          message: message
        }
      end

      def auto_organize_duplicates(model, fill_unnamed: false)
        return { ok: false, kind: 'warn', message: 'Tidak ada model SketchUp aktif.' } if model.nil?

        all_parts = collect_parts(model)
        if all_parts.empty?
          return { ok: true, kind: 'info', renamed_count: 0, changes: [], message: 'Belum ada Grup atau Komponen di model aktif.' }
        end

        changes = plan_duplicate_organization(all_parts, fill_unnamed: fill_unnamed)
        if changes.empty?
          empty_msg = if fill_unnamed
                        'Semua bagian di model sudah memiliki nama rapi.'
                      else
                        'Tidak ada duplikat yang perlu dirapikan. Namai 1 bagian dulu atau klik Namai Cepat.'
                      end
          return { ok: true, kind: 'info', renamed_count: 0, changes: [], message: empty_msg }
        end

        op_label = fill_unnamed ? 'StressTest: Namai Cepat Grup' : 'StressTest: Rapikan Nama Duplikat'
        apply_name_changes(model, op_label, changes)

        msg = if fill_unnamed
                "Berhasil menamai #{changes.size} bagian secara otomatis berbasis ukuran. Bisa dibatalkan lewat Ctrl+Z."
              else
                "Berhasil merapikan #{changes.size} nama bagian duplikat berbasis ukuran. Bisa dibatalkan lewat Ctrl+Z."
              end

        {
          ok: true,
          kind: 'ok',
          renamed_count: changes.size,
          changes: changes.map { |item| { pid: item[:pid], from: item[:from], to: item[:to] } },
          message: msg
        }
      end

      def model_parts_summary(model, selected_pid: nil)
        all_parts = collect_parts(model)
        size_counts = Hash.new(0)
        name_counts_by_size = Hash.new(0)

        all_parts.each do |part|
          size_counts[part[:size_key]] += 1
          name_counts_by_size[[part[:size_key], part[:name].downcase]] += 1 if part[:has_name]
        end

        pending_changes = plan_duplicate_organization(all_parts, fill_unnamed: false)
        selected_part = selected_pid ? all_parts.find { |part| part[:pid] == selected_pid } : nil
        same_size_others = if selected_part
                             all_parts.select { |part| part[:size_key] == selected_part[:size_key] && part[:pid] != selected_part[:pid] }
                           else
                             []
                           end

        auto_match_count = count_auto_followers(selected_part, same_size_others)

        parts_payload = all_parts.map do |part|
          dup_name = part[:has_name] && name_counts_by_size[[part[:size_key], part[:name].downcase]] > 1
          {
            pid: part[:pid],
            name: part[:name],
            has_name: part[:has_name],
            display_kind: part[:display_kind],
            dimensions_label: part[:dimensions_label],
            size_key: part[:size_key],
            same_size_total: size_counts[part[:size_key]],
            is_selected: !selected_pid.nil? && part[:pid] == selected_pid,
            is_duplicate_name: dup_name
          }
        end

        {
          total_count: all_parts.size,
          unnamed_count: all_parts.count { |part| !part[:has_name] },
          duplicate_pending_count: pending_changes.size,
          selected_same_size_count: same_size_others.size,
          selected_same_size_auto_count: auto_match_count,
          parts: parts_payload
        }
      end

      def select_part_by_pid(model, raw_pid)
        return false if model.nil? || model.active_entities.nil?

        target_pid = raw_pid.to_i
        return false if target_pid <= 0

        target = model.active_entities.find do |entity|
          valid_part_entity?(entity) && entity.persistent_id == target_pid
        end
        return false unless target

        model.selection.clear
        model.selection.add(target)
        true
      end

      def plan_rename_changes(all_parts, target_part, new_name)
        old_name = target_part[:name]
        same_size_others = all_parts.select do |part|
          part[:size_key] == target_part[:size_key] && part[:pid] != target_part[:pid]
        end

        parsed_base, parsed_idx = parse_numbered_name(new_name)
        manual_numbered_member = !parsed_idx.nil? && same_size_others.any? { |part| part[:name].casecmp?(parsed_base) }

        planned_names = {}
        all_parts.each { |part| planned_names[part[:pid]] = part[:name] }

        changes = []
        if target_part[:name] != new_name
          changes << { entity: target_part[:entity], pid: target_part[:pid], from: target_part[:name], to: new_name }
          planned_names[target_part[:pid]] = new_name
        end

        return changes if manual_numbered_member

        migrated_pids = {}
        _, old_idx = parse_numbered_name(old_name)
        if !old_name.empty? && old_idx.nil? && !old_name.casecmp?(new_name)
          child_pattern = /\A#{Regexp.escape(old_name)}-([1-9]\d*)\z/i
          children = same_size_others.filter_map do |part|
            match = child_pattern.match(part[:name])
            match ? [part, match[1].to_i] : nil
          end.sort_by { |pair| pair[1] }

          if children.any?
            children.each { |pair| migrated_pids[pair[0][:pid]] = true }
            excluded_for_case_a = {}
            migrated_pids.each_key { |pid| excluded_for_case_a[pid] = true }
            same_size_others.each do |sibling|
              excluded_for_case_a[sibling[:pid]] = true if sibling[:name].empty? || sibling[:name].casecmp?(new_name)
            end

            used_keys = build_used_keys(planned_names, excluded_pids: excluded_for_case_a)
            used_keys[new_name.downcase] = true

            children.each do |child, orig_idx|
              preferred = "#{new_name}-#{orig_idx}"
              assigned = if used_keys[preferred.downcase]
                           next_available_suffix(new_name, used_keys)
                         else
                           used_keys[preferred.downcase] = true
                           preferred
                         end
              if child[:name] != assigned
                changes << { entity: child[:entity], pid: child[:pid], from: child[:name], to: assigned }
              end
              planned_names[child[:pid]] = assigned
            end
          end
        end

        eligible_siblings = same_size_others.select do |sibling|
          !migrated_pids[sibling[:pid]] && (sibling[:name].empty? || sibling[:name].casecmp?(new_name))
        end

        if eligible_siblings.any?
          excluded_for_case_b = {}
          eligible_siblings.each { |sibling| excluded_for_case_b[sibling[:pid]] = true }
          used_keys = build_used_keys(planned_names, excluded_pids: excluded_for_case_b)
          used_keys[new_name.downcase] = true

          eligible_siblings.each do |sibling|
            assigned = next_available_suffix(new_name, used_keys)
            if sibling[:name] != assigned
              changes << { entity: sibling[:entity], pid: sibling[:pid], from: sibling[:name], to: assigned }
            end
            planned_names[sibling[:pid]] = assigned
          end
        end

        changes
      end
      private_class_method :plan_rename_changes

      def plan_duplicate_organization(all_parts, fill_unnamed:)
        groups_by_size = all_parts.group_by { |part| part[:size_key] }
        changes = []
        reserved = {}
        assigned_map = {}
        dup_queue = []

        # Pass 1: Keep the first instance of each unique name per size group,
        # and queue exact same-name duplicates for numbered suffixes.
        groups_by_size.each_value do |group_parts|
          seen_in_group = {}
          group_parts.each do |part|
            next unless part[:has_name]

            key = part[:name].downcase
            if seen_in_group[key]
              dup_queue << [part, parse_numbered_name(part[:name]).first]
            else
              seen_in_group[key] = true
              reserved[key] = true
              assigned_map[part[:pid]] = part[:name]
            end
          end
        end

        dup_queue.each do |part, base_name|
          assigned = next_available_suffix(base_name, reserved)
          assigned_map[part[:pid]] = assigned
          changes << { entity: part[:entity], pid: part[:pid], from: part[:name], to: assigned }
        end

        # Pass 2: Unnamed parts in a size group that already has at least one named part.
        groups_by_size.each_value do |group_parts|
          unnamed = group_parts.reject { |part| part[:has_name] }
          next if unnamed.empty?

          primary_base = find_primary_base_name(group_parts, assigned_map)
          next if primary_base.nil?

          unnamed.each do |part|
            assigned = next_available_suffix(primary_base, reserved)
            assigned_map[part[:pid]] = assigned
            changes << { entity: part[:entity], pid: part[:pid], from: part[:name], to: assigned }
          end
        end

        return changes unless fill_unnamed

        # Pass 3: Remaining size groups where all parts are still unnamed.
        groups_by_size.each_value do |group_parts|
          remaining = group_parts.select { |part| !part[:has_name] && !assigned_map.key?(part[:pid]) }
          next if remaining.empty?

          base_name = next_auto_base_name(reserved)
          first_part = remaining.first
          assigned_map[first_part[:pid]] = base_name
          changes << { entity: first_part[:entity], pid: first_part[:pid], from: first_part[:name], to: base_name }

          remaining.drop(1).each do |part|
            assigned = next_available_suffix(base_name, reserved)
            assigned_map[part[:pid]] = assigned
            changes << { entity: part[:entity], pid: part[:pid], from: part[:name], to: assigned }
          end
        end

        changes
      end
      private_class_method :plan_duplicate_organization

      def find_primary_base_name(group_parts, assigned_map)
        named_values = group_parts.filter_map { |part| assigned_map[part[:pid]] }
        return nil if named_values.empty?

        unnumbered = named_values.find { |val| parse_numbered_name(val).last.nil? }
        return unnumbered unless unnumbered.nil?

        parse_numbered_name(named_values.first).first
      end
      private_class_method :find_primary_base_name

      def build_used_keys(planned_names, excluded_pids:)
        used = {}
        planned_names.each do |pid, val|
          next if excluded_pids[pid]

          cleaned = val.to_s.strip
          next if cleaned.empty?

          used[cleaned.downcase] = true
        end
        used
      end
      private_class_method :build_used_keys

      def count_auto_followers(selected_part, same_size_others)
        return 0 if selected_part.nil? || same_size_others.empty?

        unless selected_part[:has_name]
          return same_size_others.count { |part| !part[:has_name] }
        end

        sel_name = selected_part[:name]
        _, sel_idx = parse_numbered_name(sel_name)
        child_pattern = sel_idx.nil? ? /\A#{Regexp.escape(sel_name)}-[1-9]\d*\z/i : nil

        same_size_others.count do |part|
          !part[:has_name] ||
            part[:name].casecmp?(sel_name) ||
            (!child_pattern.nil? && child_pattern.match?(part[:name]))
        end
      end
      private_class_method :count_auto_followers

      def apply_name_changes(model, operation_name, changes)
        model.start_operation(operation_name, true)
        begin
          changes.each { |item| item[:entity].name = item[:to] }
          model.commit_operation
        rescue StandardError
          model.abort_operation
          raise
        end
      end
      private_class_method :apply_name_changes

      def format_rename_feedback(new_name, dup_changes)
        if dup_changes.empty?
          "Tersimpan sebagai \"#{new_name}\". Bisa dibatalkan lewat Ctrl+Z."
        elsif dup_changes.size == 1
          "Tersimpan: \"#{new_name}\" dan 1 bagian berukuran sama (\"#{dup_changes.first[:to]}\"). Bisa dibatalkan lewat Ctrl+Z."
        else
          "Tersimpan: \"#{new_name}\" dan #{dup_changes.size} bagian berukuran sama " \
            "(\"#{dup_changes.first[:to]}\" s.d. \"#{dup_changes.last[:to]}\"). Bisa dibatalkan lewat Ctrl+Z."
        end
      end
      private_class_method :format_rename_feedback
    end
  end
end
