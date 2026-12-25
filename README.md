# abap-html
Create HTML emails, reports and business documents purely in ABAP – with reusable templates, tables and inline styles.

## Dispatch report

Install this repository with abapGit. The report method returns an HTML fragment for an email body or a page.

```abap
DATA(html) = zabapdoc_cl_adoc_html=>report(
    title = `Dispatch 80004711`
    introduction = `Your order has shipped.`
    rows = VALUE #( ( label = `From` value = `Hamburg` )
                    ( label = `To`   value = `Cologne` ) )
    footer = `ACME GmbH` ).
```

Pass plain text in each field. The class encodes it once and renders the label and value of each row in order. The introduction, table and footer are optional. Styles are fixed inline. This first version provides one report layout. The caller handles mail delivery.

## Checks

Run `npm ci` and `npm test` with Node 22. CI also downports the source to 7.02 and runs the tests again. These tests run on the ABAP transpiler. Activation on SAP and rendering in email clients remain to be verified.

[Version history, public API and upgrade policy](CHANGELOG.md)

## Compose a message

```abap
DATA(mail) = zabapdoc_cl_adoc_html=>create( `ocean` ).
mail->heading( `Order ready` )->paragraph( `Collect at Dock 4` ).
mail->button( text = `Order details` href = `https://example.org/orders` ).
DATA(page) = mail->render( full = abap_true ).
```

Use grid for arbitrary columns and rows, paragraph with enabled for conditions and image for a CID attachment. Supply approved HTTPS destinations and add the referenced MIME parts in your mail adapter. Pass resolved text blocks as plain text. The original report API remains available.

## 0.3.0

Compose resolved text and responsive charts without installing additional dependencies.

Use `text_lines( block->to_text( ) )` for resolved text blocks. Pass the base64 encoding of a UTF-8 SVG from abap-chart to `chart`. Only use trusted generated SVG. Mail clients may discard data URIs. Prefer `image` with an application-supplied CID attachment for mail.
