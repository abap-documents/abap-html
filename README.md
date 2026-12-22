# abap-html
Create HTML emails, reports and business documents purely in ABAP – with reusable templates, tables and inline styles.

## Dispatch report

Install this repository with abapGit. The report method returns an HTML fragment for an email body or a page.

```abap
DATA(html) = zabapdoc_cl_adoc_html=>report(
    title = `Dispatch 80004711`
    introduction = `Your order has shipped.`
    rows = VALUE #( ( label = `From` value = `Hamburg` )
                    ( label = `To`   value = `Köln` ) )
    footer = `ACME GmbH` ).
```

Pass plain text in each field. The class encodes it once and renders the label and value of each row in order. The introduction, table and footer are optional. Styles are fixed inline. This first version provides one report layout. The caller handles mail delivery.

## Checks

Run `npm ci` and `npm test` with Node 22. CI also downports the source to 7.02 and runs the tests again. These tests run on the ABAP transpiler. Activation on SAP and rendering in email clients remain to be verified.

[Version history, public API and upgrade policy](CHANGELOG.md)
