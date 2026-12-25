Rails.application.routes.draw do
  get("up" => "rails/health#show", :as => :rails_health_check)

  constraints(TenantSelector.in(:registry)) do
    root("signups#new")
    resource(:signup, only: %i[create])
    get("find" => "signups#find", :as => :find_company)
  end

  constraints(TenantSelector.in(:company, :project)) do
    resource(:session, only: %i[new create destroy])
    resource(:preference, only: %i[update])
    resource(:logo, only: %i[show])
  end

  constraints(TenantSelector.in(:company)) do
    root("projects#index", as: :company_root)
    resources(:projects, only: %i[create destroy])
  end

  constraints(TenantSelector.in(:project)) do
    root("home#index", as: :project_root)
    resources(:uploads, only: %i[create])

    namespace(:studio) do
      root("entities#index")
      resources(:entities, only: %i[index create update destroy]) do
        member do
          post(:overview)
        end

        resources(:fields, only: %i[create update destroy]) do
          member { patch(:move) }
        end

        resources(:records, only: %i[index new create edit update destroy]) do
          member { get(:history) }
        end
      end

      resources(:pages, only: %i[index create update destroy]) do
        member do
          get(:builder)
          patch(:layout)
          patch(:move)
        end

        resources(:widgets, only: %i[create update destroy])
      end

      resource(:database, only: %i[show]) do
        post(:materialize)
        post(:revert)
        post(:sweep)
        get(:progress)
        get(:backup)
      end

      resources(:activities, only: %i[index]) do
        member { post(:undo) }
      end

      resources(:users, only: %i[index new create edit update destroy])
      resource(:site, only: %i[show update])
    end

    scope("app", module: :app, as: :app) do
      root("pages#index")
      get(":slug", to: "pages#show", as: :page)
      scope(":slug/widgets/:widget_id", as: :widget) do
        get("", to: "widgets#show")
        get("records", to: "records#index", as: :records)
        get("records/new", to: "records#new", as: :new_record)
        post("records", to: "records#create", as: nil)
        get("records/:key/edit", to: "records#edit", as: :edit_record)
        patch("records/:key", to: "records#update", as: :record)
        delete("records/:key", to: "records#destroy")
      end
    end
  end
end
