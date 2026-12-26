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
    CLEAR temp3.
    temp4-label = `From`.
    temp4-value = `Hamburg`.
    INSERT temp4 INTO TABLE temp3.
    temp4-label = `To`.
    temp4-value = `Cologne`.
    INSERT temp4 INTO TABLE temp3.
    cl_abap_unit_assert=>assert_char_cp(
        act = zabapdoc_cl_adoc_html=>report( title = `Dispatch`
                                             rows  = temp3 )
        exp = `*<table*>*From*Hamburg*</tr><tr>*To*Cologne*</table>*` ).
  ENDMETHOD.

  METHOD compose.
    DATA mail TYPE REF TO zabapdoc_cl_adoc_html.
    DATA temp5 TYPE string_table.
    DATA temp1 TYPE zabapdoc_cl_adoc_html=>ty_cells.
    DATA temp2 TYPE string_table.
    DATA page TYPE string.
    DATA temp4 TYPE xsdboolean.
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
    temp4 = boolc( page CS `A &amp; B` AND page CS `&lt;pump&gt;` AND page CS `cid:logo1`
AND page CS `https://example.org` AND page NS `data:text` AND page NS `hidden` ).
    cl_abap_unit_assert=>assert_true( temp4 ).
  ENDMETHOD.

  METHOD minimal.
    DATA html TYPE string.
    DATA temp5 TYPE xsdboolean.
    html = zabapdoc_cl_adoc_html=>report( `Ready` ).
    temp5 = boolc( html CS `Ready</h1></div>` AND html NS `<table` ).
    cl_abap_unit_assert=>assert_true( temp5 ).
  ENDMETHOD.
ENDCLASS.

CLASS ltcl_compose DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA html TYPE REF TO zabapdoc_cl_adoc_html.
    METHODS setup.
    METHODS compose FOR TESTING.
    METHODS line_ends FOR TESTING.
    METHODS theme FOR TESTING.
    METHODS attributes_encoded FOR TESTING.
    METHODS link_needs_https FOR TESTING.
    METHODS image_needs_plain_cid FOR TESTING.
    METHODS chart_needs_alt_and_base64 FOR TESTING.
    METHODS full_page FOR TESTING.
    METHODS assert_nothing_added.
ENDCLASS.

CLASS ltcl_compose IMPLEMENTATION.
  METHOD setup.
    html = zabapdoc_cl_adoc_html=>create( ).
  ENDMETHOD.

  METHOD assert_nothing_added.
    cl_abap_unit_assert=>assert_equals( act = html->render( )
                                        exp = zabapdoc_cl_adoc_html=>create( )->render( ) ).
  ENDMETHOD.

  METHOD compose.
    html->text_lines( |A & B\nC| )->chart( alt = `Net` base64 = `PHN2Zy8+` ).
    cl_abap_unit_assert=>assert_char_cp( act = html->render( )
                                         exp = `*A &amp; B*</p><p>C*data:image/svg+xml;base64,PHN2Zy8+*` ).
  ENDMETHOD.

  METHOD line_ends.
    " a Windows line end is one line end and leaves nothing in the paragraph
    html->text_lines( |A\r\nB\nC| ).
    cl_abap_unit_assert=>assert_char_cp( act = html->render( ) exp = `*><p>A</p><p>B</p><p>C</p></div>` ).
  ENDMETHOD.

  METHOD theme.
    cl_abap_unit_assert=>assert_char_cp( act = html->heading( `A` )->render( ) exp = `*color:##963742">A</h2>*` ).
    cl_abap_unit_assert=>assert_char_cp(
        act = zabapdoc_cl_adoc_html=>create( `ocean` )->heading( `A` )->render( )
        exp = `*color:##13566D">A</h2>*` ).
    cl_abap_unit_assert=>assert_equals(
        act = zabapdoc_cl_adoc_html=>create( `unknown` )->heading( `A` )->render( )
        exp = html->render( ) ).
  ENDMETHOD.

  METHOD attributes_encoded.
    DATA page TYPE string.
    " no value closes its attribute or its element, and an ampersand is encoded once
    html->button( text = `<b>Go</b>` href = `https://example.org/?a=1&b="onclick='x'` ).
    html->image( alt = `"><script>` cid = `a-b_c.d@e1` ).
    html->chart( alt = `" onerror="x` base64 = `PHN2Zy8+` ).
    page = html->render( ).
    cl_abap_unit_assert=>assert_char_cp(
        act = page
        exp = `*href="https://example.org/?a=1&amp;b=&quot;onclick=&##39;x&##39;">&lt;b&gt;Go&lt;/b&gt;</a>*` ).
    cl_abap_unit_assert=>assert_char_cp( act = page
                                         exp = `*alt="&quot;&gt;&lt;script&gt;" src="cid:a-b_c.d@e1">*` ).
    cl_abap_unit_assert=>assert_char_cp( act = page
                                         exp = `*alt="&quot; onerror=&quot;x" src="data:image/svg+xml;*` ).
  ENDMETHOD.

  METHOD link_needs_https.
    DATA temp3 TYPE string_table.
    DATA temp7 LIKE temp3.
    DATA href LIKE LINE OF temp7.
    CLEAR temp3.
    INSERT `` INTO TABLE temp3.
    INSERT `https://` INTO TABLE temp3.
    INSERT `http://example.org` INTO TABLE temp3.
    INSERT `javascript:x` INTO TABLE temp3.
    INSERT ` https://example.org` INTO TABLE temp3.
    temp7 = temp3.
    LOOP AT temp7 INTO href.
      html = zabapdoc_cl_adoc_html=>create( )->button( text = `A & B` href = href ).
      cl_abap_unit_assert=>assert_char_cp( act = html->render( ) exp = `*">A &amp; B</div>` msg = href ).
    ENDLOOP.
  ENDMETHOD.

  METHOD image_needs_plain_cid.
    html->image( alt = `A` cid = `` )->image( alt = `A` cid = `<logo>` )->image( alt = `A` cid = `x" onerror="y` ).
    assert_nothing_added( ).
  ENDMETHOD.

  METHOD chart_needs_alt_and_base64.
    html->chart( alt = `` base64 = `PHN2Zy8+` )->chart( alt = `A` base64 = `` )->chart( alt = `A` base64 = `" bad` ).
    html->chart( alt = `A` base64 = repeat( val = `A` occ = 2000001 ) ).
    assert_nothing_added( ).
  ENDMETHOD.

  METHOD full_page.
    DATA page TYPE string.
    DATA temp6 TYPE xsdboolean.
    html->paragraph( `A` ).
    page = html->render( abap_true ).
    cl_abap_unit_assert=>assert_char_cp( act = page
                                         exp = `<!doctype html><html>*<body><div*<p>A</p></div></body></html>` ).
    temp6 = boolc( page CS html->render( ) ).
    cl_abap_unit_assert=>assert_true( temp6 ).
  ENDMETHOD.
ENDCLASS.
