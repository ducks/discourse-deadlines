# frozen_string_literal: true

module DiscourseDeadlines
  class TopicsController < ::ApplicationController
    requires_plugin PLUGIN_NAME
    requires_login

    def update
      DiscourseDeadlines::SetDeadline.call(service_params) do
        on_success { |deadline:| render json: { decide_by_at: deadline.decide_by_at.iso8601 } }
        on_model_not_found(:topic) { raise Discourse::NotFound }
        on_failed_policy(:can_set_decide_by) { raise Discourse::InvalidAccess }
        on_failed_contract do |contract|
          render json: failed_json.merge(errors: contract.errors.full_messages),
                 status: :bad_request
        end
      end
    end

    def destroy
      DiscourseDeadlines::ClearDeadline.call(service_params) do
        on_success { head :no_content }
        on_model_not_found(:topic) { raise Discourse::NotFound }
        on_failed_policy(:can_set_decide_by) { raise Discourse::InvalidAccess }
        on_failed_contract do |contract|
          render json: failed_json.merge(errors: contract.errors.full_messages),
                 status: :bad_request
        end
      end
    end
  end
end
