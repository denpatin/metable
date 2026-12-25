namespace(:metable) do
  desc("Write a JSON backup of catalog and data to storage/backups, with a copy of every file")
  task(backup: :environment) do
    Tenant.each { |tenant| tenant.within { puts(Backup.write!(files: true)) } if tenant.project? }
  end

  desc("Bring the tables of every company and project up to date")
  task(migrate: :environment) { Tenant.each(&:migrate) }

  desc(
    "Load a demo workspace: metable:demo[en] is a coffee roastery, metable:demo[ru] a housing company"
  )
  task(:demo, [:locale] => :environment) do |_, args|
    puts(Demo.install(args[:locale] || "en"))
  end
end
