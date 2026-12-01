require "base64"

module Gcweb
  # The global site footer (GCWeb sites/footers): the contextual band, the
  # main band (Government of Canada links and the themes and topics menu),
  # and the sub-footer band (corporate links and the Government of Canada
  # wordmark).
  #
  #   <%= render Gcweb::FooterComponent.new %>
  #
  # With a contextual band, for page- or app-specific links:
  #
  #   <%= render Gcweb::FooterComponent.new do |footer| %>
  #     <% footer.with_contextual(title: "About this application") do |contextual| %>
  #       <% contextual.with_item("Contact us", "/contact") %>
  #     <% end %>
  #   <% end %>
  #
  # Render it after `<main>`, as the last element on the page. The
  # Government of Canada links, themes and topics, and corporate links are
  # GCWeb's mandatory, government-wide set (not configurable); only the
  # contextual band is for host apps to fill in.
  class FooterComponent < ViewComponent::Base
    GOC_LINKS = {
      en: [
        [ "All contacts", "https://www.canada.ca/en/contact.html" ],
        [ "Departments and agencies", "https://www.canada.ca/en/government/dept.html" ],
        [ "About government", "https://www.canada.ca/en/government/system.html" ]
      ],
      fr: [
        [ "Toutes les coordonnées", "https://www.canada.ca/fr/contact.html" ],
        [ "Ministères et organismes", "https://www.canada.ca/fr/gouvernement/min.html" ],
        [ "À propos du gouvernement", "https://www.canada.ca/fr/gouvernement/systeme.html" ]
      ]
    }.freeze

    THEME_LINKS = {
      en: [
        [ "Jobs", "https://www.canada.ca/en/services/jobs.html" ],
        [ "Immigration and citizenship", "https://www.canada.ca/en/services/immigration-citizenship.html" ],
        [ "Travel and tourism", "https://travel.gc.ca/" ],
        [ "Business", "https://www.canada.ca/en/services/business.html" ],
        [ "Benefits", "https://www.canada.ca/en/services/benefits.html" ],
        [ "Health", "https://www.canada.ca/en/services/health.html" ],
        [ "Taxes", "https://www.canada.ca/en/services/taxes.html" ],
        [ "Environment and natural resources", "https://www.canada.ca/en/services/environment.html" ],
        [ "National security and defence", "https://www.canada.ca/en/services/defence.html" ],
        [ "Culture, history and sport", "https://www.canada.ca/en/services/culture.html" ],
        [ "Policing, justice and emergencies", "https://www.canada.ca/en/services/policing.html" ],
        [ "Transport and infrastructure", "https://www.canada.ca/en/services/transport.html" ],
        [ "Canada and the world", "https://www.international.gc.ca/world-monde/index.aspx?lang=eng" ],
        [ "Money and finances", "https://www.canada.ca/en/services/finance.html" ],
        [ "Science and innovation", "https://www.canada.ca/en/services/science.html" ],
        [ "Indigenous Peoples", "https://www.canada.ca/en/services/indigenous-peoples.html" ],
        [ "Veterans and military", "https://www.canada.ca/en/services/veterans-military.html" ],
        [ "Youth", "https://www.canada.ca/en/services/youth.html" ],
        [ "Manage life events", "https://www.canada.ca/en/services/life-events.html" ]
      ],
      fr: [
        [ "Emplois", "https://www.canada.ca/fr/services/emplois.html" ],
        [ "Immigration et citoyenneté", "https://www.canada.ca/fr/services/immigration-citoyennete.html" ],
        [ "Voyage et tourisme", "https://voyage.gc.ca/" ],
        [ "Entreprises", "https://www.canada.ca/fr/services/entreprises.html" ],
        [ "Prestations", "https://www.canada.ca/fr/services/prestations.html" ],
        [ "Santé", "https://www.canada.ca/fr/services/sante.html" ],
        [ "Impôts", "https://www.canada.ca/fr/services/impots.html" ],
        [ "Environnement et ressources naturelles", "https://www.canada.ca/fr/services/environnement.html" ],
        [ "Sécurité nationale et défense", "https://www.canada.ca/fr/services/defense.html" ],
        [ "Culture, histoire et sport", "https://www.canada.ca/fr/services/culture.html" ],
        [ "Services de police, justice et urgences", "https://www.canada.ca/fr/services/police.html" ],
        [ "Transport et infrastructure", "https://www.canada.ca/fr/services/transport.html" ],
        [ "Le Canada et le monde", "https://www.international.gc.ca/world-monde/index.aspx?lang=fra" ],
        [ "Argent et finances", "https://www.canada.ca/fr/services/finance.html" ],
        [ "Science et innovation", "https://www.canada.ca/fr/services/science.html" ],
        [ "Autochtones", "https://www.canada.ca/fr/services/autochtones.html" ],
        [ "Vétérans et militaires", "https://www.canada.ca/fr/services/veterans-militaire.html" ],
        [ "Jeunesse", "https://www.canada.ca/fr/services/jeunesse.html" ],
        [ "Gérer des événements de la vie", "https://www.canada.ca/fr/services/evenements-vie.html" ]
      ]
    }.freeze

    CORPORATE_LINKS = {
      en: [
        [ "Social media", "https://www.canada.ca/en/social.html" ],
        [ "Mobile applications", "https://www.canada.ca/en/mobile.html" ],
        [ "About Canada.ca", "https://canada.ca/en/government/about-canada-ca.html" ],
        [ "Terms and conditions", "https://www.canada.ca/en/transparency/terms.html" ],
        [ "Privacy", "https://www.canada.ca/en/transparency/privacy.html" ]
      ],
      fr: [
        [ "Médias sociaux", "https://www.canada.ca/fr/sociaux.html" ],
        [ "Applications mobiles", "https://www.canada.ca/fr/mobile.html" ],
        [ "À propos de Canada.ca", "https://canada.ca/fr/gouvernement/a-propos-canada-ca.html" ],
        [ "Avis", "https://www.canada.ca/fr/transparence/avis.html" ],
        [ "Confidentialité", "https://www.canada.ca/fr/transparence/confidentialite.html" ]
      ]
    }.freeze

    # The Government of Canada wordmark (assets/wmms-blk.svg), inlined as a
    # data: URI so host apps don't have to serve it. A content security
    # policy needs `img-src data:` for this (Rails' default policy has it);
    # otherwise pass `wordmark_src:` with the copy in
    # app/assets/images/gcweb_view_components.
    WORDMARK = begin
      svg = File.read(File.expand_path("../../assets/images/gcweb_view_components/wmms-blk.svg", __dir__))
      "data:image/svg+xml;base64,#{Base64.strict_encode64(svg.gsub(/>\s+</, '><').strip)}"
    end.freeze

    # The optional contextual band, for page- or app-specific links.
    class ContextualComponent < ViewComponent::Base
      # @param title [String] the band's visible heading
      def initialize(title:)
        @title = title.to_s
        raise ArgumentError, "the contextual footer needs a title" if @title.empty?

        @items = []
      end

      # Adds a link to the contextual band.
      #
      # @param text [String] the link text
      # @param href [String] where it links to
      def with_item(text, href)
        raise ArgumentError, "contextual footer link text can't be blank" if text.blank?

        @items << [ text.to_s, href ]
        nil
      end

      def before_render
        content # runs the block, which adds the items
      end

      def call
        tag.div(class: "gc-contextual") do
          tag.div(class: "container") do
            tag.nav do
              safe_join([
                tag.h3(@title),
                tag.ul(safe_join(@items.map { |text, href| tag.li(tag.a(text, href: href)) }),
                       class: "list-col-xs-1 list-col-sm-2 list-col-md-3")
              ])
            end
          end
        end
      end
    end

    # The contextual band, before the main band.
    renders_one :contextual, ContextualComponent

    # @param wordmark_src [String, nil] the wordmark image's URL; defaults to the inlined SVG
    # @param html_attributes [Hash] extra attributes for the <footer>
    def initialize(wordmark_src: nil, **html_attributes)
      @wordmark_src = wordmark_src
      @html_attributes = html_attributes
    end

    def language = I18n.locale.to_s.start_with?("fr") ? :fr : :en

    def goc_links = GOC_LINKS.fetch(language)

    def theme_links = THEME_LINKS.fetch(language)

    def corporate_links = CORPORATE_LINKS.fetch(language)

    def wordmark_src = @wordmark_src || WORDMARK

    def html_attributes = @html_attributes
  end
end
