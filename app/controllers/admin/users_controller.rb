module Admin
  # Who can sign in. Admins can't remove themselves, so there's always at least one.
  class UsersController < BaseController
    def index
      @users = User.order(:email)
      @user = User.new
    end

    def create
      @user = User.new(params.expect(user: [:email]))

      if @user.save
        redirect_to admin_users_path, notice: "Added #{@user.email}. They can sign in with their Slack email."
      else
        @users = User.order(:email)
        render :index, status: :unprocessable_content
      end
    end

    def destroy
      user = User.find(params[:id])
      return redirect_to(admin_users_path, alert: "You can't remove yourself.") if user == current_user

      user.destroy!
      redirect_to admin_users_path, notice: "Removed #{user.email}."
    end
  end
end
