require "test_helper"

module Gcweb
  class FooterComponentTest < ComponentTestCase
    test "the landmark and hidden heading" do
      render_inline(FooterComponent.new)

      assert_selector "footer#wb-info > h2.wb-inv", text: "About this site", visible: :all
      assert_no_selector ".gc-contextual"
    end

    test "the Government of Canada main band" do
      render_inline(FooterComponent.new)

      assert_selector ".gc-main-footer nav > h3", text: "Government of Canada"
      assert_selector ".gc-main-footer ul.list-col-xs-1.list-col-sm-2.list-col-md-3 > li > a[href='https://www.canada.ca/en/contact.html']", text: "All contacts"
      assert_selector ".gc-main-footer h4 > span.wb-inv", text: "Themes and topics", visible: :all
      assert_selector ".gc-main-footer ul.list-unstyled.colcount-sm-2.colcount-md-3 > li > a", text: "Jobs"
    end

    test "the sub-footer's corporate links and wordmark" do
      render_inline(FooterComponent.new)

      assert_selector ".gc-sub-footer nav > h3.wb-inv", text: "Government of Canada Corporate", visible: :all
      assert_selector ".gc-sub-footer nav ul > li > a[href='https://www.canada.ca/en/social.html']", text: "Social media"
      assert_selector ".gc-sub-footer .wtrmrk img[alt='Symbol of the Government of Canada'][src^='data:image/svg+xml;base64,']"
    end

    test "wordmark_src replaces the inlined wordmark" do
      render_inline(FooterComponent.new(wordmark_src: "/assets/gcweb_view_components/wmms-blk.svg"))

      assert_selector ".wtrmrk img[src='/assets/gcweb_view_components/wmms-blk.svg']"
    end

    test "with_contextual adds a band before the main footer" do
      render_inline(FooterComponent.new) do |footer|
        footer.with_contextual(title: "About this application") do |contextual|
          contextual.with_item("Contact us", "/contact")
        end
      end

      assert_selector "footer > .gc-contextual + .gc-main-footer"
      assert_selector ".gc-contextual nav > h3", text: "About this application"
      assert_selector ".gc-contextual ul > li > a[href='/contact']", text: "Contact us"
    end

    test "the contextual band needs a title" do
      assert_raises(ArgumentError) { FooterComponent::ContextualComponent.new(title: "") }
    end

    test "the contextual band needs link text" do
      render_inline(FooterComponent.new) do |footer|
        footer.with_contextual(title: "About this application") do |contextual|
          assert_raises(ArgumentError) { contextual.with_item("", "/contact") }
        end
      end
    end

    test "footer content is in the page's language" do
      I18n.with_locale(:fr) { render_inline(FooterComponent.new) }

      assert_selector ".gc-main-footer nav > h3", text: "Gouvernement du Canada"
      assert_selector ".gc-main-footer ul > li > a[href='https://www.canada.ca/fr/contact.html']", text: "Toutes les coordonnées"
      assert_selector ".gc-main-footer ul > li > a", text: "Autochtones"
      assert_selector ".gc-sub-footer .wtrmrk img[alt='Symbole du gouvernement du Canada']"
    end

    test "html_attributes extend the footer element" do
      render_inline(FooterComponent.new(class: "custom", data: { testid: "footer" }))

      assert_selector "footer#wb-info.custom[data-testid=footer]"
    end
  end
end
