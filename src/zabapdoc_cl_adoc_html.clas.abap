CLASS zabapdoc_cl_adoc_html DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    "! Add resolved plain text, one paragraph per line. A line ends with LF or CRLF.
    METHODS text_lines
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_html.
    "! Embed a generated SVG as base64 for browser reports. Use CID images for email.
    "! Nothing is added without an alt text, or if base64 holds another character or more than 2,000,000 of them.
    METHODS chart
      IMPORTING
        alt           TYPE string
        base64        TYPE string
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_html.

    TYPES:
      BEGIN OF ty_s_row,
        label TYPE string,
        value TYPE string,
      END OF ty_s_row.
    TYPES ty_t_rows TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    "! A self-contained fragment for a report or the HTML body of an email.
    CLASS-METHODS report
      IMPORTING
        title         TYPE string
        introduction  TYPE string OPTIONAL
        rows          TYPE ty_t_rows OPTIONAL
        footer        TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    TYPES ty_cells TYPE STANDARD TABLE OF string_table WITH DEFAULT KEY.
    "! Start a message. The themes are wine and ocean, any other name gives wine.
    CLASS-METHODS create
      IMPORTING
        theme         TYPE string DEFAULT `wine`
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_html.
    "! Add a heading in the color of the theme.
    METHODS heading
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_html.
    "! Add a paragraph of plain text, or nothing if enabled is abap_false. A line break in the text stays one.
    METHODS paragraph
      IMPORTING
        text          TYPE string
        enabled       TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_html.
    "! Add a table with one header row. Each entry of cells is one row of plain text.
    METHODS grid
      IMPORTING
        columns       TYPE string_table
        cells         TYPE ty_cells
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_html.
    "! Add a link that looks like a button. Only an https:// address becomes a link, otherwise the text stands alone.
    METHODS button
      IMPORTING
        text          TYPE string
        href          TYPE string
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_html.
    "! Add an image that the mail carries as an attachment. Pass its Content-ID without cid: and angle brackets.
    "! Nothing is added if cid holds anything but letters, digits and the characters - _ . @
    METHODS image
      IMPORTING
        alt           TYPE string
        cid           TYPE string
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_html.
    "! Return the fragment, or a complete page if full is abap_true. Can be called repeatedly.
    METHODS render
      IMPORTING
        full          TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
    DATA body TYPE string.
    DATA accent TYPE string VALUE `#963742`.
    "! Repeated in each table cell: a table does not take the font and the color of the text around it in Outlook
    CONSTANTS cell_font TYPE string VALUE `font:16px/1.5 Arial,sans-serif`.
    CLASS-METHODS encode
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string.
    "! As encode, with a line break of the text as &lt;br&gt; - for the content of an element, not for an attribute.
    CLASS-METHODS encode_lines
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

