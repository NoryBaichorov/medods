# frozen_string_literal: true

module Api
  module V1
    class TasksController < ApplicationController
      before_action :set_task, only: %i[show update destroy]

      # список серий, фильтры tag_id, recurrence_type, active_on (серии, активные,
      # на дату). Календарь выпадений с фильтром по статусу в OccurrencesController
      def index
        tasks = Task.includes(:tags).order(:starts_on, :id)
        tasks = tasks.joins(:tags).where(tags: { id: params[:tag_id] }) if params[:tag_id].present?
        tasks = tasks.where(recurrence_type: params[:recurrence_type]) if params[:recurrence_type].present?
        if params[:active_on].present?
          date = parse_date!(params[:active_on], :active_on)
          # active_between - грубый префильтр по сроку правила, точную проверку выпадения в этот день делает экспандер
          tasks = tasks.active_between(date, date)
                       .select { |t| Recurrence::Expander.new(t).dates_between(date, date).any? }
        end
        render json: tasks, each_serializer: TaskSerializer
      end

      def show
        render json: @task, serializer: TaskSerializer
      end

      def create
        task = Task.new(task_params)
        task.save!
        render json: task, serializer: TaskSerializer, status: :created
      end

      # редактирует всю серию (повторяемость), правка одиночного выпадения через PATCH /tasks/:id/occurrences/:date
      def update
        @task.update!(task_params)
        render json: @task, serializer: TaskSerializer
      end

      def destroy
        @task.destroy!
        head :no_content
      end

      private

      def set_task
        @task = Task.find(params[:id])
      end

      def task_params
        permitted = params.require(:task).permit(
          :name, :description, :default_status,
          :recurrence_type, :recurrence_interval,
          :starts_on, :ends_on, :scheduled_time
        )
        # recurrence_config это jsonb с массивами, трогаем только если прислан
        if params[:task].key?(:recurrence_config)
          config = params[:task][:recurrence_config]
          permitted[:recurrence_config] = config.respond_to?(:permit) ? config.permit(days: [], dates: []).to_h : {}
        end
        permitted
      end
    end
  end
end
