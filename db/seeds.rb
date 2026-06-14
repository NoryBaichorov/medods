# frozen_string_literal: true

REQUIRED_TAGS = %w[отчетность операции звонок].freeze
REQUIRED_TAGS.each do |tag_name|
  Tag.find_or_create_by!(name: tag_name) do |tag|
    tag.required = true
  end
end

%w[личное работа здоровье финансы].each do |tag_name|
  Tag.find_or_create_by!(name: tag_name, required: false)
end

def assign_tags(task, *tag_names)
  tags = Tag.where(name: tag_names)
  task.tags = tags if tags.any?
end

task_none = Task.find_or_create_by!(name: "Разовое собеседование") do |t|
  t.description = "Провести техническое интервью с кандидатом"
  t.recurrence_type = "none"
  t.starts_on = Date.tomorrow
  t.ends_on = nil
  t.scheduled_time = Time.zone.parse("11:00")
  t.default_status = "new"
  t.recurrence_interval = 1
end
assign_tags(task_none, "работа", "звонок")

task_daily = Task.find_or_create_by!(name: "Полив цветов") do |t|
  t.description = "Поливать комнатные растения"
  t.recurrence_type = "daily"
  t.recurrence_interval = 2
  t.starts_on = Date.current
  t.ends_on = Date.current + 14
  t.scheduled_time = Time.zone.parse("08:30")
  t.default_status = "new"
end
assign_tags(task_daily, "личное")

task_monthly = Task.find_or_create_by!(name: "Отчёт по расходам") do |t|
  t.description = "Сформировать финансовый отчёт"
  t.recurrence_type = "monthly"
  t.recurrence_config = { "days" => [ 5, 20 ] }
  t.starts_on = Date.current.beginning_of_month
  t.ends_on = Date.current.end_of_month + 2.months
  t.scheduled_time = Time.zone.parse("18:00")
  t.default_status = "new"
end
assign_tags(task_monthly, "отчетность", "финансы")

specific_dates = [
  (Date.current + 3).iso8601,
  (Date.current + 10).iso8601,
  (Date.current + 17).iso8601
]
task_specific = Task.find_or_create_by!(name: "Встречи с партнёрами") do |t|
  t.recurrence_type = "specific_dates"
  t.recurrence_config = { "dates" => specific_dates }
  t.starts_on = Date.current
  t.ends_on = Date.current + 20
  t.scheduled_time = Time.zone.parse("14:00")
  t.default_status = "new"
end
assign_tags(task_specific, "работа", "звонок")

task_even = Task.find_or_create_by!(name: "Прогулка в чётный день") do |t|
  t.recurrence_type = "even_days"
  t.starts_on = Date.current.beginning_of_month
  t.ends_on = Date.current.end_of_month
  t.scheduled_time = nil
  t.default_status = "new"
end
assign_tags(task_even, "здоровье")

task_odd = Task.find_or_create_by!(name: "Уборка в нечётный день") do |t|
  t.recurrence_type = "odd_days"
  t.starts_on = Date.current.beginning_of_month
  t.ends_on = Date.current.end_of_month
  t.scheduled_time = Time.zone.parse("19:00")
  t.default_status = "new"
end
assign_tags(task_odd, "личное")

task_no_time = Task.find_or_create_by!(name: "Проверить сервер") do |t|
  t.recurrence_type = "daily"
  t.recurrence_interval = 1
  t.starts_on = Date.current
  t.ends_on = Date.current + 3
  t.scheduled_time = nil
  t.default_status = "in_progress"
end
assign_tags(task_no_time, "работа", "операции")

task_infinite = Task.find_or_create_by!(name: "Пить витамины") do |t|
  t.recurrence_type = "daily"
  t.recurrence_interval = 1
  t.starts_on = Date.current - 10
  t.ends_on = nil
  t.scheduled_time = Time.zone.parse("09:00")
  t.default_status = "new"
end
assign_tags(task_infinite, "здоровье")

occurrence_date = Date.current + 1
occurrence = task_daily.occurrence_on(occurrence_date)
if occurrence && occurrence.virtual? && !TaskOccurrence.exists?(task: task_daily, occurrence_date: occurrence_date)
  TaskOccurrence.create!(
    task: task_daily,
    occurrence_date: occurrence_date,
    status: "done",
    scheduled_at: Time.zone.parse("10:00"),
    name: "Полив (срочно)",
    description: "Орхидея требует полива"
  )
end

target_day = if Date.current.day <= 20
               Date.current.change(day: 20)
else
               Date.current.next_month.change(day: 20)
end
occurrence_monthly = task_monthly.occurrence_on(target_day)
if occurrence_monthly && occurrence_monthly.virtual? && !TaskOccurrence.exists?(task: task_monthly, occurrence_date: target_day)
  TaskOccurrence.create!(
    task: task_monthly,
    occurrence_date: target_day,
    status: "new",
    name: "Ежемесячный супер-отчёт",
    description: "Включить графики и диаграммы",
    scheduled_at: Time.zone.parse("17:00")
  )
end

cancel_date = Date.current + 10
occurrence_cancel = task_specific.occurrence_on(cancel_date)
if occurrence_cancel && occurrence_cancel.virtual? && !TaskOccurrence.exists?(task: task_specific, occurrence_date: cancel_date)
  TaskOccurrence.create!(
    task: task_specific,
    occurrence_date: cancel_date,
    status: "cancelled",
    description: "Отменено по просьбе партнёра"
  )
end

even_days_in_range = (Date.current..Date.current + 5).select { |d| d.day.even? }
if even_days_in_range.any?
  even_day = even_days_in_range.first
  occurrence_even = task_even.occurrence_on(even_day)
  if occurrence_even && occurrence_even.virtual? && !TaskOccurrence.exists?(task: task_even, occurrence_date: even_day)
    TaskOccurrence.create!(
      task: task_even,
      occurrence_date: even_day,
      status: "in_progress"
    )
  end
end

past_date = Date.current - 5
occurrence_past = task_infinite.occurrence_on(past_date)
if occurrence_past && occurrence_past.virtual? && !TaskOccurrence.exists?(task: task_infinite, occurrence_date: past_date)
  TaskOccurrence.create!(
    task: task_infinite,
    occurrence_date: past_date,
    status: "done",
    description: "Выпил витамины"
  )
end

occurrence_none = task_none.occurrence_on(task_none.starts_on)
if occurrence_none && occurrence_none.virtual? && !TaskOccurrence.exists?(task: task_none, occurrence_date: task_none.starts_on)
  TaskOccurrence.create!(
    task: task_none,
    occurrence_date: task_none.starts_on,
    status: "cancelled",
    name: "Собеседование отменено"
  )
end

standard_occurrence_date = Date.current + 3
standard_occurrence = task_daily.occurrence_on(standard_occurrence_date)
if standard_occurrence && standard_occurrence.virtual? && !TaskOccurrence.exists?(task: task_daily, occurrence_date: standard_occurrence_date)
  TaskOccurrence.create!(
    task: task_daily,
    occurrence_date: standard_occurrence_date,
    status: task_daily.default_status
  )
end

puts "Создано задач: #{Task.count}, тегов: #{Tag.count}, переопределений: #{TaskOccurrence.count}"
