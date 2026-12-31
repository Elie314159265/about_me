namespace :papers do
  desc "Compile each paper in content/papers/ to public/papers/<slug>.pdf (drafts too in development)"
  task build: :environment do
    FileUtils.mkdir_p(Paper::PDF_DIRECTORY)

    Paper.all.each do |paper|
      outdir = Rails.root.join("tmp/papers", paper.slug)
      args = %W[latexmk -interaction=nonstopmode -halt-on-error -file-line-error -outdir=#{outdir}]
      # A paper's own latexmkrc chooses the engine; LuaLaTeX otherwise.
      args << "-lualatex" unless paper.directory.join("latexmkrc").exist?
      args << "main.tex"

      puts "compiling #{paper.slug}"
      system(*args, chdir: paper.directory, exception: true)
      FileUtils.cp(outdir.join("main.pdf"), paper.pdf_path)
      puts "wrote #{paper.pdf_path.relative_path_from(Rails.root)}"
    end
  end
end
