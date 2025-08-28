# # config/initializers/rswag.rb
# # 在开发环境中自动重新生成文档
# if Rails.env.development?
#   Rails.application.config.after_initialize do
#     Thread.new do
#       loop do
#         sleep 30
#         system("rails rswag:specs:swaggerize") if File.exist?("spec/swagger")
#       end
#     end
#   end
# end
