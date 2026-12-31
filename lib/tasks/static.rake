# Builds the site as static HTML for GitHub Pages.
#
#   RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile static:build
#
# It compiles the papers first (papers:build), so LaTeX must be installed.
#
# RAILS_RELATIVE_URL_ROOT sets the URL prefix the site is served under: "/about_me"
# for https://<user>.github.io/about_me/, unset for a custom domain. Rails reads it
# at boot, so set it in the environment, not as a rake argument.
# OUTPUT_DIR sets the output directory (default: _site).
namespace :static do
  desc "Render every page to static HTML in OUTPUT_DIR (default: _site)"
  task build: [ :environment, "papers:build" ] do
    output = Rails.root.join(ENV.fetch("OUTPUT_DIR", "_site"))
    base_path = ENV.fetch("RAILS_RELATIVE_URL_ROOT", "").chomp("/")
    app = Rails.application
    # Each page is written as <path>/index.html. Linking to <path>/ serves that
    # file directly, also for paths with a dot such as /categories/eess.SY/.
    app.routes.default_url_options.merge!(script_name: base_path, trailing_slash: true)

    FileUtils.rm_rf(output)
    FileUtils.mkdir_p(output)
    FileUtils.cp_r("#{Rails.public_path}/.", output)

    papers = Paper.all(include_drafts: false)
    papers.each { |paper| raise "#{paper.slug}: PDF was not built" unless paper.pdf_built? }

    paths = [ "/" ] +
      Category.all.select { |category| category.entries.any? }.map { |category| "/categories/#{category.code}" } +
      papers.map { |paper| "/papers/#{paper.slug}" } +
      Article.all(include_drafts: false).map { |article| "/articles/#{article.slug}" }
    paths.each do |path|
      status, _headers, body = app.call(
        Rack::MockRequest.env_for("https://localhost#{path}", "SCRIPT_NAME" => base_path, "PATH_INFO" => path)
      )
      html = +""
      body.each { |chunk| html << chunk }
      body.close if body.respond_to?(:close)
      raise "GET #{path} returned #{status}" unless status == 200

      file = output.join(path.delete_prefix("/"), "index.html")
      FileUtils.mkdir_p(file.dirname)
      File.write(file, html)
      puts "wrote #{file.relative_path_from(Rails.root)}"
    end

    # Pages would otherwise run the output through Jekyll.
    FileUtils.touch(output.join(".nojekyll"))
  end
end
