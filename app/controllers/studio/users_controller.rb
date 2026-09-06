module Studio
  class UsersController < BaseController
    before_action :set_user, only: %i[edit update destroy]

    def index
      @users = Current.user.manageable_users.ordered.includes(:created_by)
    end

    def new
      @user = User.new(role: "user")
    end

    def create
      @user = User.new(user_params.merge(role: role_param, created_by: Current.user))
      if @user.save
        redirect_to(studio_users_path, notice: t("flash.created", name: @user.name))
      else
        render(:new, status: :unprocessable_entity)
      end
    end

    def edit
    end

    def update
      attrs = user_params.merge(role: role_param)
      attrs = attrs.except(:password) if attrs[:password].blank?
      if @user.update(attrs)
        redirect_to(studio_users_path, notice: t("flash.saved"))
      else
        render(:edit, status: :unprocessable_entity)
      end
    end

    def destroy
      @user.destroy!
      redirect_to(studio_users_path, notice: t("flash.deleted", name: @user.name))
    end

    private

    def set_user
      @user = Current.user.manageable_users.find(params[:id])
      raise ActiveRecord::RecordNotFound unless Current.user.can_manage?(@user)
    end

    def user_params = params.expect(user: %i[name email_address password])

    def role_param
      role = params.dig(:user, :role)
      Current.user.manageable_roles.include?(role) ? role : "user"
    end
  end
end
