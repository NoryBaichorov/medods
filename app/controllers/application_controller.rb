# frozen_string_literal: true

# стандартная практика обработки ошибок
class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable
  rescue_from ActiveRecord::RecordNotSaved, with: :render_aborted
  rescue_from ActiveRecord::RecordNotDestroyed, with: :render_aborted
  rescue_from ActiveRecord::RecordNotUnique, with: :render_conflict
  rescue_from ActionController::ParameterMissing, with: :render_bad_request
  rescue_from ArgumentError, with: :render_bad_request
  rescue_from TaskOccurrences::WindowQuery::WindowTooLarge, with: :render_bad_request
  rescue_from AASM::InvalidTransition, with: :render_unprocessable_message

  private

  def render_not_found(error)
    render json: { error: error.message }, status: :not_found
  end

  def render_unprocessable(error)
    render json: { errors: error.record.errors.full_messages }, status: :unprocessable_entity
  end

  def render_unprocessable_message(error)
    render json: { errors: [ error.message ] }, status: :unprocessable_entity
  end

  # колбэк бросил throw :abort (например защита системного тега)
  def render_aborted(error)
    messages = error.record&.errors&.full_messages.presence || [ error.message ]
    render json: { errors: messages }, status: :unprocessable_entity
  end

  def render_bad_request(error)
    render json: { error: error.message }, status: :bad_request
  end

  def render_conflict(_error)
    render json: { error: "resource already exists, retry" }, status: :conflict
  end

  # парсим дату и обрабатываем пустое/невалидное значение
  def parse_date!(value, field)
    raise ArgumentError, "#{field} обязательное поле!" if value.blank?

    Date.iso8601(value.to_s)
  rescue Date::Error
    raise ArgumentError, "#{field} должно быть типа (ГГГГ-ММ-ДД)"
  end
end
