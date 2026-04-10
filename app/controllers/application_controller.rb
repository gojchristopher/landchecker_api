class ApplicationController < ActionController::Base
  include Pundit::Authorization

  rescue_from Pundit::NotAuthorizedError, with: :render_forbidden
  rescue_from ActiveRecord::RecordNotFound, with: :render_record_not_found
  rescue_from ActionController::ParameterMissing, with: :render_parameter_missing
  rescue_from ActiveRecord::RecordInvalid, with: :render_record_invalid

  private

  def render_forbidden
    render json: { error: { code: "forbidden", message: "Access denied" } }, status: :forbidden
  end

  def render_record_not_found(exception)
    message = Rails.env.production? ? "Resource not found" : exception.message
    render json: { error: { code: "not_found", message: message } }, status: :not_found
  end

  def render_parameter_missing(exception)
    render json: { error: { code: "bad_request", message: exception.message } }, status: :bad_request
  end

  def render_record_invalid(exception)
    record = exception.record
    render json: {
      error: {
        code: "validation_error",
        message: "Validation failed",
        details: record.errors.to_hash(true)
      }
    }, status: :unprocessable_entity
  end
end
