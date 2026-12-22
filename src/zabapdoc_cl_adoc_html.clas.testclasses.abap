CLASS ltcl_report DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS text_only FOR TESTING.
    METHODS rows_in_order FOR TESTING.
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

  METHOD minimal.
    DATA html TYPE string.
    DATA temp6 TYPE xsdboolean.
    html = zabapdoc_cl_adoc_html=>report( `Ready` ).
    temp6 = boolc( html CS `Ready</h1></div>` AND html NS `<table` ).
    cl_abap_unit_assert=>assert_true( temp6 ).
  ENDMETHOD.
ENDCLASS.
