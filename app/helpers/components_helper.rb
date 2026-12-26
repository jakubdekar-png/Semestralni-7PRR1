module ComponentsHelper
  # Source code of an example partial, shown below its preview.
  def component_source(name)
    Rails.root.join("app/views/components/examples/_#{name}.html.erb").read
  end
end
