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
    cl_abap_unit_assert=>assert_char_cp(
        act = zabapdoc_cl_adoc_html=>report( title = `Dispatch`
                                             rows  = VALUE #( ( label = `From` value = `Hamburg` )
                                                              ( label = `To` value = `Cologne` ) ) )
        exp = `*<table*>*From*Hamburg*</tr><tr>*To*Cologne*</table>*` ).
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
    METHODS line_breaks FOR TESTING.
    METHODS cells_carry_font FOR TESTING.
    METHODS button_in_cell FOR TESTING.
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
    " no value closes its attribute or its element, and an ampersand is encoded once
    html->button( text = `<b>Go</b>` href = `https://example.org/?a=1&b="onclick='x'` ).
    html->image( alt = `"><script>` cid = `a-b_c.d@e1` ).
    html->chart( alt = `" onerror="x` base64 = `PHN2Zy8+` ).
    DATA(page) = html->render( ).
    cl_abap_unit_assert=>assert_char_cp(
        act = page
        exp = `*href="https://example.org/?a=1&amp;b=&quot;onclick=&##39;x&##39;">&lt;b&gt;Go&lt;/b&gt;</a>*` ).
    cl_abap_unit_assert=>assert_char_cp( act = page
                                         exp = `*alt="&quot;&gt;&lt;script&gt;" src="cid:a-b_c.d@e1">*` ).
    cl_abap_unit_assert=>assert_char_cp( act = page
                                         exp = `*alt="&quot; onerror=&quot;x" src="data:image/svg+xml;*` ).
  ENDMETHOD.

  METHOD link_needs_https.
    LOOP AT VALUE string_table( ( `` ) ( `https://` ) ( `http://example.org` ) ( `javascript:x` )
                                ( ` https://example.org` ) ) INTO DATA(href).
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

  METHOD line_breaks.
    " a line break is not lost in the text of an element
    html->paragraph( |A <\r\nB\nC| ).
    html->grid( columns = VALUE #( ( |D\nE| ) ) cells = VALUE #( ( VALUE string_table( ( |F\nG| ) ) ) ) ).
    cl_abap_unit_assert=>assert_char_cp( act = html->render( )
                                         exp = `*<p>A &lt;<br>B<br>C</p>*">D<br>E</th>*">F<br>G</td>*` ).
    cl_abap_unit_assert=>assert_char_cp(
        act = zabapdoc_cl_adoc_html=>report( title = `T` introduction = |A\nB| footer = |E\nF|
                                             rows  = VALUE #( ( label = `C` value = |Street 1\nHamburg| ) ) )
        exp = `*<p>A<br>B</p>*">Street 1<br>Hamburg</td>*">E<br>F</p>*` ).
  ENDMETHOD.

  METHOD cells_carry_font.
    " Outlook does not take the font of the element around a table
    html->grid( columns = VALUE #( ( `A` ) ) cells = VALUE #( ( VALUE string_table( ( `B` ) ) ) ) ).
    cl_abap_unit_assert=>assert_char_cp(
        act = html->render( )
        exp = `*<th *font:16px/1.5 *;color:##243745">A</th>*<td *font:16px/1.5 *;color:##243745">B</td>*` ).
    cl_abap_unit_assert=>assert_char_cp(
        act = zabapdoc_cl_adoc_html=>report( title = `T` rows = VALUE #( ( label = `C` value = `D` ) ) )
        exp = `*<th *font:16px/1.5 *;color:##202936">C</th>*<td *font:16px/1.5 *;color:##202936">D</td>*` ).
  ENDMETHOD.

  METHOD button_in_cell.
    " Outlook ignores the padding of a link: the cell has the color and the padding for it
    html->button( text = `Go` href = `https://example.org` ).
    cl_abap_unit_assert=>assert_char_cp(
        act = html->render( )
        exp = `*<table *<td style="background:##963742;mso-padding-alt:10px"><a *text-decoration:none"*>Go</a></td>*` ).
  ENDMETHOD.

  METHOD full_page.
    html->paragraph( `A` ).
    DATA(page) = html->render( abap_true ).
    cl_abap_unit_assert=>assert_char_cp( act = page
                                         exp = `<!doctype html><html>*<body><div*<p>A</p></div></body></html>` ).
    cl_abap_unit_assert=>assert_true( xsdbool( page CS html->render( ) ) ).
  ENDMETHOD.
ENDCLASS.
