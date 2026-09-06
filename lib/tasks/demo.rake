namespace(:metable) do
  desc(
    "Load a demo workspace: metable:demo[en] is a coffee roastery, metable:demo[ru] a housing company; password: password"
  )
  task(:demo, [:locale] => :environment) do |_, args|
    abort("Demo needs an empty workspace: no things or pages defined yet") if MetaTable.exists? || Page.exists?
    puts(Demo.load(args[:locale] || "en", verbose: true).summary)
  end
end
