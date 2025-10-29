class Provider::TopupController < ApplicationController
  wrap_parameters false

  MSISDN_ERRORS = {
    "21999999999" => :unprocessable_entity,
    "21888888888" => :request_timeout,
    "21777777777" => :internal_server_error
  }.freeze

  def create
    msisdn = topup_params[:phone_number]
    case MSISDN_ERRORS[msisdn]
    when :unprocessable_entity
      return render json: { error: "Invalid entity" }, status: :unprocessable_entity
    when :request_timeout
      sleep 5
      return render json: { error: "Request timeout" }, status: :request_timeout      
    when :internal_server_error
      return render json: { error: "Internal server error" }, status: :internal_server_error
    end

    status = topup_params[:amount].to_i >= 10 && topup_params[:amount].to_i <= 50  ? "success" : "failure"
    provider = ["claro", "tim", "vivo"].sample

    render json: { 
      "status": status,
      "external_id": topup_params[:external_id],
      "provider_reference": provider
    }, status: :ok
  end

  private

  def topup_params
    params.require(:product_id)
    params.require(:phone_number)
    params.require(:amount)
    params.require(:unit)
    params.require(:external_id)
    params.require(:customer_id)

    params.permit(
      :product_id,
      :phone_number,
      :amount,
      :unit,
      :external_id,
      :customer_id
    )
  end
end