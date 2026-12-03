module Admin
  # The private channels users can join with /add-to-channel.
  class ChannelsController < BaseController
    before_action :set_channel, only: [:edit, :update, :destroy]

    def index
      @channels = Channel.ordered
    end

    def new
      @channel = Channel.new
    end

    def create
      @channel = Channel.new(channel_params)

      if @channel.save
        redirect_to admin_channels_path, notice: "Added #{@channel.name}."
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit
    end

    def update
      if @channel.update(channel_params)
        redirect_to admin_channels_path, notice: "Updated #{@channel.name}."
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @channel.destroy!
      redirect_to admin_channels_path, notice: "Removed #{@channel.name}."
    end

    private

    def set_channel
      @channel = Channel.find(params[:id])
    end

    def channel_params
      params.expect(channel: [:name, :slack_channel_id, :description])
    end
  end
end
