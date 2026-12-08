abort "Только локальная база разработки" unless Rails.env.development?
migrations = ActiveRecord::MigrationContext.new("db/migrate")
pending = migrations.migrations.reject { |migration| migrations.get_all_versions.include?(migration.version) }
allowed = [ 20261204130000, 20261207101000 ]
abort "Есть посторонние неприменённые миграции" unless pending.all? { |migration| allowed.include?(migration.version) }
migrations.up
ActiveRecord::Tasks::DatabaseTasks.dump_schema(ActiveRecord::Base.connection_db_config)
load Rails.root.join("db/seeds/vk_preview.rb")
