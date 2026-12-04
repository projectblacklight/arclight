# frozen_string_literal: true

module Arclight
  # Render Arclight::NameWithRole values as a metadata field, one per line. Each name links to the
  # facet given by the field's link_to_facet option and is followed by its role (if any).
  class NamesWithRolesFieldComponent < Blacklight::MetadataFieldComponent
    def render?
      @field.render_field? && names.present?
    end

    def names
      @field.values
    end

    def rendered_names
      safe_join(names.map { |name| render_name(name) }, tag.br)
    end

    private

    def render_name(name)
      link = link_to(name.name.strip, helpers.search_action_path(f: { @field.field_config.link_to_facet => [name.name] }))
      return link unless name.role_label

      safe_join([link, ', ', tag.span(name.role_label, class: 'text-muted')])
    end
  end
end
