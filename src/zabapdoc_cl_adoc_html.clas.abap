CLASS zabapdoc_cl_adoc_html DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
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

  PRIVATE SECTION.
    CLASS-METHODS encode
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

CLASS zabapdoc_cl_adoc_html IMPLEMENTATION.
  METHOD encode.
    result = text.
    result = replace( val = result sub = `&` with = `&amp;` occ = 0 ).
    result = replace( val = result sub = `<` with = `&lt;` occ = 0 ).
    result = replace( val = result sub = `>` with = `&gt;` occ = 0 ).
    result = replace( val = result sub = `"` with = `&quot;` occ = 0 ).
    result = replace( val = result sub = `'` with = `&#39;` occ = 0 ).
  ENDMETHOD.

  METHOD report.
      DATA row LIKE LINE OF rows.
    result = `<div style="font:16px/1.5 Arial,sans-serif;color:#202936;max-width:640px">`
          && `<h1 style="font-size:24px;color:#963742">` && encode( title ) && `</h1>`.
    IF introduction IS NOT INITIAL.
      result = result && `<p>` && encode( introduction ) && `</p>`.
    ENDIF.
    IF rows IS NOT INITIAL.
      result = result && `<table style="border-collapse:collapse;width:100%">`.
      LOOP AT rows INTO row.
        result = result && `<tr><th scope="row" style="text-align:left;padding:8px;background:#f6f2f2">`
              && encode( row-label ) && `</th><td style="padding:8px;text-align:right">`
              && encode( row-value ) && `</td></tr>`.
      ENDLOOP.
      result = result && `</table>`.
    ENDIF.
    IF footer IS NOT INITIAL.
      result = result && `<p style="font-size:14px;color:#536273">` && encode( footer ) && `</p>`.
    ENDIF.
    result = result && `</div>`.
  ENDMETHOD.
ENDCLASS.
