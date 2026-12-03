namespace :users do
  desc "Add an admin who can sign in to the settings pages, e.g. rake 'users:create[you@example.com]'"
  task :create, [:email] => :environment do |_task, args|
    abort "Usage: rake 'users:create[you@example.com]'" if args[:email].blank?

    user = User.find_or_create_by!(email: args[:email])
    puts "#{user.email} can now sign in at /session/new."
  end
end
