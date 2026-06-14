# frozen_string_literal: true

# Строим календарь задач на временнОе окно - берем повторяющееся расписание и добавляем изменения,
# если они есть — показываем измененную задачу, если нет, то стандартную
module TaskOccurrences
  class WindowQuery
    MAX_WINDOW_DAYS = Recurrence::Expander::MAX_WINDOW_DAYS

    class WindowTooLarge < StandardError; end

    def initialize(scope:, from:, to:, statuses: nil)
      @scope = scope
      @from = from
      @to = to
      @statuses = Array(statuses).compact_blank.presence
    end

    def call
      validate_window!

      tasks = @scope.active_between(@from, @to).to_a
      overrides = load_overrides(tasks)

      occurrences = tasks.flat_map do |task|
        by_date = overrides.fetch(task.id, {})
        Recurrence::Expander.new(task).dates_between(@from, @to).map do |date|
          by_date[date] || build_virtual(task, date)
        end
      end

      occurrences = occurrences.select { |o| @statuses.include?(o.status) } if @statuses
      occurrences.sort_by { |o| [ o.effective_scheduled_at, o.task_id ] }
    end

    private

    def validate_window!
      raise ArgumentError, "начало и конец даты обязательные поля!" if @from.nil? || @to.nil?
      raise ArgumentError, "начало даты должно быть равно или меньше конечной даты!" if @from > @to
      raise WindowTooLarge, "диапазон дат не должен превышать #{MAX_WINDOW_DAYS} дней" if (@to - @from).to_i > MAX_WINDOW_DAYS
    end

    def load_overrides(tasks)
      TaskOccurrence
        .where(task_id: tasks.map(&:id), occurrence_date: @from..@to)
        .group_by(&:task_id)
        .transform_values { |rows| rows.index_by(&:occurrence_date) }
    end

    def build_virtual(task, date)
      task.task_occurrences.new(occurrence_date: date, status: task.default_status)
    end
  end
end
