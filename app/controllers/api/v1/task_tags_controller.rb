# frozen_string_literal: true

module Api
  module V1
    # Привязка/отвязка существующих тегов к задаче
    class TaskTagsController < ApplicationController
      before_action :set_task

      def create
        tag = Tag.find(params.require(:tag_id))
        @task.tags << tag unless @task.tags.exists?(tag.id)
        render json: @task.tags, each_serializer: TagSerializer, status: :created
      end

      def destroy
        tag = Tag.find(params[:id])
        @task.tags.delete(tag)
      end

      private

      def set_task
        @task = Task.find(params[:task_id])
      end
    end
  end
end
