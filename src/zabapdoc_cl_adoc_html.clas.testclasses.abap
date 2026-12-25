CLASS ltcl_report DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS text_only FOR TESTING.
    METHODS rows_in_order FOR TESTING.
    METHODS compose FOR TESTING.
    METHODS minimal FOR TESTING.
ENDCLASS.

CLASS ltcl_report IMPLEMENTATION.
  METHOD text_only.
    DATA(html) = zabapdoc_cl_adoc_html=>report(
        title = `A & B` introduction = `<img>` footer = `"Order"`
        rows = VALUE #( ( label = `O'Neil` value = `</td>€` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( html CS `A &amp; B` AND html CS `&lt;img&gt;`
        AND html CS `&quot;Order&quot;` AND html CS `O&#39;Neil` AND html CS `&lt;/td&gt;€`
        AND html NS `<img>` ) ).
  ENDMETHOD.

  METHOD rows_in_order.
    DATA(html) = zabapdoc_cl_adoc_html=>report(
        title = `Dispatch` rows = VALUE #( ( label = `From` value = `Hamburg` )
                                           ( label = `To` value = `Cologne` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( html CP `*<table*>*From*Hamburg*</tr><tr>*To*Cologne*</table>*` ) ).
  ENDMETHOD.

  METHOD compose.
    DATA(mail) = zabapdoc_cl_adoc_html=>create( `ocean` ).
    mail->heading( `A & B` )->paragraph( text = `hidden` enabled = abap_false )->image( alt = `Logo` cid = `logo1` ).
    mail->grid( columns = VALUE #( ( `Product` ) ) cells = VALUE #( ( VALUE string_table( ( `<pump>` ) ) ) ) ).
    mail->button( text = `Open` href = `https://example.org` )->button( text = `Blocked` href = `data:text/plain,x` ).
    DATA(page) = mail->render( abap_true ).
    cl_abap_unit_assert=>assert_true( xsdbool( page CS `A &amp; B` AND page CS `&lt;pump&gt;` AND page CS `cid:logo1`
      AND page CS `https://example.org` AND page NS `data:text` AND page NS `hidden` ) ).
  ENDMETHOD.

  METHOD minimal.
    DATA(html) = zabapdoc_cl_adoc_html=>report( `Ready` ).
    cl_abap_unit_assert=>assert_true( xsdbool( html CS `Ready</h1></div>` AND html NS `<table` ) ).
  ENDMETHOD.
ENDCLASS.

CLASS ltcl_compose DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS compose FOR TESTING.
ENDCLASS.
CLASS ltcl_compose IMPLEMENTATION.
  METHOD compose.
    DATA(h) = zabapdoc_cl_adoc_html=>create( ).
    h->text_lines( |A & B\nC| )->chart( alt = `Net` base64 = `PHN2Zy8+` ).
    DATA(s) = h->render( ).
    cl_abap_unit_assert=>assert_char_cp( act = s exp = `*A &amp; B*</p><p>C*data:image/svg+xml;base64,PHN2Zy8+*` ).
    h->chart( alt = `Reject` base64 = `" bad` ).
    cl_abap_unit_assert=>assert_equals( act = h->render( ) exp = s ).
  ENDMETHOD.
ENDCLASS.
