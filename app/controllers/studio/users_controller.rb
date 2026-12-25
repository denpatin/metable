module Studio
  class UsersController < BaseController
    before_action :set_user, only: %i[edit update destroy]

    def index
      @users = Current.user.manageable_users.ordered.includes(:created_by)
    end

    def new
      @user = User.new(role: "user")
    end

    def edit = nil

    def create
      @user = User.new(
        user_params.merge(
          role: role_param,
          created_by: Current.user,
          project_ids: chosen_projects([Tenant.current.project_id])
        )
      )
      if @user.save
        redirect_to(studio_users_path, notice: t("flash.created", name: @user.name))
      else
        render(:new, status: :unprocessable_content)
      end
    end

    def update
      attrs = user_params.merge(role: role_param, project_ids: chosen_projects(@user.project_ids))
      attrs = attrs.except(:password) if attrs[:password].blank?
      if @user.update(attrs)
        redirect_to(studio_users_path, notice: t("flash.saved"))
      else
        render(:edit, status: :unprocessable_content)
      end
    end

    def destroy
      @user.destroy!
      redirect_to(studio_users_path, notice: t("flash.deleted", name: @user.name))
    end

    private

    def set_user
      @user = Current.user.manageable_users.find(params.expect(:id))
      raise ActiveRecord::RecordNotFound unless Current.user.can_manage?(@user)
    end

    def user_params = params.expect(user: %i[name email_address password])

    def chosen_projects(current)
      return current unless params.dig(:user, :project_ids)

      reachable = Current.user.reachable_projects.ids
      (current - reachable) | (Array(params.dig(:user, :project_ids)).map(&:to_i) & reachable)
    end

    def role_param
      role = params.dig(:user, :role)
      Current.user.manageable_roles.include?(role) ? role : "user"
    end
  end
end
