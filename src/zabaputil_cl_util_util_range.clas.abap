CLASS zabaputil_cl_util_util_range DEFINITION PUBLIC
  FINAL CREATE PUBLIC.
  PUBLIC SECTION.

    CONSTANTS:
      BEGIN OF signs,
        including TYPE string VALUE `I`,
        excluding TYPE string VALUE `E`,
      END OF signs.

    CONSTANTS:
      BEGIN OF options,
        equal                TYPE string VALUE `EQ`,
        not_equal            TYPE string VALUE `NE`,
        between              TYPE string VALUE `BT`,
        not_between          TYPE string VALUE `NB`,
        contains_pattern     TYPE string VALUE `CP`,
        not_contains_pattern TYPE string VALUE `NP`,
        greater_than         TYPE string VALUE `GT`,
        greater_equal        TYPE string VALUE `GE`,
        less_equal           TYPE string VALUE `LE`,
        less_than            TYPE string VALUE `LT`,
      END OF options.

    "! Range row: equal to the value.
    "! Never raises: sign and val are taken as given, without a check.
    "! @parameter val    | the value to compare with; goes to low as text
    "! @parameter sign   | the sign of the row: I includes the values that match, E excludes them
    "! @parameter result | one row for a range table: sign, option EQ and low; high stays empty
    CLASS-METHODS eq
      IMPORTING
        val           TYPE clike
        sign          TYPE clike DEFAULT `I`
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_util_context=>ty_s_range.

    "! Range row: not equal to the value.
    "! Never raises: sign and val are taken as given, without a check.
    "! @parameter val    | the value to compare with; goes to low as text
    "! @parameter sign   | the sign of the row: I includes the values that match, E excludes them
    "! @parameter result | one row for a range table: sign, option NE and low; high stays empty
    CLASS-METHODS ne
      IMPORTING
        val           TYPE clike
        sign          TYPE clike DEFAULT `I`
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_util_context=>ty_s_range.

    "! Range row: between low and high.
    "! Never raises: sign and bounds are taken as given, without a check
    "! that low is below high.
    "! @parameter low    | the lower bound; goes to low as text
    "! @parameter high   | the upper bound; goes to high as text
    "! @parameter sign   | the sign of the row: I includes the values that match, E excludes them
    "! @parameter result | one row for a range table: sign, option BT, low and high
    CLASS-METHODS bt
      IMPORTING
        low           TYPE clike
        high          TYPE clike
        sign          TYPE clike DEFAULT `I`
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_util_context=>ty_s_range.

    "! Range row: matches the pattern.
    "! Never raises: sign and pattern are taken as given, without a
    "! check.
    "! @parameter val    | the pattern, goes to low: * for any characters, + for one character, # makes the next character a plain one
    "! @parameter sign   | the sign of the row: I includes the values that match, E excludes them
    "! @parameter result | one row for a range table: sign, option CP and low; high stays empty
    CLASS-METHODS cp
      IMPORTING
        val           TYPE clike
        sign          TYPE clike DEFAULT `I`
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_util_context=>ty_s_range.

    "! Range row: greater than the value.
    "! Never raises: sign and val are taken as given, without a check.
    "! @parameter val    | the value to compare with; goes to low as text
    "! @parameter sign   | the sign of the row: I includes the values that match, E excludes them
    "! @parameter result | one row for a range table: sign, option GT and low; high stays empty
    CLASS-METHODS gt
      IMPORTING
        val           TYPE clike
        sign          TYPE clike DEFAULT `I`
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_util_context=>ty_s_range.

    "! Range row: greater than or equal to the value.
    "! Never raises: sign and val are taken as given, without a check.
    "! @parameter val    | the value to compare with; goes to low as text
    "! @parameter sign   | the sign of the row: I includes the values that match, E excludes them
    "! @parameter result | one row for a range table: sign, option GE and low; high stays empty
    CLASS-METHODS ge
      IMPORTING
        val           TYPE clike
        sign          TYPE clike DEFAULT `I`
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_util_context=>ty_s_range.

    "! Range row: less than the value.
    "! Never raises: sign and val are taken as given, without a check.
    "! @parameter val    | the value to compare with; goes to low as text
    "! @parameter sign   | the sign of the row: I includes the values that match, E excludes them
    "! @parameter result | one row for a range table: sign, option LT and low; high stays empty
    CLASS-METHODS lt
      IMPORTING
        val           TYPE clike
        sign          TYPE clike DEFAULT `I`
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_util_context=>ty_s_range.

    "! Range row: less than or equal to the value.
    "! Never raises: sign and val are taken as given, without a check.
    "! @parameter val    | the value to compare with; goes to low as text
    "! @parameter sign   | the sign of the row: I includes the values that match, E excludes them
    "! @parameter result | one row for a range table: sign, option LE and low; high stays empty
    CLASS-METHODS le
      IMPORTING
        val           TYPE clike
        sign          TYPE clike DEFAULT `I`
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_util_context=>ty_s_range.

    "! Renders several ranges, one per field, as one WHERE clause.
    "! Never raises: the rows are joined as they are, without brackets
    "! and without a check - a row that holds an OR needs brackets of its
    "! own, as get_sql( ) writes them.
    "! @parameter t_sql  | one condition per row, as get_sql( ) gives it; an empty row is left out
    "! @parameter result | the rows joined with AND; empty when every row is empty
    CLASS-METHODS get_sql_multi
      IMPORTING
        t_sql         TYPE string_table
      RETURNING
        VALUE(result) TYPE string.

    "! Takes a field name and a reference to its range table.
    "! Never raises: the field name and the reference are looked at in
    "! get_sql( ) only, which raises for a reference to no table.
    "! @parameter iv_fieldname | the name of the field the condition is for; converted to upper case
    "! @parameter ir_range     | reference to a range table - rows with sign, option, low and high; kept as reference and read at get_sql( )
    METHODS constructor
      IMPORTING
        iv_fieldname TYPE clike
        ir_range     TYPE REF TO data.

    "! Renders the range as the WHERE condition of its field.
    "! Raises when the reference points to something that is no table.
    "! Empty for a reference that is not bound, an empty range and a
    "! field name with other characters than letters, digits, _ and /.
    "! Rows with sign E are negated and joined with AND, a row with an
    "! unknown option is left out, a quote in a value is doubled.
    "! @parameter result | the condition in brackets, e.g. ( MATNR = 'A' OR MATNR LIKE 'B%' ESCAPE '#' ); empty for an empty range
    METHODS get_sql
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

    DATA mv_fieldname TYPE string.
    DATA mr_range     TYPE REF TO data.

