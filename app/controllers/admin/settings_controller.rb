module Admin
  class SettingsController < BaseController
    before_action :set_setting

    def show
    end

    def update
      if @setting.update(setting_params)
        redirect_to admin_settings_path, notice: "Settings saved."
      else
        render :show, status: :unprocessable_content
      end
    end

    private

    def set_setting
      @setting = Setting.current
    end

    def setting_params
      params.expect(setting: [
        :pairing_channel, :groups_channel, :mod_channel,
        :pair_size, :group_size, :pair_message, :group_message,
        :contact_name, :ignored_user_ids_text
      ])
    end
  end
end