CLASS zabapdoc_cl_adoc_html IMPLEMENTATION.
  METHOD create.
    CREATE OBJECT result TYPE zabapdoc_cl_adoc_html.
    IF theme = `ocean`.
      result->accent = `#13566D`.
    ENDIF.
  ENDMETHOD.

  METHOD heading.
    body = body && `<h2 style="color:` && accent && `">` && encode( text ) && `</h2>`.
    result = me.
  ENDMETHOD.

  METHOD paragraph.
    IF enabled = abap_true.
      body = body && `<p>` && encode_lines( text ) && `</p>`.
    ENDIF.
    result = me.
  ENDMETHOD.

  METHOD grid.
    DATA column LIKE LINE OF columns.
    DATA row LIKE LINE OF cells.
      DATA cell LIKE LINE OF row.
    body = body && `<table style="width:100%;border-collapse:collapse"><thead><tr>`.
    LOOP AT columns INTO column.
      body = body && `<th scope="col" style="text-align:left;padding:6px;background:#E9F0F3;` && cell_font
          && `;color:#243745">` && encode_lines( column ) && `</th>`.
    ENDLOOP.
    body = body && `</tr></thead><tbody>`.
    LOOP AT cells INTO row.
      body = body && `<tr>`.
      LOOP AT row INTO cell.
        body = body && `<td style="padding:6px;` && cell_font && `;color:#243745">` && encode_lines( cell ) && `</td>`.
      ENDLOOP.
      body = body && `</tr>`.
    ENDLOOP.
    body = body && `</tbody></table>`.
    result = me.
  ENDMETHOD.

  METHOD button.
    result = me.
    IF href CP `https://+*`.
      " Outlook gives a link no padding: there the cell has it, elsewhere the link, which makes all of it clickable
      body = body && `<table role="presentation" style="border-collapse:separate"><tr><td style="background:` && accent
            && `;mso-padding-alt:10px"><a style="display:inline-block;padding:10px;` && cell_font
            && `;color:#ffffff;text-decoration:none" href="` && encode( href ) && `">` && encode( text )
            && `</a></td></tr></table>`.
    ELSE.
      body = body && encode( text ).
    ENDIF.
  ENDMETHOD.

  METHOD image.
    result = me.
    IF cid IS NOT INITIAL AND cid CO `0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_.@`.
      body = body && `<img style="max-width:100%;height:auto" alt="` && encode( alt )
          && `" src="cid:` && cid && `">`.
    ENDIF.
  ENDMETHOD.

  METHOD render.
    result = `<div style="max-width:680px;margin:auto;` && cell_font && `;color:#243745">` && body
          && `</div>`.
    IF full = abap_true.
      result = `<!doctype html><html><head><meta charset="utf-8">`
            && `<meta name="viewport" content="width=device-width, initial-scale=1"></head><body>`
            && result && `</body></html>`.
    ENDIF.
  ENDMETHOD.

  METHOD encode.
    result = text.
    result = replace( val = result sub = `&` with = `&amp;` occ = 0 ).
    result = replace( val = result sub = `<` with = `&lt;` occ = 0 ).
    result = replace( val = result sub = `>` with = `&gt;` occ = 0 ).
    result = replace( val = result sub = `"` with = `&quot;` occ = 0 ).
    result = replace( val = result sub = `'` with = `&#39;` occ = 0 ).
  ENDMETHOD.

  METHOD encode_lines.
    result = replace( val = encode( text ) sub = |\r\n| with = |\n| occ = 0 ).
    result = replace( val = result sub = |\n| with = `<br>` occ = 0 ).
  ENDMETHOD.

  METHOD report.
      DATA row LIKE LINE OF rows.
    result = `<div style="` && cell_font && `;color:#202936;max-width:640px">`
          && `<h1 style="font-size:24px;color:#963742">` && encode( title ) && `</h1>`.
    IF introduction IS NOT INITIAL.
      result = result && `<p>` && encode_lines( introduction ) && `</p>`.
    ENDIF.
    IF rows IS NOT INITIAL.
      result = result && `<table style="border-collapse:collapse;width:100%">`.
      LOOP AT rows INTO row.
        result = result && `<tr><th scope="row" style="text-align:left;padding:8px;background:#f6f2f2;` && cell_font
              && `;color:#202936">` && encode_lines( row-label ) && `</th><td style="padding:8px;text-align:right;`
              && cell_font && `;color:#202936">` && encode_lines( row-value ) && `</td></tr>`.
      ENDLOOP.
      result = result && `</table>`.
    ENDIF.
    IF footer IS NOT INITIAL.
      result = result && `<p style="font-size:14px;color:#536273">` && encode_lines( footer ) && `</p>`.
    ENDIF.
    result = result && `</div>`.
  ENDMETHOD.

  METHOD text_lines.
    DATA parts TYPE string_table.
    DATA part LIKE LINE OF parts.
    SPLIT replace( val = text sub = |\r\n| with = |\n| occ = 0 ) AT |\n| INTO TABLE parts.
    LOOP AT parts INTO part.
      paragraph( part ).
    ENDLOOP.
    result = me.
  ENDMETHOD.

  METHOD chart.
    result = me.
    IF alt IS INITIAL OR base64 IS INITIAL OR strlen( base64 ) > 2000000
        OR base64 CN `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=`.
      RETURN.
    ENDIF.
    body = body && `<img style="max-width:100%;height:auto" alt="` && encode( alt )
          && `" src="data:image/svg+xml;base64,` && base64 && `">`.
  ENDMETHOD.
ENDCLASS.
