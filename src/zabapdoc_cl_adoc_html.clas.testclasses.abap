CLASS ltcl_report DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS text_only FOR TESTING.
    METHODS rows_in_order FOR TESTING.
    METHODS compose FOR TESTING.
    METHODS minimal FOR TESTING.
ENDCLASS.

CLASS ltcl_report IMPLEMENTATION.
  METHOD text_only.
    DATA temp1 TYPE zabapdoc_cl_adoc_html=>ty_t_rows.
    DATA temp2 LIKE LINE OF temp1.
    DATA html TYPE string.
    DATA temp3 TYPE xsdboolean.
    CLEAR temp1.
    temp2-label = `O'Neil`.
    temp2-value = `</td>€`.
    INSERT temp2 INTO TABLE temp1.
    html = zabapdoc_cl_adoc_html=>report(
        title = `A & B` introduction = `<img>` footer = `"Order"`
        rows = temp1 ).
    temp3 = boolc( html CS `A &amp; B` AND html CS `&lt;img&gt;`
AND html CS `&quot;Order&quot;` AND html CS `O&#39;Neil` AND html CS `&lt;/td&gt;€`
AND html NS `<img>` ).
    cl_abap_unit_assert=>assert_true( temp3 ).
  ENDMETHOD.

  METHOD rows_in_order.
    DATA temp3 TYPE zabapdoc_cl_adoc_html=>ty_t_rows.
    DATA temp4 LIKE LINE OF temp3.
    DATA html TYPE string.
    DATA temp5 TYPE xsdboolean.
    CLEAR temp3.
    temp4-label = `From`.
    temp4-value = `Hamburg`.
    INSERT temp4 INTO TABLE temp3.
    temp4-label = `To`.
    temp4-value = `Köln`.
    INSERT temp4 INTO TABLE temp3.
    html = zabapdoc_cl_adoc_html=>report(
        title = `Dispatch` rows = temp3 ).
    temp5 = boolc( html CP `*<table*>*From*Hamburg*</tr><tr>*To*Köln*</table>*` ).
    cl_abap_unit_assert=>assert_true( temp5 ).
  ENDMETHOD.

  METHOD compose.
    DATA mail TYPE REF TO zabapdoc_cl_adoc_html.
    DATA temp5 TYPE string_table.
    DATA temp1 TYPE zabapdoc_cl_adoc_html=>ty_cells.
    DATA temp2 TYPE string_table.
    DATA page TYPE string.
    DATA temp6 TYPE xsdboolean.
    mail = zabapdoc_cl_adoc_html=>create( `ocean` ).
    mail->heading( `A & B` )->paragraph( text = `hidden` enabled = abap_false )->image( alt = `Logo` cid = `logo1` ).
    CLEAR temp5.
    INSERT `Product` INTO TABLE temp5.
    CLEAR temp1.
    CLEAR temp2.
    INSERT `<pump>` INTO TABLE temp2.
    INSERT temp2 INTO TABLE temp1.
    mail->grid( columns = temp5 cells = temp1 ).
    mail->button( text = `Open` href = `https://example.org` )->button( text = `Blocked` href = `data:text/plain,x` ).
    page = mail->render( abap_true ).
    temp6 = boolc( page CS `A &amp; B` AND page CS `&lt;pump&gt;` AND page CS `cid:logo1`
AND page CS `https://example.org` AND page NS `data:text` AND page NS `hidden` ).
    cl_abap_unit_assert=>assert_true( temp6 ).
  ENDMETHOD.

  METHOD minimal.
    DATA html TYPE string.
    DATA temp7 TYPE xsdboolean.
    html = zabapdoc_cl_adoc_html=>report( `Ready` ).
    temp7 = boolc( html CS `Ready</h1></div>` AND html NS `<table` ).
    cl_abap_unit_assert=>assert_true( temp7 ).
  ENDMETHOD.
ENDCLASS.

CLASS ltcl_compose DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS compose FOR TESTING.
ENDCLASS.
CLASS ltcl_compose IMPLEMENTATION.
  METHOD compose.
    DATA h TYPE REF TO zabapdoc_cl_adoc_html.
    DATA s TYPE string.
    h = zabapdoc_cl_adoc_html=>create( ).
    h->text_lines( |A & B\nC| )->chart( alt = `Net` base64 = `PHN2Zy8+` ).
    s = h->render( ).
    cl_abap_unit_assert=>assert_char_cp( act = s exp = `*A &amp; B*</p><p>C*data:image/svg+xml;base64,PHN2Zy8+*` ).
    h->chart( alt = `Reject` base64 = `" bad` ).
    cl_abap_unit_assert=>assert_equals( act = h->render( ) exp = s ).
  ENDMETHOD.
ENDCLASS.
