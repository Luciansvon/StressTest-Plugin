# frozen_string_literal: true

require 'json'
require 'sketchup.rb'
require_relative 'board_dimensions'

module Luciansvon
  module StressTest
    # Manages the StressTest UI::HtmlDialog side panel and keeps selection
    # dimensions synchronized in real time using a Sketchup::SelectionObserver.
    module PanelDialog
      class SelectionListener < Sketchup::SelectionObserver
        def onSelectionBulkChange(_selection)
          PanelDialog.refresh
        rescue StandardError
          nil
        end

        def onSelectionCleared(_selection)
          PanelDialog.refresh
        rescue StandardError
          nil
        end

        def onSelectionAdded(_selection, _entity)
          PanelDialog.refresh
        rescue StandardError
          nil
        end

        def onSelectionRemoved(_selection, _entity)
          PanelDialog.refresh
        rescue StandardError
          nil
        end
      end

      module_function

      def show_or_refresh
        if @dialog && @dialog.visible?
          @dialog.bring_to_front
          attach_observer
          refresh
          return @dialog
        end

        @dialog = build_dialog
        @dialog.show
        attach_observer
        @dialog
      end

      def refresh
        return nil unless @dialog && @dialog.visible?

        model = Sketchup.active_model
        attach_observer if model && @observed_model != model
        payload = if model.nil?
                    {
                      ok: false,
                      reason: 'no_model',
                      badge_text: 'Belum Ada Model',
                      title: 'Tidak ada model SketchUp aktif',
                      hint: 'Buka atau buat model papan terlebih dahulu untuk memeriksa ukuran.'
                    }
                  else
                    BoardDimensions.inspect_selection(model.selection, model: model)
                  end

        @dialog.execute_script("window.StressTestPanel && window.StressTestPanel.render(#{JSON.generate(payload)});")
        payload
      end

      def build_dialog
        dialog = UI::HtmlDialog.new(
          dialog_title: 'StressTest',
          preferences_key: 'Luciansvon.StressTest.Panel',
          scrollable: true,
          resizable: true,
          width: 344,
          height: 630,
          min_width: 320,
          min_height: 520,
          style: UI::HtmlDialog::STYLE_UTILITY
        )
        dialog.set_file(File.join(__dir__, 'ui', 'panel.html'))
        dialog.add_action_callback('ready') { |_context| refresh }
        dialog.add_action_callback('refresh') { |_context| refresh }
        dialog.set_on_closed do
          detach_observer
          @dialog = nil
        end
        dialog
      end
      private_class_method :build_dialog

      def attach_observer
        model = Sketchup.active_model
        return if model.nil?
        return if @observer && @observed_model == model

        detach_observer
        @observer = SelectionListener.new
        model.selection.add_observer(@observer)
        @observed_model = model
      end
      private_class_method :attach_observer

      def detach_observer
        return unless @observer

        @observed_model.selection.remove_observer(@observer) if @observed_model&.valid?
      rescue StandardError
        nil
      ensure
        @observer = nil
        @observed_model = nil
      end
      private_class_method :detach_observer
    end
  end
end
