module Gcweb
  # @label Footer
  #
  # The global site footer: the Government of Canada links, the themes and
  # topics menu, the corporate links, and the wordmark. These are GCWeb's
  # mandatory, government-wide set and aren't configurable; only the
  # optional contextual band (page- or app-specific links) is.
  #
  # - GCWeb footer: https://wet-boew.github.io/GCWeb/sites/footer/footer-docs-en.html
  class FooterComponentPreview < ViewComponent::Preview
    layout "component_preview_page"

    # @label Default
    def default
      render_with_template
    end

    # @label With a contextual band
    #
    # A page- or app-specific band of links, above the mandatory footer.
    def with_contextual
      render_with_template
    end
  end
end
