# frozen_string_literal: true

module RecordingStudioSupport
  module Admin
    module Widgets
      METRIC_PARAMS = { site_authorized: true, scope: :site }.freeze

      module_function

      def metric_value(identifier, admin_context)
        RecordingStudioMetrics::Admin.scalar_value(
          identifier,
          admin_context: admin_context,
          **METRIC_PARAMS
        )
      end

      def metric_series(identifier, admin_context, **params)
        XySeries.from(
          RecordingStudioMetrics::Admin.chart_series(
            identifier,
            admin_context: admin_context,
            **METRIC_PARAMS.merge(params)
          )
        )
      end

      PAGE_COUNT = RecordingStudioAdmin::Widget.new("widgets.support.page_count") do
        type :number
        title "Support pages"
        value { Queries.kept_page_recordings.count }
        hide_change
        hide_period
      end

      OLDEST_OPEN_AGE = RecordingStudioAdmin::Widget.new("widgets.support.oldest_open_age") do
        type :number
        title "Oldest open ticket"
        info "How long the oldest open ticket has been waiting. 0 when no tickets are open."
        hide_change
        hide_period
        blast_radius :site
        metadata unit_label: "days"
        value do |context|
          seconds = Widgets.metric_value("support_tickets.oldest_open_age", context)
          DurationAxis.axis_number((seconds || 0).to_f / 86_400)
        end
        link_to { OpenTicketsScreen.path }
        link_label "Open tickets"
      end

      AVG_TIME_TO_RESOLVE = RecordingStudioAdmin::Widget.new("widgets.support.avg_time_to_resolve") do
        type :chart
        chart_type :line
        title "Time to close"
        info "Mean time from open to resolved, by the day they closed. Minutes, hours, or days."
        hide_change
        hide_period
        blast_radius :site
        series { |context| DurationAxis.series("support_tickets.avg_time_to_resolve", context) }
        chart_options do
          { xaxis: { labels: { show: false } }, yaxis: { min: 0, forceNiceScale: true, decimalsInFloat: 1 } }
        end
        link_to { TimeToCloseScreen.path }
        link_label "Time to close"
      end

      PAGE_VIEWS = RecordingStudioAdmin::Widget.new("widgets.support.page_views") do
        type :chart
        chart_type :line
        title "Help page views"
        info "Each page open counts once. Not unique people."
        hide_change
        hide_period
        blast_radius :site
        series { |context| Widgets.metric_series("support_page_views.over_time", context) }
        chart_options { { xaxis: { labels: { show: false } } } }
        link_to { HelpPageViewsScreen.path }
        link_label "Help page views"
      end

      ALL = [
        PAGE_COUNT,
        OLDEST_OPEN_AGE,
        AVG_TIME_TO_RESOLVE,
        PAGE_VIEWS
      ].freeze
    end
  end
end