ENDCLASS.

CLASS zabaputil_cl_util_util_range IMPLEMENTATION.

  METHOD eq.

    result = VALUE #( sign = sign option = `EQ` low = val ).

  ENDMETHOD.

  METHOD ne.

    result = VALUE #( sign = sign option = `NE` low = val ).

  ENDMETHOD.

  METHOD bt.

    result = VALUE #( sign = sign option = `BT` low = low high = high ).

  ENDMETHOD.

  METHOD cp.

    result = VALUE #( sign = sign option = `CP` low = val ).

  ENDMETHOD.

  METHOD gt.

    result = VALUE #( sign = sign option = `GT` low = val ).

  ENDMETHOD.

  METHOD ge.

    result = VALUE #( sign = sign option = `GE` low = val ).

  ENDMETHOD.

  METHOD lt.

    result = VALUE #( sign = sign option = `LT` low = val ).

  ENDMETHOD.

  METHOD le.

    result = VALUE #( sign = sign option = `LE` low = val ).

  ENDMETHOD.

  METHOD get_sql_multi.

    LOOP AT t_sql INTO DATA(lv_sql).
      IF lv_sql IS INITIAL.
        CONTINUE.
      ENDIF.
      IF result IS NOT INITIAL.
        result = |{ result } AND |.
      ENDIF.
      result = |{ result }{ lv_sql }|.
    ENDLOOP.

  ENDMETHOD.

  METHOD constructor.

    mr_range = ir_range.
    mv_fieldname = |{ to_upper( iv_fieldname ) }|.

  ENDMETHOD.

  METHOD get_sql.

    " the WHERE of the context class, not a second writer of its own: that
    " one ORed an excluding row with the including ones (I EQ A, E EQ B let
    " every row but B through), escaped nothing in a pattern, did not map
    " the + wildcard, and wrote the LIKE form of a pattern back into the
    " caller's range
    DATA lt_range TYPE zabaputil_cl_util_util_context=>ty_t_range.
    FIELD-SYMBOLS <lv_any>   TYPE any.
    FIELD-SYMBOLS <lt_range> TYPE ANY TABLE.

    " a reference to something that is no table: the assignment to the
    " table field symbol below is a runtime error no CATCH sees, and an
    " empty condition would select every row
    ASSIGN mr_range->* TO <lv_any>.
    IF <lv_any> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    IF zabaputil_cl_util_util_context=>rtti_get_type_kind( <lv_any> )
        <> zabaputil_cl_util_util_context=>cv_typedescr_typekind_table.
      RAISE EXCEPTION TYPE zabaputil_cx_util_util_error
        EXPORTING
          val = |RANGE_GET_SQL - the range of { mv_fieldname } is no table|.
    ENDIF.

    ASSIGN mr_range->* TO <lt_range>.
    IF <lt_range> IS NOT ASSIGNED OR <lt_range> IS INITIAL.
      RETURN.
    ENDIF.

    zabaputil_cl_util_util_context=>itab_corresponding( EXPORTING val = <lt_range>
                                                   CHANGING  tab = lt_range ).

    result = zabaputil_cl_util_util_context=>filter_get_sql_where(
                 VALUE #( ( name    = mv_fieldname
                            t_range = lt_range ) ) ).

  ENDMETHOD.

ENDCLASS.
