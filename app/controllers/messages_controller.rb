class MessagesController < ApplicationController
  before_action :set_offer

  def index
    authorize @offer, :chat?
    @messages = @offer.messages.includes(:sender).chronological
    @offer.messages.unread_for(current_user).update_all(read_at: Time.current)
    @other = @offer.other_party(current_user)
  end

  def create
    authorize @offer, :send_message?
    message = @offer.messages.new(sender: current_user, body: params.dig(:message, :body))
    if message.save
      respond_to do |format|
        format.turbo_stream { head :no_content } # the message arrives through the broadcast
        format.html { redirect_to offer_messages_path(@offer) }
      end
    else
      redirect_to offer_messages_path(@offer), alert: message.errors.full_messages.to_sentence
    end
  end

  private

  def set_offer
    @offer = Offer.find(params[:offer_id])
    raise Pundit::NotAuthorizedError unless @offer.participant?(current_user)
  end
end
