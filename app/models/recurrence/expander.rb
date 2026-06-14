# frozen_string_literal: true

# Модуль позволяет поддерживать повторяеомсть задач на конкретные даты в окне,
# в бд ничего заранее не пишется, даты считаются в реалтайиме и ограничены окном

module Recurrence
  class Expander
    MAX_WINDOW_DAYS = 366

    TYPES = %w[none daily monthly specific_dates even_days odd_days].freeze

    def initialize(task)
      @task = task
    end

    # создаем массив с датами, в которые задача должна выполняться
    # с учетом ограничением дат самой задачи (starts_on, ends_on)
    def dates_between(from, to)
      window_from = [ from, @task.starts_on ].max
      window_to   = @task.ends_on ? [ to, @task.ends_on ].min : to
      return [] if window_from > window_to

      send("expand_#{@task.recurrence_type}", window_from, window_to).sort
    end

    private

    def expand_none(from, to)
      @task.starts_on.between?(from, to) ? [ @task.starts_on ] : []
    end

    def expand_daily(from, to)
      interval = [ @task.recurrence_interval, 1 ].max
      offset = (from - @task.starts_on).to_i % interval
      first = offset.zero? ? from : from + (interval - offset)
      (first..to).step(interval).to_a
    end

    def expand_monthly(from, to)
      days = Array(@task.recurrence_config["days"]).map(&:to_i).uniq
      each_month(from, to).flat_map do |month_start|
        days.filter_map do |day|
          next if day < 1 || day > Date.new(month_start.year, month_start.month, -1).day
          date = Date.new(month_start.year, month_start.month, day)
          date if date.between?(from, to)
        end
      end
    end

    def expand_specific_dates(from, to)
      Array(@task.recurrence_config["dates"]).filter_map do |raw|
        date = raw.is_a?(Date) ? raw : Date.parse(raw.to_s)
        date if date.between?(from, to)
      rescue Date::Error
        nil
      end
    end

    def expand_even_days(from, to)
      (from..to).select { |d| d.day.even? }
    end

    def expand_odd_days(from, to)
      (from..to).select { |d| d.day.odd? }
    end

    def each_month(from, to)
      months = []
      cursor = from.beginning_of_month
      while cursor <= to
        months << cursor
        cursor = cursor.next_month
      end
      months
    end
  end
end
