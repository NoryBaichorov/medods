# frozen_string_literal: true

module Api
  module V1
    class TagsController < ApplicationController
      before_action :set_tag, only: %i[show update destroy]

      def index
        render json: Tag.order(:name), each_serializer: TagSerializer
      end

      def show
        render json: @tag, serializer: TagSerializer
      end

      def create
        tag = Tag.new(tag_params)
        tag.save!
        render json: tag, serializer: TagSerializer, status: :created
      end

      # Системные теги защищены на уровне модели
      def update
        @tag.update!(tag_params)
        render json: @tag, serializer: TagSerializer
      end

      def destroy
        @tag.destroy!
        head :no_content
      end

      private

      def set_tag
        @tag = Tag.find(params[:id])
      end

      def tag_params
        params.require(:tag).permit(:name)
      end
    end
  end
end
