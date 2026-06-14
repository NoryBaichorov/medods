# frozen_string_literal: true

module Api
  module V1
    class OccurrencesController < ApplicationController
      DEFAULT_WINDOW_DAYS = 30

      STATUS_EVENTS = {
        "in_progress" => :start,
        "done" => :complete,
        "cancelled" => :cancel,
        "new" => :reopen
      }.freeze

      # GET /occurrences (все серии) и GET /tasks/:task_id/occurrences (одна серия)
      def index
        from = params[:from].present? ? parse_date!(params[:from], :from) : Date.current
        to = params[:to].present? ? parse_date!(params[:to], :to) : from + DEFAULT_WINDOW_DAYS

        occurrences = TaskOccurrences::WindowQuery.new(
          scope: task_scope, from: from, to: to, statuses: params[:status]
        ).call

        render json: occurrences, each_serializer: TaskOccurrenceSerializer
      end

      # обновляет только один день
      def update
        occurrence = fetch_occurrence!
        assign_overrides(occurrence)
        apply_status!(occurrence, occurrence_params[:status])
        occurrence.save! if should_persist?(occurrence)
        render json: occurrence, serializer: TaskOccurrenceSerializer
      end

      # сбрасывает исключение к правилу серии, для отмены дня нужно отправить PATCH запрос со статусом cancelled
      def destroy
        task = Task.find(params[:task_id])
        date = parse_date!(params[:date], :date)
        task.task_occurrences.find_by(occurrence_date: date)&.destroy!
      end

      private

      def task_scope
        if params[:task_id].present?
          Task.where(id: params[:task_id])
        elsif params[:tag_id].present?
          Task.joins(:tags).where(tags: { id: params[:tag_id] }).distinct
        else
          Task.all
        end
      end

      def fetch_occurrence!
        task = Task.find(params[:task_id])
        date = parse_date!(params[:date], :date)
        task.occurrence_on(date) ||
          raise(ActiveRecord::RecordNotFound, "#{date} на эту дату нет задачи с номером #{task.id}")
      end

      def assign_overrides(occurrence)
        attrs = occurrence_params.slice(:scheduled_at, :name, :description)
        occurrence.assign_attributes(attrs) if attrs.present?
      end

      # уже существующие записи обновляем, новые записи добавляем тольько если есть сдвиг от дефолтного
      def should_persist?(occurrence)
        return occurrence.changed? if occurrence.persisted?

        occurrence.scheduled_at.present? || occurrence.name.present? ||
          occurrence.description.present? || occurrence.status != occurrence.task.default_status
      end

      def apply_status!(occurrence, target)
        return if target.blank? || occurrence.status == target

        event = STATUS_EVENTS[target] || raise(ArgumentError, "неизвестный статус: #{target}")

        occurrence.aasm.fire!(event)
      end

      def occurrence_params
        params.fetch(:occurrence, {}).permit(:status, :scheduled_at, :name, :description)
      end
    end
  end
end
