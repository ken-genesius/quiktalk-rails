class MessagesChannel < ApplicationCable::Channel
  def subscribed
    # stream_from "some_channel"
    if params[:id]
      room = Room.find(params[:id])
      stream_from "MessagesChannel_#{room.id}" if room
    end
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end
end
