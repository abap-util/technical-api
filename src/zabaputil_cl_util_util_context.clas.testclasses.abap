"! Helper class used by various tests
CLASS ltcl_test_app DEFINITION FOR TESTING.

  PUBLIC SECTION.

    INTERFACES if_serializable_object.

    TYPES:
      BEGIN OF ty_row,
        title    TYPE string,
        value    TYPE string,
        descr    TYPE string,
        icon     TYPE string,
        info     TYPE string,
        selected TYPE abap_bool,
        checkbox TYPE abap_bool,
      END OF ty_row.

    CONSTANTS sv_status TYPE string VALUE `test` ##NEEDED.

    CLASS-DATA sv_var TYPE string.
    CLASS-DATA ss_tab TYPE ty_row.
    CLASS-DATA st_tab TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.

    CLASS-METHODS class_constructor.

    DATA mv_val TYPE string ##NEEDED.
    DATA ms_tab TYPE ty_row ##NEEDED.
    DATA mt_tab TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY ##NEEDED.

  PROTECTED SECTION.

  PRIVATE SECTION.
ENDCLASS.

CLASS ltcl_test_app IMPLEMENTATION.

  METHOD class_constructor.
    sv_var = `test`.
    ss_tab = VALUE #( title = `the_title` value = `the_value` ).
    st_tab = VALUE #( ( title = `test` ) ( title = `test2` ) ).
  ENDMETHOD.

ENDCLASS.

"! ================================================================
"! STRING OPERATIONS - Detailed behavioral tests for JS transpilation
"! ================================================================
CLASS ltcl_string_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " c_trim
    METHODS trim_simple                    FOR TESTING.
    METHODS trim_leading_trailing          FOR TESTING.
    METHODS trim_horizontal_tab            FOR TESTING.
    METHODS trim_empty                     FOR TESTING.
    METHODS trim_no_trim_needed            FOR TESTING.
    METHODS trim_interleaved_blank_tab     FOR TESTING.
    METHODS trim_interleaved_deep          FOR TESTING.
    METHODS trim_only_blanks_and_tabs      FOR TESTING.
    METHODS trim_keeps_inner_whitespace    FOR TESTING.

    " c_trim_upper
    METHODS trim_upper_basic               FOR TESTING.
    METHODS trim_upper_mixed               FOR TESTING.

    " c_trim_lower
    METHODS trim_lower_basic               FOR TESTING.
    METHODS trim_lower_mixed               FOR TESTING.

    " c_contains
    METHODS contains_true                  FOR TESTING.
    METHODS contains_false                 FOR TESTING.
    METHODS contains_empty_sub             FOR TESTING.
    METHODS contains_case_sensitive        FOR TESTING.

    " c_starts_with
    METHODS starts_with_true               FOR TESTING.
    METHODS starts_with_false              FOR TESTING.
    METHODS starts_with_longer_prefix      FOR TESTING.
    METHODS starts_with_empty              FOR TESTING.

    " c_ends_with
    METHODS ends_with_true                 FOR TESTING.
    METHODS ends_with_false                FOR TESTING.
    METHODS ends_with_longer_suffix        FOR TESTING.
    METHODS ends_with_empty                FOR TESTING.

    " c_split
    METHODS split_basic                    FOR TESTING.
    METHODS split_no_sep                   FOR TESTING.
    METHODS split_multi                    FOR TESTING.
    METHODS split_empty_parts              FOR TESTING.

    " c_join
    METHODS join_basic                     FOR TESTING.
    METHODS join_empty_sep                 FOR TESTING.
    METHODS join_single                    FOR TESTING.
    METHODS join_empty_table               FOR TESTING.

    " c_pad_left
    METHODS pad_left_basic                 FOR TESTING.
    METHODS pad_left_no_pad_needed         FOR TESTING.
    METHODS pad_left_already_longer        FOR TESTING.

    " c_pad_right
    METHODS pad_right_basic                FOR TESTING.
    METHODS pad_right_no_pad_needed        FOR TESTING.

    " c_truncate
    METHODS truncate_short_string          FOR TESTING.
    METHODS truncate_exact_length          FOR TESTING.
    METHODS truncate_long_string           FOR TESTING.
    METHODS truncate_custom_ellipsis       FOR TESTING.

    " c_substring_safe
    METHODS substring_safe_normal          FOR TESTING.
    METHODS substring_safe_negative_off    FOR TESTING.
    METHODS substring_safe_beyond_end      FOR TESTING.
    METHODS substring_safe_no_len          FOR TESTING.
    METHODS substring_safe_off_past_len    FOR TESTING.

    " c_replace_all
    METHODS replace_all_basic              FOR TESTING.
    METHODS replace_all_multiple           FOR TESTING.
    METHODS replace_all_no_match           FOR TESTING.

    " c_is_blank
    METHODS is_blank_empty                 FOR TESTING.
    METHODS is_blank_spaces                FOR TESTING.
    METHODS is_blank_not_blank             FOR TESTING.
    METHODS is_blank_tabs                  FOR TESTING.

ENDCLASS.

CLASS ltcl_string_ops IMPLEMENTATION.

  METHOD trim_simple.
    cl_abap_unit_assert=>assert_equals( exp = `hello`
                                        act = zabaputil_cl_util_util_context=>c_trim( `  hello  ` ) ).
  ENDMETHOD.

  METHOD trim_leading_trailing.
    cl_abap_unit_assert=>assert_equals( exp = `test`
                                        act = zabaputil_cl_util_util_context=>c_trim( `   test   ` ) ).
  ENDMETHOD.

  METHOD trim_horizontal_tab.
    DATA(lv_tab) = zabaputil_cl_util_util_context=>cv_char_util_horizontal_tab.
    DATA(lv_val) = lv_tab && `hello` && lv_tab.
    cl_abap_unit_assert=>assert_equals( exp = `hello`
                                        act = zabaputil_cl_util_util_context=>c_trim( lv_val ) ).
  ENDMETHOD.

  METHOD trim_empty.
    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabaputil_cl_util_util_context=>c_trim( `   ` ) ).
  ENDMETHOD.

  METHOD trim_no_trim_needed.
    cl_abap_unit_assert=>assert_equals( exp = `abc`
                                        act = zabaputil_cl_util_util_context=>c_trim( `abc` ) ).
  ENDMETHOD.

  METHOD trim_interleaved_blank_tab.
    " `\t \thello\t \t` - two passes (one of each) leave the inner layer
    " standing, which is what the fixed-point loop is for
    DATA(lv_tab) = zabaputil_cl_util_util_context=>cv_char_util_horizontal_tab.
    DATA(lv_val) = lv_tab && ` ` && lv_tab && `hello` && lv_tab && ` ` && lv_tab.
    cl_abap_unit_assert=>assert_equals( exp = `hello`
                                        act = zabaputil_cl_util_util_context=>c_trim( lv_val ) ).
  ENDMETHOD.

  METHOD trim_interleaved_deep.
    DATA(lv_tab) = zabaputil_cl_util_util_context=>cv_char_util_horizontal_tab.
    DATA(lv_val) = ` ` && lv_tab && ` ` && lv_tab && ` ` && lv_tab && `x`
                && lv_tab && ` ` && lv_tab && ` ` && lv_tab && ` `.
    cl_abap_unit_assert=>assert_equals( exp = `x`
                                        act = zabaputil_cl_util_util_context=>c_trim( lv_val ) ).
  ENDMETHOD.

  METHOD trim_only_blanks_and_tabs.
    DATA(lv_tab) = zabaputil_cl_util_util_context=>cv_char_util_horizontal_tab.
    DATA(lv_val) = ` ` && lv_tab && ` ` && lv_tab && ` `.
    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabaputil_cl_util_util_context=>c_trim( lv_val ) ).
  ENDMETHOD.

  METHOD trim_keeps_inner_whitespace.
    " only the ends are stripped - a tab between two words stays
    DATA(lv_tab) = zabaputil_cl_util_util_context=>cv_char_util_horizontal_tab.
    DATA(lv_exp) = `a` && lv_tab && ` b`.
    DATA(lv_val) = ` ` && lv_tab && lv_exp && lv_tab && ` `.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = zabaputil_cl_util_util_context=>c_trim( lv_val ) ).
  ENDMETHOD.

  METHOD trim_upper_basic.
    cl_abap_unit_assert=>assert_equals( exp = `HELLO`
                                        act = zabaputil_cl_util_util_context=>c_trim_upper( `  hello  ` ) ).
  ENDMETHOD.

  METHOD trim_upper_mixed.
    cl_abap_unit_assert=>assert_equals( exp = `HELLO WORLD`
                                        act = zabaputil_cl_util_util_context=>c_trim_upper( `  Hello World  ` ) ).
  ENDMETHOD.

  METHOD trim_lower_basic.
    cl_abap_unit_assert=>assert_equals( exp = `hello`
                                        act = zabaputil_cl_util_util_context=>c_trim_lower( `  HELLO  ` ) ).
  ENDMETHOD.

  METHOD trim_lower_mixed.
    cl_abap_unit_assert=>assert_equals( exp = `hello world`
                                        act = zabaputil_cl_util_util_context=>c_trim_lower( `  Hello World  ` ) ).
  ENDMETHOD.

  METHOD contains_true.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_contains( val = `Hello World` sub = `World` ) ).
  ENDMETHOD.

  METHOD contains_false.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>c_contains( val = `Hello World` sub = `xyz` ) ).
  ENDMETHOD.

  METHOD contains_empty_sub.
    " CS with empty string is always true in ABAP
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_contains( val = `Hello` sub = `` ) ).
  ENDMETHOD.

  METHOD contains_case_sensitive.
    " ABAP CS is case-insensitive
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_contains( val = `Hello World` sub = `hello` ) ).
  ENDMETHOD.

  METHOD starts_with_true.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_starts_with( val = `Hello World` prefix = `Hello` ) ).
  ENDMETHOD.

  METHOD starts_with_false.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>c_starts_with( val = `Hello World` prefix = `World` ) ).
  ENDMETHOD.

  METHOD starts_with_longer_prefix.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>c_starts_with( val = `Hi` prefix = `Hello` ) ).
  ENDMETHOD.

  METHOD starts_with_empty.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_starts_with( val = `Hello` prefix = `` ) ).
  ENDMETHOD.

  METHOD ends_with_true.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_ends_with( val = `Hello World` suffix = `World` ) ).
  ENDMETHOD.

  METHOD ends_with_false.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>c_ends_with( val = `Hello World` suffix = `Hello` ) ).
  ENDMETHOD.

  METHOD ends_with_longer_suffix.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>c_ends_with( val = `Hi` suffix = `Hello` ) ).
  ENDMETHOD.

  METHOD ends_with_empty.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_ends_with( val = `Hello` suffix = `` ) ).
  ENDMETHOD.

  METHOD split_basic.
    DATA(lt_result) = zabaputil_cl_util_util_context=>c_split( val = `a,b,c` sep = `,` ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lt_result ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a` act = lt_result[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = `b` act = lt_result[ 2 ] ).
    cl_abap_unit_assert=>assert_equals( exp = `c` act = lt_result[ 3 ] ).
  ENDMETHOD.

  METHOD split_no_sep.
    DATA(lt_result) = zabaputil_cl_util_util_context=>c_split( val = `hello` sep = `,` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_result ) ).
    cl_abap_unit_assert=>assert_equals( exp = `hello` act = lt_result[ 1 ] ).
  ENDMETHOD.

  METHOD split_multi.
    DATA(lt_result) = zabaputil_cl_util_util_context=>c_split( val = `one::two::three` sep = `::` ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lt_result ) ).
    cl_abap_unit_assert=>assert_equals( exp = `one` act = lt_result[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = `two` act = lt_result[ 2 ] ).
    cl_abap_unit_assert=>assert_equals( exp = `three` act = lt_result[ 3 ] ).
  ENDMETHOD.

  METHOD split_empty_parts.
    DATA(lt_result) = zabaputil_cl_util_util_context=>c_split( val = `a;;b` sep = `;` ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lt_result ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a` act = lt_result[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = `` act = lt_result[ 2 ] ).
    cl_abap_unit_assert=>assert_equals( exp = `b` act = lt_result[ 3 ] ).
  ENDMETHOD.

  METHOD join_basic.
    DATA(lt_tab) = VALUE string_table( ( `a` ) ( `b` ) ( `c` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a,b,c`
                                        act = zabaputil_cl_util_util_context=>c_join( tab = lt_tab sep = `,` ) ).
  ENDMETHOD.

  METHOD join_empty_sep.
    DATA(lt_tab) = VALUE string_table( ( `a` ) ( `b` ) ( `c` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `abc`
                                        act = zabaputil_cl_util_util_context=>c_join( tab = lt_tab ) ).
  ENDMETHOD.

  METHOD join_single.
    DATA(lt_tab) = VALUE string_table( ( `hello` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `hello`
                                        act = zabaputil_cl_util_util_context=>c_join( tab = lt_tab sep = `,` ) ).
  ENDMETHOD.

  METHOD join_empty_table.
    DATA(lt_tab) = VALUE string_table( ).
    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabaputil_cl_util_util_context=>c_join( tab = lt_tab sep = `,` ) ).
  ENDMETHOD.

  METHOD pad_left_basic.
    cl_abap_unit_assert=>assert_equals( exp = `005`
                                        act = zabaputil_cl_util_util_context=>c_pad_left( val = `5` len = 3 pad = '0' ) ).
  ENDMETHOD.

  METHOD pad_left_no_pad_needed.
    cl_abap_unit_assert=>assert_equals( exp = `123`
                                        act = zabaputil_cl_util_util_context=>c_pad_left( val = `123` len = 3 pad = '0' ) ).
  ENDMETHOD.

  METHOD pad_left_already_longer.
    cl_abap_unit_assert=>assert_equals( exp = `12345`
                                        act = zabaputil_cl_util_util_context=>c_pad_left( val = `12345` len = 3 pad = '0' ) ).
  ENDMETHOD.

  METHOD pad_right_basic.
    " After fix: pad is now converted to string internally, so space padding works
    cl_abap_unit_assert=>assert_equals( exp = `hi   `
                                        act = zabaputil_cl_util_util_context=>c_pad_right( val = `hi` len = 5 ) ).
  ENDMETHOD.

  METHOD pad_right_no_pad_needed.
    cl_abap_unit_assert=>assert_equals( exp = `hello`
                                        act = zabaputil_cl_util_util_context=>c_pad_right( val = `hello` len = 5 ) ).
  ENDMETHOD.

  METHOD truncate_short_string.
    cl_abap_unit_assert=>assert_equals( exp = `Hi`
                                        act = zabaputil_cl_util_util_context=>c_truncate( val = `Hi` max = 10 ) ).
  ENDMETHOD.

  METHOD truncate_exact_length.
    cl_abap_unit_assert=>assert_equals( exp = `Hello`
                                        act = zabaputil_cl_util_util_context=>c_truncate( val = `Hello` max = 5 ) ).
  ENDMETHOD.

  METHOD truncate_long_string.
    cl_abap_unit_assert=>assert_equals( exp = `Hell...`
                                        act = zabaputil_cl_util_util_context=>c_truncate( val = `Hello World` max = 7 ) ).
  ENDMETHOD.

  METHOD truncate_custom_ellipsis.
    cl_abap_unit_assert=>assert_equals( exp = `Hello~`
                                        act = zabaputil_cl_util_util_context=>c_truncate( val = `Hello World` max = 6 ellipsis = `~` ) ).
  ENDMETHOD.

  METHOD substring_safe_normal.
    cl_abap_unit_assert=>assert_equals( exp = `llo`
                                        act = zabaputil_cl_util_util_context=>c_substring_safe( val = `Hello` off = 2 len = 3 ) ).
  ENDMETHOD.

  METHOD substring_safe_negative_off.
    " Negative offset should be treated as 0
    cl_abap_unit_assert=>assert_equals( exp = `He`
                                        act = zabaputil_cl_util_util_context=>c_substring_safe( val = `Hello` off = -1 len = 2 ) ).
  ENDMETHOD.

  METHOD substring_safe_beyond_end.
    " len extends beyond string end - should return rest
    cl_abap_unit_assert=>assert_equals( exp = `lo`
                                        act = zabaputil_cl_util_util_context=>c_substring_safe( val = `Hello` off = 3 len = 99 ) ).
  ENDMETHOD.

  METHOD substring_safe_no_len.
    " len = -1 means rest of string
    cl_abap_unit_assert=>assert_equals( exp = `llo`
                                        act = zabaputil_cl_util_util_context=>c_substring_safe( val = `Hello` off = 2 ) ).
  ENDMETHOD.

  METHOD substring_safe_off_past_len.
    " offset beyond string length -> empty
    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabaputil_cl_util_util_context=>c_substring_safe( val = `Hi` off = 10 len = 5 ) ).
  ENDMETHOD.

  METHOD replace_all_basic.
    cl_abap_unit_assert=>assert_equals( exp = `hello world`
                                        act = zabaputil_cl_util_util_context=>c_replace_all( val = `hello_world` sub = `_` new_val = ` ` ) ).
  ENDMETHOD.

  METHOD replace_all_multiple.
    cl_abap_unit_assert=>assert_equals( exp = `a-b-c`
                                        act = zabaputil_cl_util_util_context=>c_replace_all( val = `a.b.c` sub = `.` new_val = `-` ) ).
  ENDMETHOD.

  METHOD replace_all_no_match.
    cl_abap_unit_assert=>assert_equals( exp = `hello`
                                        act = zabaputil_cl_util_util_context=>c_replace_all( val = `hello` sub = `x` new_val = `y` ) ).
  ENDMETHOD.

  METHOD is_blank_empty.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_is_blank( `` ) ).
  ENDMETHOD.

  METHOD is_blank_spaces.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_is_blank( `   ` ) ).
  ENDMETHOD.

  METHOD is_blank_not_blank.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>c_is_blank( `hi` ) ).
  ENDMETHOD.

  METHOD is_blank_tabs.
    DATA(lv_val) = zabaputil_cl_util_util_context=>cv_char_util_horizontal_tab.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_is_blank( lv_val ) ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! BOOLEAN OPERATIONS
"! ================================================================
CLASS ltcl_boolean_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS check_by_name_abap_bool        FOR TESTING.
    METHODS check_by_name_xsdboolean       FOR TESTING.
    METHODS check_by_name_flag             FOR TESTING.
    METHODS check_by_name_xflag            FOR TESTING.
    METHODS check_by_name_xfeld            FOR TESTING.
    METHODS check_by_name_wdy_boolean      FOR TESTING.
    METHODS check_by_name_boole_d          FOR TESTING.
    METHODS check_by_name_os_boolean       FOR TESTING.
    METHODS check_by_name_not_bool         FOR TESTING.
    METHODS check_by_name_empty            FOR TESTING.

    METHODS abap2json_true                 FOR TESTING.
    METHODS abap2json_false                FOR TESTING.
    METHODS abap2json_non_boolean          FOR TESTING.

    METHODS check_by_data_abap_bool        FOR TESTING.
    METHODS check_by_data_string           FOR TESTING.

    METHODS ui5_msg_type_e                 FOR TESTING.
    METHODS ui5_msg_type_s                 FOR TESTING.
    METHODS ui5_msg_type_w                 FOR TESTING.
    METHODS ui5_msg_type_i                 FOR TESTING.
    METHODS ui5_msg_type_other             FOR TESTING.

ENDCLASS.

CLASS ltcl_boolean_ops IMPLEMENTATION.

  METHOD check_by_name_abap_bool.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>boolean_check_by_name( `ABAP_BOOL` ) ).
  ENDMETHOD.

  METHOD check_by_name_xsdboolean.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>boolean_check_by_name( `XSDBOOLEAN` ) ).
  ENDMETHOD.

  METHOD check_by_name_flag.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>boolean_check_by_name( `FLAG` ) ).
  ENDMETHOD.

  METHOD check_by_name_xflag.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>boolean_check_by_name( `XFLAG` ) ).
  ENDMETHOD.

  METHOD check_by_name_xfeld.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>boolean_check_by_name( `XFELD` ) ).
  ENDMETHOD.

  METHOD check_by_name_wdy_boolean.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>boolean_check_by_name( `WDY_BOOLEAN` ) ).
  ENDMETHOD.

  METHOD check_by_name_boole_d.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>boolean_check_by_name( `BOOLE_D` ) ).
  ENDMETHOD.

  METHOD check_by_name_os_boolean.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>boolean_check_by_name( `OS_BOOLEAN` ) ).
  ENDMETHOD.

  METHOD check_by_name_not_bool.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>boolean_check_by_name( `STRING` ) ).
  ENDMETHOD.

  METHOD check_by_name_empty.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>boolean_check_by_name( `` ) ).
  ENDMETHOD.

  METHOD abap2json_true.
    cl_abap_unit_assert=>assert_equals( exp = `true`
                                        act = zabaputil_cl_util_util_context=>boolean_abap_2_json( abap_true ) ).
  ENDMETHOD.

  METHOD abap2json_false.
    cl_abap_unit_assert=>assert_equals( exp = `false`
                                        act = zabaputil_cl_util_util_context=>boolean_abap_2_json( abap_false ) ).
  ENDMETHOD.

  METHOD abap2json_non_boolean.
    " Non-boolean value is passed through unchanged
    DATA lv_val TYPE string VALUE `something`.
    cl_abap_unit_assert=>assert_equals( exp = `something`
                                        act = zabaputil_cl_util_util_context=>boolean_abap_2_json( lv_val ) ).
  ENDMETHOD.

  METHOD check_by_data_abap_bool.
    DATA lv_bool TYPE abap_bool VALUE abap_true.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>boolean_check_by_data( lv_bool ) ).
  ENDMETHOD.

  METHOD check_by_data_string.
    DATA lv_str TYPE string VALUE `X`.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>boolean_check_by_data( lv_str ) ).
  ENDMETHOD.

  METHOD ui5_msg_type_e.
    cl_abap_unit_assert=>assert_equals( exp = `Error` act = zabaputil_cl_util_util_context=>ui5_get_msg_type( `E` ) ).
  ENDMETHOD.

  METHOD ui5_msg_type_s.
    cl_abap_unit_assert=>assert_equals( exp = `Success` act = zabaputil_cl_util_util_context=>ui5_get_msg_type( `S` ) ).
  ENDMETHOD.

  METHOD ui5_msg_type_w.
    cl_abap_unit_assert=>assert_equals( exp = `Warning` act = zabaputil_cl_util_util_context=>ui5_get_msg_type( `W` ) ).
  ENDMETHOD.

  METHOD ui5_msg_type_i.
    cl_abap_unit_assert=>assert_equals( exp = `Information` act = zabaputil_cl_util_util_context=>ui5_get_msg_type( `I` ) ).
  ENDMETHOD.

  METHOD ui5_msg_type_other.
    " any other type maps to Information - A (abort) and X (exit) are the
    " two SAP message types above E, so they are errors, never information
    cl_abap_unit_assert=>assert_equals( exp = `Information` act = zabaputil_cl_util_util_context=>ui5_get_msg_type( `Z` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Error` act = zabaputil_cl_util_util_context=>ui5_get_msg_type( `X` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Error` act = zabaputil_cl_util_util_context=>ui5_get_msg_type( `A` ) ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! URL PARAMETER OPERATIONS
"! ================================================================
CLASS ltcl_url_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS param_get_basic                FOR TESTING.
    METHODS param_get_case_insensitive     FOR TESTING.
    METHODS param_get_not_found            FOR TESTING.
    METHODS param_get_encoded              FOR TESTING.
    METHODS param_get_encoded_bare         FOR TESTING.

    METHODS param_get_tab_basic            FOR TESTING.
    METHODS param_get_tab_multiple         FOR TESTING.
    METHODS param_get_tab_with_question    FOR TESTING.

    METHODS param_create_url_basic         FOR TESTING.
    METHODS param_create_url_single        FOR TESTING.
    METHODS param_create_url_empty         FOR TESTING.

    METHODS param_set_new_param            FOR TESTING.
    METHODS param_set_existing_param       FOR TESTING.

    METHODS param_get_tab_normalizes_name  FOR TESTING.
    METHODS param_get_tab_no_phantom       FOR TESTING.

    METHODS app_url_drops_app_hash         FOR TESTING.
    METHODS app_url_keeps_shell_hash       FOR TESTING.

ENDCLASS.

CLASS ltcl_url_ops IMPLEMENTATION.

  METHOD param_get_basic.
    cl_abap_unit_assert=>assert_equals(
        exp = `world`
        act = zabaputil_cl_util_util_context=>url_param_get( val = `hello` url = `hello=world&foo=bar` ) ).
  ENDMETHOD.

  METHOD param_get_case_insensitive.
    cl_abap_unit_assert=>assert_equals(
        exp = `world`
        act = zabaputil_cl_util_util_context=>url_param_get( val = `HELLO` url = `hello=world&foo=bar` ) ).
  ENDMETHOD.

  METHOD param_get_not_found.
    cl_abap_unit_assert=>assert_equals(
        exp = ``
        act = zabaputil_cl_util_util_context=>url_param_get( val = `missing` url = `hello=world` ) ).
  ENDMETHOD.

  METHOD param_get_encoded.
    " a percent-encoded query is decoded where the launchpad puts one: in
    " the sap-startup-params value. It used to be decoded wherever it
    " appeared, which is what tore an encoded `&` inside an ordinary value
    " apart - see url_encoded_value_survives
    cl_abap_unit_assert=>assert_equals(
        exp = `world`
        act = zabaputil_cl_util_util_context=>url_param_get(
                  val = `hello`
                  url = `sap-startup-params=hello%3Dworld%26foo%3Dbar` ) ).
  ENDMETHOD.

  METHOD param_get_encoded_bare.
    " and NOT outside it: a bare `%3D` is a literal character of the value
    " it stands in, not a separator waiting to be decoded
    cl_abap_unit_assert=>assert_equals(
        exp = ``
        act = zabaputil_cl_util_util_context=>url_param_get( val = `hello`
                                                        url = `hello%3Dworld` ) ).
  ENDMETHOD.

  METHOD param_get_tab_basic.
    DATA(lt_result) = zabaputil_cl_util_util_context=>url_param_get_tab( `name=john&age=30` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_result ) ).
    cl_abap_unit_assert=>assert_equals( exp = `name` act = lt_result[ 1 ]-n ).
    cl_abap_unit_assert=>assert_equals( exp = `john` act = lt_result[ 1 ]-v ).
    cl_abap_unit_assert=>assert_equals( exp = `age` act = lt_result[ 2 ]-n ).
    cl_abap_unit_assert=>assert_equals( exp = `30` act = lt_result[ 2 ]-v ).
  ENDMETHOD.

  METHOD param_get_tab_multiple.
    DATA(lt_result) = zabaputil_cl_util_util_context=>url_param_get_tab( `a=1&b=2&c=3` ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lt_result ) ).
  ENDMETHOD.

  METHOD param_get_tab_with_question.
    DATA(lt_result) = zabaputil_cl_util_util_context=>url_param_get_tab( `?name=john&age=30` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_result ) ).
    cl_abap_unit_assert=>assert_equals( exp = `name` act = lt_result[ 1 ]-n ).
  ENDMETHOD.

  METHOD param_create_url_basic.
    DATA(lt_params) = VALUE zabaputil_cl_util_util_context=>ty_t_name_value(
        ( n = `name` v = `john` )
        ( n = `age` v = `30` ) ).
    DATA(lv_result) = zabaputil_cl_util_util_context=>url_param_create_url( lt_params ).
    cl_abap_unit_assert=>assert_equals( exp = `name=john&age=30`
                                        act = lv_result ).
  ENDMETHOD.

  METHOD param_create_url_single.
    DATA(lt_params) = VALUE zabaputil_cl_util_util_context=>ty_t_name_value( ( n = `key` v = `val` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `key=val`
                                        act = zabaputil_cl_util_util_context=>url_param_create_url( lt_params ) ).
  ENDMETHOD.

  METHOD param_create_url_empty.
    DATA(lt_params) = VALUE zabaputil_cl_util_util_context=>ty_t_name_value( ).
    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabaputil_cl_util_util_context=>url_param_create_url( lt_params ) ).
  ENDMETHOD.

  METHOD param_set_new_param.
    DATA(lv_result) = zabaputil_cl_util_util_context=>url_param_set( url = `a=1&b=2`
                                                     name = `c`
                                                     value = `3` ).
    " Result should contain all three params
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_contains( val = lv_result sub = `c=3` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_contains( val = lv_result sub = `a=1` ) ).
  ENDMETHOD.

  METHOD param_set_existing_param.
    DATA(lv_result) = zabaputil_cl_util_util_context=>url_param_set( url = `a=1&b=2`
                                                     name = `b`
                                                     value = `99` ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_contains( val = lv_result sub = `b=99` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>c_contains( val = lv_result sub = `b=2` ) ).
  ENDMETHOD.

  METHOD param_get_tab_normalizes_name.
    " url_param_get / url_param_set look up with c_trim_lower, so the stored
    " name has to be lower case for a mixed-case URL to resolve at all. The
    " value keeps its original case.
    DATA(lt_result) = zabaputil_cl_util_util_context=>url_param_get_tab( `https://h/p?APP_START=MixedCase` ).
    cl_abap_unit_assert=>assert_equals( exp = `app_start` act = lt_result[ 1 ]-n ).
    cl_abap_unit_assert=>assert_equals( exp = `MixedCase` act = lt_result[ 1 ]-v ).

    cl_abap_unit_assert=>assert_equals(
        exp = `MixedCase`
        act = zabaputil_cl_util_util_context=>url_param_get( val = `app_start`
                                                        url = `?APP_START=MixedCase` ) ).
  ENDMETHOD.

  METHOD param_get_tab_no_phantom.
    " an empty segment (empty search string, trailing &) must not become a
    " nameless row - url_param_create_url would write it back out as `=&`
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>url_param_get_tab( `` ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = 1
        act = lines( zabaputil_cl_util_util_context=>url_param_get_tab( `?a=1&` ) ) ).
  ENDMETHOD.

  METHOD app_url_drops_app_hash.
    " the app-owned hash (route or app-state, leading `/`) must be dropped -
    " a consumer backend prefers it over app_start, so keeping it would
    " re-open the current app instead of the requested one
    cl_abap_unit_assert=>assert_equals(
        exp = `https://h/p?app_start=zcl_new`
        act = zabaputil_cl_util_util_context=>app_get_url( classname = `ZCL_NEW`
                                                      origin    = `https://h`
                                                      pathname  = `/p`
                                                      search    = ``
                                                      hash      = `#/app/ZCL_OLD/DRAFT1` ) ).
  ENDMETHOD.

  METHOD app_url_keeps_shell_hash.
    " inside the launchpad the shell part of the hash survives, only the app
    " part after `&/` is cut
    cl_abap_unit_assert=>assert_equals(
        exp = `https://h/p?app_start=zcl_new#Shell-home`
        act = zabaputil_cl_util_util_context=>app_get_url( classname = `ZCL_NEW`
                                                      origin    = `https://h`
                                                      pathname  = `/p`
                                                      search    = ``
                                                      hash      = `#Shell-home&/app/ZCL_OLD/DRAFT1` ) ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! VALIDATION HELPERS
"! ================================================================
CLASS ltcl_validation DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " check_is_email
    METHODS email_valid                    FOR TESTING.
    METHODS email_no_at                    FOR TESTING.
    METHODS email_no_dot_in_domain         FOR TESTING.
    METHODS email_multiple_at              FOR TESTING.
    METHODS email_empty                    FOR TESTING.
    METHODS email_no_local_part            FOR TESTING.

    " check_is_numeric_string
    METHODS numeric_integer                FOR TESTING.
    METHODS numeric_negative               FOR TESTING.
    METHODS numeric_decimal_dot            FOR TESTING.
    METHODS numeric_decimal_comma          FOR TESTING.
    METHODS numeric_plus_sign              FOR TESTING.
    METHODS numeric_letters                FOR TESTING.
    METHODS numeric_empty                  FOR TESTING.
    METHODS numeric_spaces_trimmed         FOR TESTING.

    " check_is_guid
    METHODS guid_valid_32                  FOR TESTING.
    METHODS guid_valid_with_dashes         FOR TESTING.
    METHODS guid_too_short                 FOR TESTING.
    METHODS guid_invalid_chars             FOR TESTING.
    METHODS guid_lowercase                 FOR TESTING.

    " check_max_length
    METHODS max_length_within              FOR TESTING.
    METHODS max_length_exact               FOR TESTING.
    METHODS max_length_exceeded            FOR TESTING.

    " check_is_date_valid
    METHODS date_valid_basic               FOR TESTING.
    METHODS date_invalid_format            FOR TESTING.

ENDCLASS.

CLASS ltcl_validation IMPLEMENTATION.

  METHOD email_valid.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_email( `user@example.com` ) ).
  ENDMETHOD.

  METHOD email_no_at.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_email( `userexample.com` ) ).
  ENDMETHOD.

  METHOD email_no_dot_in_domain.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_email( `user@localhost` ) ).
  ENDMETHOD.

  METHOD email_multiple_at.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_email( `user@@example.com` ) ).
  ENDMETHOD.

  METHOD email_empty.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_email( `` ) ).
  ENDMETHOD.

  METHOD email_no_local_part.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_email( `@example.com` ) ).
  ENDMETHOD.

  METHOD numeric_integer.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_numeric_string( `12345` ) ).
  ENDMETHOD.

  METHOD numeric_negative.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_numeric_string( `-42` ) ).
  ENDMETHOD.

  METHOD numeric_decimal_dot.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_numeric_string( `3.14` ) ).
  ENDMETHOD.

  METHOD numeric_decimal_comma.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_numeric_string( `3,14` ) ).
  ENDMETHOD.

  METHOD numeric_plus_sign.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_numeric_string( `+99` ) ).
  ENDMETHOD.

  METHOD numeric_letters.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_numeric_string( `12abc` ) ).
  ENDMETHOD.

  METHOD numeric_empty.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_numeric_string( `` ) ).
  ENDMETHOD.

  METHOD numeric_spaces_trimmed.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_numeric_string( `  42  ` ) ).
  ENDMETHOD.

  METHOD guid_valid_32.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_guid( `A1B2C3D4E5F6A7B8C9D0E1F2A3B4C5D6` ) ).
  ENDMETHOD.

  METHOD guid_valid_with_dashes.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_guid( `A1B2C3D4-E5F6-A7B8-C9D0-E1F2A3B4C5D6` ) ).
  ENDMETHOD.

  METHOD guid_too_short.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_guid( `A1B2C3D4` ) ).
  ENDMETHOD.

  METHOD guid_invalid_chars.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_guid( `G1B2C3D4E5F6A7B8C9D0E1F2A3B4C5D6` ) ).
  ENDMETHOD.

  METHOD guid_lowercase.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_guid( `a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6` ) ).
  ENDMETHOD.

  METHOD max_length_within.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_max_length( val = `hi` max = 10 ) ).
  ENDMETHOD.

  METHOD max_length_exact.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_max_length( val = `hello` max = 5 ) ).
  ENDMETHOD.

  METHOD max_length_exceeded.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_max_length( val = `hello world` max = 5 ) ).
  ENDMETHOD.

  METHOD date_valid_basic.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_date_valid( `2024-03-15` ) ).
  ENDMETHOD.

  METHOD date_invalid_format.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_date_valid( `not-a-date` ) ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! NUMBER CONVERSION
"! ================================================================
CLASS ltcl_number_conv DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " conv_number_to_string
    METHODS num2str_integer                FOR TESTING.
    METHODS num2str_decimal_2              FOR TESTING.
    METHODS num2str_decimal_0              FOR TESTING.
    METHODS num2str_thousands              FOR TESTING.
    METHODS num2str_negative               FOR TESTING.
    METHODS num2str_pad_decimals           FOR TESTING.

    " conv_string_to_number
    METHODS str2num_integer                FOR TESTING.
    METHODS str2num_negative               FOR TESTING.
    METHODS str2num_decimal_dot            FOR TESTING.
    METHODS str2num_decimal_comma          FOR TESTING.
    METHODS str2num_thousands_comma        FOR TESTING.
    METHODS str2num_invalid                FOR TESTING.

ENDCLASS.

CLASS ltcl_number_conv IMPLEMENTATION.

  METHOD num2str_integer.
    cl_abap_unit_assert=>assert_equals( exp = `42`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string( val = 42 ) ).
  ENDMETHOD.

  METHOD num2str_decimal_2.
    cl_abap_unit_assert=>assert_equals( exp = `3.14`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string( val = CONV decfloat34( '3.14' ) decimals = 2 ) ).
  ENDMETHOD.

  METHOD num2str_decimal_0.
    cl_abap_unit_assert=>assert_equals( exp = `3`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string( val = CONV decfloat34( '3.14' ) decimals = 0 ) ).
  ENDMETHOD.

  METHOD num2str_thousands.
    cl_abap_unit_assert=>assert_equals( exp = `1,000,000`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string( val = 1000000 sep_thousands = ',' ) ).
  ENDMETHOD.

  METHOD num2str_negative.
    DATA(lv_result) = zabaputil_cl_util_util_context=>conv_number_to_string( val = -42 sep_thousands = ',' ).
    cl_abap_unit_assert=>assert_equals( exp = `-42` act = lv_result ).
  ENDMETHOD.

  METHOD num2str_pad_decimals.
    cl_abap_unit_assert=>assert_equals( exp = `5.00`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string( val = 5 decimals = 2 ) ).
  ENDMETHOD.

  METHOD str2num_integer.
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 42 )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `42` ) ).
  ENDMETHOD.

  METHOD str2num_negative.
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( -7 )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `-7` ) ).
  ENDMETHOD.

  METHOD str2num_decimal_dot.
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '3.14' )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `3.14` ) ).
  ENDMETHOD.

  METHOD str2num_decimal_comma.
    " Comma as last separator => decimal
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '3.14' )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `3,14` ) ).
  ENDMETHOD.

  METHOD str2num_thousands_comma.
    " Comma followed by dot => thousands separator
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '1000.50' )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `1,000.50` ) ).
  ENDMETHOD.

  METHOD str2num_invalid.
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 0 )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `abc` ) ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! DATE CONVERSION
"! ================================================================
CLASS ltcl_date_conv DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS str_to_date_default            FOR TESTING.
    METHODS str_to_date_dd_mm_yyyy         FOR TESTING.
    METHODS str_to_date_mm_dd_yyyy         FOR TESTING.
    METHODS str_to_date_no_separators      FOR TESTING.

    METHODS date_to_str_default            FOR TESTING.
    METHODS date_to_str_dd_mm_yyyy         FOR TESTING.
    METHODS date_to_str_custom_sep         FOR TESTING.

    METHODS roundtrip                      FOR TESTING.

ENDCLASS.

CLASS ltcl_date_conv IMPLEMENTATION.

  METHOD str_to_date_default.
    " Default format YYYY-MM-DD
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20240315` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( `2024-03-15` ) ).
  ENDMETHOD.

  METHOD str_to_date_dd_mm_yyyy.
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20240315` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val = `15.03.2024`
                                                                                   format = `DD.MM.YYYY` ) ).
  ENDMETHOD.

  METHOD str_to_date_mm_dd_yyyy.
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20240315` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val = `03/15/2024`
                                                                                   format = `MM/DD/YYYY` ) ).
  ENDMETHOD.

  METHOD str_to_date_no_separators.
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20240315` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val = `20240315`
                                                                                   format = `YYYYMMDD` ) ).
  ENDMETHOD.

  METHOD date_to_str_default.
    cl_abap_unit_assert=>assert_equals( exp = `2024-03-15`
                                        act = zabaputil_cl_util_util_context=>conv_date_to_string( CONV d( `20240315` ) ) ).
  ENDMETHOD.

  METHOD date_to_str_dd_mm_yyyy.
    cl_abap_unit_assert=>assert_equals( exp = `15.03.2024`
                                        act = zabaputil_cl_util_util_context=>conv_date_to_string( val = CONV d( `20240315` )
                                                                                   format = `DD.MM.YYYY` ) ).
  ENDMETHOD.

  METHOD date_to_str_custom_sep.
    cl_abap_unit_assert=>assert_equals( exp = `03/15/2024`
                                        act = zabaputil_cl_util_util_context=>conv_date_to_string( val = CONV d( `20240315` )
                                                                                   format = `MM/DD/YYYY` ) ).
  ENDMETHOD.

  METHOD roundtrip.
    DATA(lv_date) = CONV d( `20241225` ).
    DATA(lv_str) = zabaputil_cl_util_util_context=>conv_date_to_string( lv_date ).
    DATA(lv_back) = zabaputil_cl_util_util_context=>conv_string_to_date( lv_str ).
    cl_abap_unit_assert=>assert_equals( exp = lv_date act = lv_back ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! FILTER / RANGE / TOKEN OPERATIONS
"! ================================================================
CLASS ltcl_filter_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " filter_get_range_by_token
    METHODS token_eq                       FOR TESTING.
    METHODS token_lt                       FOR TESTING.
    METHODS token_le                       FOR TESTING.
    METHODS token_gt                       FOR TESTING.
    METHODS token_ge                       FOR TESTING.
    METHODS token_cp                       FOR TESTING.
    METHODS token_bt                       FOR TESTING.
    METHODS token_plain_value              FOR TESTING.
    METHODS token_empty_value              FOR TESTING.

    " conv_get_bintab_by_xstring
    METHODS bintab_flat_lines              FOR TESTING.
    METHODS bintab_struct_lines            FOR TESTING.
    METHODS bintab_empty                   FOR TESTING.

    " conv_exit
    METHODS conv_exit_unknown_exit         FOR TESTING.
    METHODS conv_exit_alpha_from           FOR TESTING.

    " filter_get_range_by_value / filter_get_range_t_by_value_t
    METHODS value_eq                       FOR TESTING.
    METHODS value_cp                       FOR TESTING.
    METHODS value_initial                  FOR TESTING.
    METHODS value_t_sorted_distinct        FOR TESTING.
    METHODS value_t_keeps_blank            FOR TESTING.

    " filter_get_sql_where
    METHODS sql_where_eq                   FOR TESTING.
    METHODS sql_where_bt                   FOR TESTING.
    METHODS sql_where_cp                   FOR TESTING.
    METHODS sql_where_multiple_fields      FOR TESTING.
    METHODS sql_where_exclude              FOR TESTING.

    " filter_get_multi_by_sql_where roundtrip
    METHODS sql_roundtrip_eq               FOR TESTING.
    METHODS sql_roundtrip_bt               FOR TESTING.
    METHODS sql_roundtrip_like             FOR TESTING.

    " filter_get_token_range_mapping
    METHODS token_range_mapping            FOR TESTING.

    " filter_itab
    METHODS filter_itab_basic              FOR TESTING.

    " filter_get_sql_by_sql_string
    METHODS sql_by_string_basic            FOR TESTING.

ENDCLASS.

CLASS ltcl_filter_ops IMPLEMENTATION.

  METHOD bintab_flat_lines.
    TYPES ty_x4 TYPE x LENGTH 4.
    DATA lt_bin TYPE STANDARD TABLE OF ty_x4 WITH EMPTY KEY.
    zabaputil_cl_util_util_context=>conv_get_bintab_by_xstring( EXPORTING val    = CONV xstring( `AABBCCDDEE` )
                                                           IMPORTING result = lt_bin ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_bin ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV ty_x4( `AABBCCDD` ) act = lt_bin[ 1 ] ).
    " the last line is padded with zero bytes
    cl_abap_unit_assert=>assert_equals( exp = CONV ty_x4( `EE000000` ) act = lt_bin[ 2 ] ).
  ENDMETHOD.

  METHOD bintab_struct_lines.
    " the BAPICONTEN shape: a structure whose first component holds the bytes
    TYPES:
      BEGIN OF ty_s_line,
        line TYPE x LENGTH 3,
      END OF ty_s_line.
    DATA lt_bin TYPE STANDARD TABLE OF ty_s_line WITH EMPTY KEY.
    zabaputil_cl_util_util_context=>conv_get_bintab_by_xstring( EXPORTING val    = CONV xstring( `010203040506` )
                                                           IMPORTING result = lt_bin ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_bin ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `040506` ) act = CONV xstring( lt_bin[ 2 ]-line ) ).
  ENDMETHOD.

  METHOD bintab_empty.
    TYPES ty_x4 TYPE x LENGTH 4.
    DATA lt_bin TYPE STANDARD TABLE OF ty_x4 WITH EMPTY KEY.
    lt_bin = VALUE #( ( CONV ty_x4( `FFFFFFFF` ) ) ).
    zabaputil_cl_util_util_context=>conv_get_bintab_by_xstring( EXPORTING val    = VALUE xstring( )
                                                           IMPORTING result = lt_bin ).
    cl_abap_unit_assert=>assert_initial( lt_bin ).
  ENDMETHOD.

  METHOD conv_exit_unknown_exit.
    " an exit that does not exist raises, with a text - VALUE stays
    DATA lv_value TYPE string VALUE `ABC`.
    TRY.
        zabaputil_cl_util_util_context=>conv_exit( EXPORTING convexit = `ZZNONE`
                                              CHANGING  value    = lv_value ).
        cl_abap_unit_assert=>fail( `no exception` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_not_initial( lx_error->get_text( ) ).
    ENDTRY.
    cl_abap_unit_assert=>assert_equals( exp = `ABC` act = lv_value ).
  ENDMETHOD.

  METHOD conv_exit_alpha_from.
    " FROM into a longer target: ALPHA pads to the target's length
    DATA lv_target TYPE c LENGTH 10.
    DATA lo_descr  TYPE REF TO cl_abap_typedescr.
    " the JS runtime has no function modules - nothing to run there
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = `TFDIR`
                                         RECEIVING  p_descr_ref    = lo_descr
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    zabaputil_cl_util_util_context=>conv_exit( EXPORTING convexit = `ALPHA`
                                                    from     = `123`
                                          CHANGING  value    = lv_target ).
    cl_abap_unit_assert=>assert_equals( exp = `0000000123` act = lv_target ).
  ENDMETHOD.

  METHOD value_eq.
    " no `*` - EQ; a `+` is no wildcard here, it stays a character
    DATA(lt_range) = zabaputil_cl_util_util_context=>filter_get_range_by_value( `A+B` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_range ) ).
    cl_abap_unit_assert=>assert_equals( exp = `I`   act = lt_range[ 1 ]-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ`  act = lt_range[ 1 ]-option ).
    cl_abap_unit_assert=>assert_equals( exp = `A+B` act = lt_range[ 1 ]-low ).
  ENDMETHOD.

  METHOD value_cp.
    DATA(lt_range) = zabaputil_cl_util_util_context=>filter_get_range_by_value( `MAT*` ).
    cl_abap_unit_assert=>assert_equals( exp = `CP`   act = lt_range[ 1 ]-option ).
    cl_abap_unit_assert=>assert_equals( exp = `MAT*` act = lt_range[ 1 ]-low ).
  ENDMETHOD.

  METHOD value_initial.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>filter_get_range_by_value( `` ) ).
  ENDMETHOD.

  METHOD value_t_sorted_distinct.
    DATA(lt_range) = zabaputil_cl_util_util_context=>filter_get_range_t_by_value_t(
        VALUE #( ( `B` ) ( `A*` ) ( `B` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_range ) ).
    cl_abap_unit_assert=>assert_equals( exp = `A*` act = lt_range[ 1 ]-low ).
    cl_abap_unit_assert=>assert_equals( exp = `CP` act = lt_range[ 1 ]-option ).
    cl_abap_unit_assert=>assert_equals( exp = `B`  act = lt_range[ 2 ]-low ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ` act = lt_range[ 2 ]-option ).
  ENDMETHOD.

  METHOD value_t_keeps_blank.
    " an empty value asks for "blank" on purpose - it is not dropped
    DATA(lt_range) = zabaputil_cl_util_util_context=>filter_get_range_t_by_value_t(
        VALUE #( ( `` ) ( `X` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_range ) ).
    cl_abap_unit_assert=>assert_equals( exp = ``   act = lt_range[ 1 ]-low ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ` act = lt_range[ 1 ]-option ).
  ENDMETHOD.

  METHOD token_eq.
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `=100` ).
    cl_abap_unit_assert=>assert_equals( exp = `I` act = ls_range-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ` act = ls_range-option ).
    cl_abap_unit_assert=>assert_equals( exp = `100` act = ls_range-low ).
  ENDMETHOD.

  METHOD token_lt.
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `<50` ).
    cl_abap_unit_assert=>assert_equals( exp = `I` act = ls_range-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `LT` act = ls_range-option ).
    cl_abap_unit_assert=>assert_equals( exp = `50` act = ls_range-low ).
  ENDMETHOD.

  METHOD token_le.
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `<=50` ).
    cl_abap_unit_assert=>assert_equals( exp = `I` act = ls_range-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `LE` act = ls_range-option ).
    cl_abap_unit_assert=>assert_equals( exp = `50` act = ls_range-low ).
  ENDMETHOD.

  METHOD token_gt.
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `>10` ).
    cl_abap_unit_assert=>assert_equals( exp = `I` act = ls_range-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `GT` act = ls_range-option ).
    cl_abap_unit_assert=>assert_equals( exp = `10` act = ls_range-low ).
  ENDMETHOD.

  METHOD token_ge.
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `>=10` ).
    cl_abap_unit_assert=>assert_equals( exp = `I` act = ls_range-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `GE` act = ls_range-option ).
    cl_abap_unit_assert=>assert_equals( exp = `10` act = ls_range-low ).
  ENDMETHOD.

  METHOD token_cp.
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `*test*` ).
    cl_abap_unit_assert=>assert_equals( exp = `I` act = ls_range-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `CP` act = ls_range-option ).
    " the pattern keeps its asterisks - they make it a pattern for IN and LIKE
    cl_abap_unit_assert=>assert_equals( exp = `*test*` act = ls_range-low ).
  ENDMETHOD.

  METHOD token_bt.
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `10...20` ).
    cl_abap_unit_assert=>assert_equals( exp = `I` act = ls_range-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `BT` act = ls_range-option ).
    cl_abap_unit_assert=>assert_equals( exp = `10` act = ls_range-low ).
    cl_abap_unit_assert=>assert_equals( exp = `20` act = ls_range-high ).
  ENDMETHOD.

  METHOD token_plain_value.
    " Plain value without operator means EQ
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `hello` ).
    cl_abap_unit_assert=>assert_equals( exp = `I` act = ls_range-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ` act = ls_range-option ).
    cl_abap_unit_assert=>assert_equals( exp = `hello` act = ls_range-low ).
  ENDMETHOD.

  METHOD token_empty_value.
    " the empty-value token of filter_get_token_range_mapping - it was read
    " as LT `leer>`
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `<leer>` ).
    cl_abap_unit_assert=>assert_equals( exp = `I` act = ls_range-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ` act = ls_range-option ).
    cl_abap_unit_assert=>assert_initial( ls_range-low ).

    ls_range = zabaputil_cl_util_util_context=>filter_get_range_by_token( `!(<leer>)` ).
    cl_abap_unit_assert=>assert_equals( exp = `E` act = ls_range-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ` act = ls_range-option ).
    cl_abap_unit_assert=>assert_initial( ls_range-low ).
  ENDMETHOD.

  METHOD sql_where_eq.
    DATA(lt_filter) = VALUE zabaputil_cl_util_util_context=>ty_t_filter_multi(
        ( name = `STATUS` t_range = VALUE #( ( sign = `I` option = `EQ` low = `A` ) ) ) ).
    DATA(lv_result) = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ).
    cl_abap_unit_assert=>assert_equals( exp = `( STATUS = 'A' )` act = lv_result ).
  ENDMETHOD.

  METHOD sql_where_bt.
    DATA(lt_filter) = VALUE zabaputil_cl_util_util_context=>ty_t_filter_multi(
        ( name = `AMOUNT` t_range = VALUE #( ( sign = `I` option = `BT` low = `10` high = `20` ) ) ) ).
    DATA(lv_result) = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ).
    cl_abap_unit_assert=>assert_equals( exp = `( AMOUNT BETWEEN '10' AND '20' )` act = lv_result ).
  ENDMETHOD.

  METHOD sql_where_cp.
    DATA(lt_filter) = VALUE zabaputil_cl_util_util_context=>ty_t_filter_multi(
        ( name = `NAME` t_range = VALUE #( ( sign = `I` option = `CP` low = `*test*` ) ) ) ).
    DATA(lv_result) = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ).
    cl_abap_unit_assert=>assert_equals( exp = `( NAME LIKE '%test%' ESCAPE '#' )` act = lv_result ).
  ENDMETHOD.

  METHOD sql_where_multiple_fields.
    DATA(lt_filter) = VALUE zabaputil_cl_util_util_context=>ty_t_filter_multi(
        ( name = `A` t_range = VALUE #( ( sign = `I` option = `EQ` low = `1` ) ) )
        ( name = `B` t_range = VALUE #( ( sign = `I` option = `EQ` low = `2` ) ) ) ).
    DATA(lv_result) = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ).
    cl_abap_unit_assert=>assert_equals( exp = `( A = '1' ) AND ( B = '2' )` act = lv_result ).
  ENDMETHOD.

  METHOD sql_where_exclude.
    " Sign E with EQ should become NE
    DATA(lt_filter) = VALUE zabaputil_cl_util_util_context=>ty_t_filter_multi(
        ( name = `STATUS` t_range = VALUE #( ( sign = `E` option = `EQ` low = `X` ) ) ) ).
    DATA(lv_result) = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ).
    cl_abap_unit_assert=>assert_equals( exp = `( STATUS <> 'X' )` act = lv_result ).
  ENDMETHOD.

  METHOD sql_roundtrip_eq.
    DATA(lt_filter) = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `STATUS = 'A'` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_filter ) ).
    cl_abap_unit_assert=>assert_equals( exp = `STATUS` act = lt_filter[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ` act = lt_filter[ 1 ]-t_range[ 1 ]-option ).
    cl_abap_unit_assert=>assert_equals( exp = `A` act = lt_filter[ 1 ]-t_range[ 1 ]-low ).
  ENDMETHOD.

  METHOD sql_roundtrip_bt.
    " After BETWEEN-fix: works without parentheses too
    DATA(lt_filter) = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `AMOUNT BETWEEN '10' AND '20'` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_filter ) ).
    cl_abap_unit_assert=>assert_equals( exp = `BT` act = lt_filter[ 1 ]-t_range[ 1 ]-option ).
    cl_abap_unit_assert=>assert_equals( exp = `10` act = lt_filter[ 1 ]-t_range[ 1 ]-low ).
    cl_abap_unit_assert=>assert_equals( exp = `20` act = lt_filter[ 1 ]-t_range[ 1 ]-high ).
  ENDMETHOD.

  METHOD sql_roundtrip_like.
    DATA(lt_filter) = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `NAME LIKE '%hello%'` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_filter ) ).
    cl_abap_unit_assert=>assert_equals( exp = `CP` act = lt_filter[ 1 ]-t_range[ 1 ]-option ).
    cl_abap_unit_assert=>assert_equals( exp = `*hello*` act = lt_filter[ 1 ]-t_range[ 1 ]-low ).
  ENDMETHOD.

  METHOD token_range_mapping.
    DATA(lt_result) = zabaputil_cl_util_util_context=>filter_get_token_range_mapping( ).
    cl_abap_unit_assert=>assert_not_initial( lt_result ).
    " Verify core mappings
    cl_abap_unit_assert=>assert_equals( exp = `={LOW}` act = lt_result[ n = `EQ` ]-v ).
    cl_abap_unit_assert=>assert_equals( exp = `<{LOW}` act = lt_result[ n = `LT` ]-v ).
    cl_abap_unit_assert=>assert_equals( exp = `>{LOW}` act = lt_result[ n = `GT` ]-v ).
    cl_abap_unit_assert=>assert_equals( exp = `{LOW}...{HIGH}` act = lt_result[ n = `BT` ]-v ).
  ENDMETHOD.

  METHOD filter_itab_basic.
    TYPES: BEGIN OF ty_row, name TYPE string, status TYPE string, END OF ty_row.
    DATA lt_tab TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    lt_tab = VALUE #( ( name = `A` status = `open` )
                      ( name = `B` status = `closed` )
                      ( name = `C` status = `open` ) ).

    DATA(lt_filter) = VALUE zabaputil_cl_util_util_context=>ty_t_filter_multi(
        ( name = `STATUS` t_range = VALUE #( ( sign = `I` option = `EQ` low = `open` ) ) ) ).

    zabaputil_cl_util_util_context=>filter_itab( EXPORTING filter = lt_filter CHANGING val = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_tab ) ).
    cl_abap_unit_assert=>assert_equals( exp = `A` act = lt_tab[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `C` act = lt_tab[ 2 ]-name ).
  ENDMETHOD.

  METHOD sql_by_string_basic.
    DATA(ls_result) = zabaputil_cl_util_util_context=>filter_get_sql_by_sql_string( `SELECT FROM MARA WHERE MTART = 'FERT'` ).
    cl_abap_unit_assert=>assert_equals( exp = `MARA` act = ls_result-tabname ).
    cl_abap_unit_assert=>assert_not_initial( ls_result-where ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! DEEP COMPARISON & FIELD ACCESS
"! ================================================================
CLASS ltcl_deep_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " data_equals
    METHODS equals_same_string             FOR TESTING.
    METHODS equals_different_string        FOR TESTING.
    METHODS equals_same_int                FOR TESTING.
    METHODS equals_same_structure          FOR TESTING.
    METHODS equals_different_structure     FOR TESTING.
    METHODS equals_text_and_number         FOR TESTING.
    METHODS equals_unlike_kinds            FOR TESTING.

    " data_diff
    METHODS diff_no_change                 FOR TESTING.
    METHODS diff_one_field                 FOR TESTING.
    METHODS diff_multiple_fields           FOR TESTING.

    " data_get_by_path
    METHODS get_by_path_simple             FOR TESTING.
    METHODS get_by_path_nested             FOR TESTING.
    METHODS get_by_path_invalid            FOR TESTING.

    " data_set_by_path
    METHODS set_by_path_simple             FOR TESTING.

ENDCLASS.

CLASS ltcl_deep_ops IMPLEMENTATION.

  METHOD equals_same_string.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>data_equals( a = `hello` b = `hello` ) ).
  ENDMETHOD.

  METHOD equals_different_string.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_equals( a = `hello` b = `world` ) ).
  ENDMETHOD.

  METHOD equals_same_int.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>data_equals( a = 42 b = 42 ) ).
  ENDMETHOD.

  METHOD equals_same_structure.
    TYPES: BEGIN OF ty, a TYPE string, b TYPE i, END OF ty.
    DATA(ls_a) = VALUE ty( a = `x` b = 1 ).
    DATA(ls_b) = VALUE ty( a = `x` b = 1 ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>data_equals( a = ls_a b = ls_b ) ).
  ENDMETHOD.

  METHOD equals_different_structure.
    TYPES: BEGIN OF ty, a TYPE string, b TYPE i, END OF ty.
    DATA(ls_a) = VALUE ty( a = `x` b = 1 ).
    DATA(ls_b) = VALUE ty( a = `x` b = 2 ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_equals( a = ls_a b = ls_b ) ).
  ENDMETHOD.

  METHOD equals_text_and_number.
    " a text that is no number against a number: not equal, and not the
    " runtime error the plain comparison ends in
    DATA lv_code   TYPE c LENGTH 3 VALUE `LH`.
    DATA lv_digits TYPE n LENGTH 4 VALUE `0100`.
    DATA lv_price  TYPE p LENGTH 8 DECIMALS 2 VALUE `100.00`.

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_equals( a = `LH` b = 100 ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_equals( a = 100 b = `LH` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_equals( a = lv_code b = lv_price ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_equals( a = lv_code b = lv_digits ) ).

    " and one that is a number still compares as one
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>data_equals( a = `100` b = 100 ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>data_equals( a = 100 b = `100` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>data_equals( a = `100` b = lv_price ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>data_equals( a = lv_digits b = `100` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_equals( a = `101` b = 100 ) ).
  ENDMETHOD.

  METHOD equals_unlike_kinds.
    " a structure, a table or a reference is only ever equal to its own kind
    TYPES: BEGIN OF ty, a TYPE string, b TYPE i, END OF ty.
    DATA(ls_row) = VALUE ty( a = `x` b = 1 ).
    DATA(lt_rows) = VALUE string_table( ( `x` ) ).
    DATA(lr_row) = REF #( ls_row ).

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_equals( a = ls_row b = 1 ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_equals( a = `x` b = lt_rows ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_equals( a = lt_rows b = ls_row ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_equals( a = lr_row b = ls_row ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>data_equals( a = lt_rows b = lt_rows ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>data_equals( a = lr_row b = lr_row ) ).
  ENDMETHOD.

  METHOD diff_no_change.
    TYPES: BEGIN OF ty, name TYPE string, value TYPE string, END OF ty.
    DATA(ls_old) = VALUE ty( name = `A` value = `1` ).
    DATA(ls_new) = VALUE ty( name = `A` value = `1` ).
    DATA(lt_diff) = zabaputil_cl_util_util_context=>data_diff( old = ls_old new = ls_new ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lines( lt_diff ) ).
  ENDMETHOD.

  METHOD diff_one_field.
    TYPES: BEGIN OF ty, name TYPE string, value TYPE string, END OF ty.
    DATA(ls_old) = VALUE ty( name = `A` value = `1` ).
    DATA(ls_new) = VALUE ty( name = `A` value = `2` ).
    DATA(lt_diff) = zabaputil_cl_util_util_context=>data_diff( old = ls_old new = ls_new ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_diff ) ).
    cl_abap_unit_assert=>assert_equals( exp = `VALUE` act = lt_diff[ 1 ]-fieldname ).
    cl_abap_unit_assert=>assert_equals( exp = `1` act = lt_diff[ 1 ]-old_value ).
    cl_abap_unit_assert=>assert_equals( exp = `2` act = lt_diff[ 1 ]-new_value ).
  ENDMETHOD.

  METHOD diff_multiple_fields.
    TYPES: BEGIN OF ty, name TYPE string, value TYPE string, END OF ty.
    DATA(ls_old) = VALUE ty( name = `A` value = `1` ).
    DATA(ls_new) = VALUE ty( name = `B` value = `2` ).
    DATA(lt_diff) = zabaputil_cl_util_util_context=>data_diff( old = ls_old new = ls_new ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_diff ) ).
  ENDMETHOD.

  METHOD get_by_path_simple.
    TYPES: BEGIN OF ty, name TYPE string, value TYPE string, END OF ty.
    DATA(ls_data) = VALUE ty( name = `hello` value = `world` ).
    cl_abap_unit_assert=>assert_equals( exp = `hello`
                                        act = zabaputil_cl_util_util_context=>data_get_by_path( data = ls_data path = `name` ) ).
  ENDMETHOD.

  METHOD get_by_path_nested.
    TYPES: BEGIN OF ty_inner, city TYPE string, END OF ty_inner.
    TYPES: BEGIN OF ty, name TYPE string, address TYPE ty_inner, END OF ty.
    DATA(ls_data) = VALUE ty( name = `John` address = VALUE #( city = `Berlin` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Berlin`
                                        act = zabaputil_cl_util_util_context=>data_get_by_path( data = ls_data path = `address-city` ) ).
  ENDMETHOD.

  METHOD get_by_path_invalid.
    TYPES: BEGIN OF ty, name TYPE string, END OF ty.
    DATA(ls_data) = VALUE ty( name = `hello` ).
    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabaputil_cl_util_util_context=>data_get_by_path( data = ls_data path = `nonexistent` ) ).
  ENDMETHOD.

  METHOD set_by_path_simple.
    TYPES: BEGIN OF ty, name TYPE string, value TYPE string, END OF ty.
    DATA ls_data TYPE ty.
    ls_data-name = `old`.
    zabaputil_cl_util_util_context=>data_set_by_path( EXPORTING path = `name` value = `new` CHANGING data = ls_data ).
    cl_abap_unit_assert=>assert_equals( exp = `new` act = ls_data-name ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! ITAB OPERATIONS
"! ================================================================
CLASS ltcl_itab_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS sort_by_ascending              FOR TESTING.
    METHODS sort_by_descending             FOR TESTING.
    METHODS sort_by_stable                 FOR TESTING.

    METHODS slice_basic                    FOR TESTING.
    METHODS slice_from_only                FOR TESTING.
    METHODS slice_to_exceeds               FOR TESTING.

    METHODS paginate_page_1                FOR TESTING.
    METHODS paginate_page_2                FOR TESTING.
    METHODS paginate_total_pages            FOR TESTING.

    METHODS count_by_basic                 FOR TESTING.

    METHODS filter_by_val_basic            FOR TESTING.
    METHODS filter_by_val_case_ignore      FOR TESTING.
    METHODS filter_by_val_keeps_rows       FOR TESTING.
    METHODS filter_by_val_fields_subset    FOR TESTING.

    METHODS corresponding_basic            FOR TESTING.

    METHODS get_by_struc_basic             FOR TESTING.

    METHODS csv_roundtrip                  FOR TESTING.

    METHODS csv_deep_column                FOR TESTING.
    METHODS csv_include_columns            FOR TESTING.

    METHODS json_roundtrip                 FOR TESTING.

ENDCLASS.

CLASS ltcl_itab_ops IMPLEMENTATION.

  METHOD sort_by_ascending.
    TYPES: BEGIN OF ty, name TYPE string, value TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( name = `C` value = 3 ) ( name = `A` value = 1 ) ( name = `B` value = 2 ) ).
    zabaputil_cl_util_util_context=>itab_sort_by( EXPORTING fieldname = `NAME` CHANGING tab = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = `A` act = lt_tab[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `B` act = lt_tab[ 2 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `C` act = lt_tab[ 3 ]-name ).
  ENDMETHOD.

  METHOD sort_by_stable.
    " rows with the same key keep their order, in both directions
    TYPES: BEGIN OF ty, name TYPE string, value TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( name = `b1` value = 2 ) ( name = `a1` value = 1 ) ( name = `b2` value = 2 )
                      ( name = `a2` value = 1 ) ( name = `b3` value = 2 ) ).

    zabaputil_cl_util_util_context=>itab_sort_by( EXPORTING fieldname = `VALUE` CHANGING tab = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = `a1 a2 b1 b2 b3`
                                        act = concat_lines_of( table = VALUE string_table( FOR r IN lt_tab ( r-name ) )
                                                               sep   = ` ` ) ).

    zabaputil_cl_util_util_context=>itab_sort_by( EXPORTING fieldname  = `VALUE`
                                                       descending = abap_true
                                             CHANGING  tab        = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = `b1 b2 b3 a1 a2`
                                        act = concat_lines_of( table = VALUE string_table( FOR r IN lt_tab ( r-name ) )
                                                               sep   = ` ` ) ).
  ENDMETHOD.

  METHOD sort_by_descending.
    TYPES: BEGIN OF ty, name TYPE string, value TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( name = `A` value = 1 ) ( name = `C` value = 3 ) ( name = `B` value = 2 ) ).
    zabaputil_cl_util_util_context=>itab_sort_by( EXPORTING fieldname = `VALUE` descending = abap_true CHANGING tab = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lt_tab[ 1 ]-value ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lt_tab[ 2 ]-value ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lt_tab[ 3 ]-value ).
  ENDMETHOD.

  METHOD slice_basic.
    TYPES: BEGIN OF ty, id TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( id = 1 ) ( id = 2 ) ( id = 3 ) ( id = 4 ) ( id = 5 ) ).
    DATA(lr_result) = zabaputil_cl_util_util_context=>itab_slice( tab = lt_tab from = 2 to = 4 ).
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    ASSIGN lr_result->* TO <tab>.
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( <tab> ) ).
  ENDMETHOD.

  METHOD slice_from_only.
    TYPES: BEGIN OF ty, id TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( id = 1 ) ( id = 2 ) ( id = 3 ) ).
    DATA(lr_result) = zabaputil_cl_util_util_context=>itab_slice( tab = lt_tab from = 2 ).
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    ASSIGN lr_result->* TO <tab>.
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( <tab> ) ).
  ENDMETHOD.

  METHOD slice_to_exceeds.
    TYPES: BEGIN OF ty, id TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( id = 1 ) ( id = 2 ) ).
    DATA(lr_result) = zabaputil_cl_util_util_context=>itab_slice( tab = lt_tab from = 1 to = 99 ).
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    ASSIGN lr_result->* TO <tab>.
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( <tab> ) ).
  ENDMETHOD.

  METHOD paginate_page_1.
    TYPES: BEGIN OF ty, id TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( id = 1 ) ( id = 2 ) ( id = 3 ) ( id = 4 ) ( id = 5 ) ).
    DATA lr_result TYPE REF TO data.
    DATA lv_total_count TYPE i.
    DATA lv_total_pages TYPE i.
    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab = lt_tab page = 1 page_size = 2
                                   IMPORTING result = lr_result total_count = lv_total_count total_pages = lv_total_pages ).
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    ASSIGN lr_result->* TO <tab>.
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( <tab> ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5 act = lv_total_count ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lv_total_pages ).
  ENDMETHOD.

  METHOD paginate_page_2.
    TYPES: BEGIN OF ty, id TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( id = 1 ) ( id = 2 ) ( id = 3 ) ( id = 4 ) ( id = 5 ) ).
    DATA lr_result TYPE REF TO data.
    DATA lv_total_count TYPE i.
    DATA lv_total_pages TYPE i.
    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab = lt_tab page = 2 page_size = 2
                                   IMPORTING result = lr_result total_count = lv_total_count total_pages = lv_total_pages ).
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    ASSIGN lr_result->* TO <tab>.
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( <tab> ) ).
  ENDMETHOD.

  METHOD paginate_total_pages.
    TYPES: BEGIN OF ty, id TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( id = 1 ) ( id = 2 ) ( id = 3 ) ).
    DATA lr_result TYPE REF TO data.
    DATA lv_total_count TYPE i.
    DATA lv_total_pages TYPE i.
    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab = lt_tab page = 1 page_size = 2
                                   IMPORTING result = lr_result total_count = lv_total_count total_pages = lv_total_pages ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lv_total_pages ).
  ENDMETHOD.

  METHOD count_by_basic.
    TYPES: BEGIN OF ty, category TYPE string, name TYPE string, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( category = `A` name = `1` ) ( category = `B` name = `2` )
                      ( category = `A` name = `3` ) ( category = `A` name = `4` ) ).
    DATA(lt_result) = zabaputil_cl_util_util_context=>itab_count_by( tab = lt_tab fieldname = `CATEGORY` ).
    cl_abap_unit_assert=>assert_equals( exp = `3` act = lt_result[ n = `A` ]-v ).
    cl_abap_unit_assert=>assert_equals( exp = `1` act = lt_result[ n = `B` ]-v ).
  ENDMETHOD.

  METHOD filter_by_val_basic.
    TYPES: BEGIN OF ty, name TYPE string, city TYPE string, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( name = `Alice` city = `Berlin` )
                      ( name = `Bob` city = `Paris` )
                      ( name = `Charlie` city = `Berlin` ) ).
    zabaputil_cl_util_util_context=>itab_filter_by_val( EXPORTING val = `Berlin` CHANGING tab = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_tab ) ).
  ENDMETHOD.

  METHOD filter_by_val_case_ignore.
    TYPES: BEGIN OF ty, name TYPE string, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( name = `HELLO` ) ( name = `world` ) ( name = `Hello` ) ).
    zabaputil_cl_util_util_context=>itab_filter_by_val( EXPORTING val = `hello` ignore_case = abap_true CHANGING tab = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_tab ) ).
  ENDMETHOD.

  METHOD filter_by_val_keeps_rows.
    " guards the DELETE ... INDEX in itab_filter_by_val: with a plain DELETE the
    " wrong rows are removed as soon as several non-matching rows are dropped
    TYPES: BEGIN OF ty, name TYPE string, city TYPE string, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( name = `Alice`   city = `Paris` )
                      ( name = `Bob`     city = `Berlin` )
                      ( name = `Charlie` city = `Rome` )
                      ( name = `Dave`    city = `Berlin` )
                      ( name = `Eve`     city = `Madrid` ) ).
    zabaputil_cl_util_util_context=>itab_filter_by_val( EXPORTING val = `Berlin`
                                                   CHANGING  tab = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_tab ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Bob`  act = lt_tab[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `Dave` act = lt_tab[ 2 ]-name ).
  ENDMETHOD.

  METHOD filter_by_val_fields_subset.
    " only the listed field is searched, the match in the other column is ignored
    TYPES: BEGIN OF ty, name TYPE string, city TYPE string, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( name = `Berlin` city = `Paris` )
                      ( name = `Bob`    city = `Berlin` ) ).
    zabaputil_cl_util_util_context=>itab_filter_by_val(
      EXPORTING val    = `Berlin`
                fields = VALUE string_table( ( `CITY` ) )
      CHANGING  tab    = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_tab ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Bob` act = lt_tab[ 1 ]-name ).
  ENDMETHOD.

  METHOD corresponding_basic.
    TYPES: BEGIN OF ty_src, a TYPE string, b TYPE string, c TYPE string, END OF ty_src.
    TYPES: BEGIN OF ty_dst, a TYPE string, b TYPE string, END OF ty_dst.
    DATA lt_src TYPE STANDARD TABLE OF ty_src WITH EMPTY KEY.
    DATA lt_dst TYPE STANDARD TABLE OF ty_dst WITH EMPTY KEY.
    lt_src = VALUE #( ( a = `1` b = `2` c = `3` ) ).
    zabaputil_cl_util_util_context=>itab_corresponding( EXPORTING val = lt_src CHANGING tab = lt_dst ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_dst ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1` act = lt_dst[ 1 ]-a ).
    cl_abap_unit_assert=>assert_equals( exp = `2` act = lt_dst[ 1 ]-b ).
  ENDMETHOD.

  METHOD get_by_struc_basic.
    TYPES: BEGIN OF ty, name TYPE string, value TYPE string, END OF ty.
    DATA(ls_data) = VALUE ty( name = `hello` value = `world` ).
    DATA(lt_result) = zabaputil_cl_util_util_context=>itab_get_by_struc( ls_data ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_result ) ).
    cl_abap_unit_assert=>assert_equals( exp = `NAME` act = lt_result[ 1 ]-n ).
    cl_abap_unit_assert=>assert_equals( exp = `hello` act = lt_result[ 1 ]-v ).
    cl_abap_unit_assert=>assert_equals( exp = `VALUE` act = lt_result[ 2 ]-n ).
    cl_abap_unit_assert=>assert_equals( exp = `world` act = lt_result[ 2 ]-v ).
  ENDMETHOD.

  METHOD csv_roundtrip.
    TYPES: BEGIN OF ty, col1 TYPE string, col2 TYPE string, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( col1 = `A` col2 = `B` ) ( col1 = `C` col2 = `D` ) ).

    DATA(lv_csv) = zabaputil_cl_util_util_context=>itab_get_csv_by_itab( lt_tab ).
    cl_abap_unit_assert=>assert_not_initial( lv_csv ).

    " CSV should contain header and data
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_contains( val = lv_csv sub = `COL1` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_contains( val = lv_csv sub = `A` ) ).
  ENDMETHOD.

  METHOD csv_deep_column.
    " a table inside a row has no text - its cell stays empty instead of
    " ending the call
    TYPES: BEGIN OF ty, col1 TYPE string, sub TYPE string_table, col2 TYPE string, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( col1 = `A` sub = VALUE #( ( `x` ) ) col2 = `B` ) ).

    DATA(lv_csv) = zabaputil_cl_util_util_context=>itab_get_csv_by_itab( lt_tab ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_contains( val = lv_csv sub = `A;;B` ) ).
  ENDMETHOD.

  METHOD csv_include_columns.
    " an include is one nameless component of get_components( ) - the header
    " lost its fields while the rows wrote them, so every column behind it
    " shifted, also on the way back in
    TYPES: BEGIN OF ty_inc, b TYPE string, c TYPE string, END OF ty_inc.
    TYPES BEGIN OF ty.
    TYPES a TYPE string.
    INCLUDE TYPE ty_inc.
    TYPES d TYPE string.
    TYPES END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    FIELD-SYMBOLS <back> TYPE STANDARD TABLE.
    lt_tab = VALUE #( ( a = `1` b = `2` c = `3` d = `4` ) ).

    DATA(lv_csv) = zabaputil_cl_util_util_context=>itab_get_csv_by_itab( lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = |A;B;C;D\r\n1;2;3;4|
                                        act = lv_csv ).

    DATA(lr_back) = zabaputil_cl_util_util_context=>itab_get_itab_by_csv( lv_csv ).
    ASSIGN lr_back->* TO <back>.
    ASSIGN <back>[ 1 ] TO FIELD-SYMBOL(<row>).
    ASSIGN COMPONENT `C` OF STRUCTURE <row> TO FIELD-SYMBOL(<c>).
    cl_abap_unit_assert=>assert_equals( exp = `3`
                                        act = <c> ).
    ASSIGN COMPONENT `D` OF STRUCTURE <row> TO FIELD-SYMBOL(<d>).
    cl_abap_unit_assert=>assert_equals( exp = `4`
                                        act = <d> ).
  ENDMETHOD.

  METHOD json_roundtrip.
    TYPES: BEGIN OF ty, name TYPE string, value TYPE i, END OF ty.
    DATA ls_data TYPE ty.
    ls_data = VALUE #( name = `test` value = 42 ).

    DATA(lv_json) = zabaputil_cl_util_util_context=>json_stringify( ls_data ).
    cl_abap_unit_assert=>assert_not_initial( lv_json ).

    DATA ls_back TYPE ty.
    zabaputil_cl_util_util_context=>json_parse( EXPORTING val = lv_json CHANGING data = ls_back ).
    cl_abap_unit_assert=>assert_equals( exp = `test` act = ls_back-name ).
    cl_abap_unit_assert=>assert_equals( exp = 42 act = ls_back-value ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! RTTI / TYPE CHECKING
"! ================================================================
CLASS ltcl_rtti_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS check_table_true               FOR TESTING.
    METHODS check_table_false              FOR TESTING.
    METHODS check_structure_true           FOR TESTING.
    METHODS check_structure_false          FOR TESTING.
    METHODS check_numeric_int              FOR TESTING.
    METHODS check_numeric_string           FOR TESTING.
    METHODS check_clike_string             FOR TESTING.
    METHODS check_clike_int                FOR TESTING.
    METHODS check_ref_data_true            FOR TESTING.
    METHODS check_ref_data_false           FOR TESTING.
    METHODS check_ref_data_oref            FOR TESTING.
    METHODS check_ref_data_iref            FOR TESTING.
    METHODS check_ref_data_bound           FOR TESTING.
    METHODS copy_ref_data_over_oref        FOR TESTING.
    METHODS get_classname                  FOR TESTING.
    METHODS get_type_name                  FOR TESTING.
    METHODS check_class_exists_true        FOR TESTING.
    METHODS check_class_exists_false       FOR TESTING.
    METHODS check_class_exists_cached      FOR TESTING.
    METHODS check_class_exists_case        FOR TESTING.
    METHODS check_class_exists_no_class    FOR TESTING.
    METHODS attri_by_any_struct            FOR TESTING.
    METHODS attri_by_any_table             FOR TESTING.
    METHODS msg_get_empty_no_dump          FOR TESTING.

ENDCLASS.

CLASS ltcl_rtti_ops IMPLEMENTATION.

  METHOD attri_by_any_struct.
    TYPES: BEGIN OF ty, alpha TYPE string, beta TYPE i, END OF ty.
    DATA ls_struc TYPE ty.
    DATA(lt_attri) = zabaputil_cl_util_util_context=>rtti_get_t_attri_by_any( ls_struc ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_attri ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ALPHA` act = lt_attri[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `BETA`  act = lt_attri[ 2 ]-name ).
  ENDMETHOD.

  METHOD attri_by_any_table.
    " for a table the components of the line type are returned
    TYPES: BEGIN OF ty, alpha TYPE string, beta TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    DATA(lt_attri) = zabaputil_cl_util_util_context=>rtti_get_t_attri_by_any( lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_attri ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ALPHA` act = lt_attri[ 1 ]-name ).
  ENDMETHOD.

  METHOD msg_get_empty_no_dump.
    " input without any message must return an initial structure instead of
    " raising CX_SY_ITAB_LINE_NOT_FOUND on lt_msg[ 1 ]
    DATA(ls_msg) = zabaputil_cl_util_util_context=>msg_get( 42 ).
    cl_abap_unit_assert=>assert_initial( ls_msg-text ).
  ENDMETHOD.

  METHOD check_table_true.
    DATA lt_tab TYPE string_table.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_table( lt_tab ) ).
  ENDMETHOD.

  METHOD check_table_false.
    DATA lv_str TYPE string.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_table( lv_str ) ).
  ENDMETHOD.

  METHOD check_structure_true.
    TYPES: BEGIN OF ty, a TYPE string, END OF ty.
    DATA ls_struc TYPE ty.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_structure( ls_struc ) ).
  ENDMETHOD.

  METHOD check_structure_false.
    DATA lv_str TYPE string.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_structure( lv_str ) ).
  ENDMETHOD.

  METHOD check_numeric_int.
    DATA lv_int TYPE i VALUE 5.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_numeric( lv_int ) ).
  ENDMETHOD.

  METHOD check_numeric_string.
    DATA lv_str TYPE string VALUE `123`.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_numeric( lv_str ) ).
  ENDMETHOD.

  METHOD check_clike_string.
    DATA lv_str TYPE string VALUE `hello`.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_clike( lv_str ) ).
  ENDMETHOD.

  METHOD check_clike_int.
    DATA lv_int TYPE i VALUE 5.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_clike( lv_int ) ).
  ENDMETHOD.

  METHOD check_ref_data_true.
    DATA lr_ref TYPE REF TO data.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_ref_data( lr_ref ) ).
  ENDMETHOD.

  METHOD check_ref_data_false.
    DATA lv_str TYPE string.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_ref_data( lv_str ) ).
  ENDMETHOD.

  METHOD check_ref_data_oref.
    " an OBJECT reference is a reference, but not a reference to DATA -
    " the caller that dereferences on a true answer cannot do `->*` on it
    DATA lo_obj TYPE REF TO ltcl_test_app.
    lo_obj = NEW #( ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_ref_data( lo_obj ) ).
  ENDMETHOD.

  METHOD check_ref_data_iref.
    DATA li_ref TYPE REF TO if_serializable_object.
    li_ref = NEW ltcl_test_app( ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_ref_data( li_ref ) ).
  ENDMETHOD.

  METHOD check_ref_data_bound.
    " the answer is about the TYPE, not about whether the reference points
    " anywhere - a bound data reference stays true
    DATA lr_ref TYPE REF TO data.
    DATA lv_str TYPE string VALUE `x`.
    lr_ref = REF #( lv_str ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_ref_data( lr_ref ) ).
  ENDMETHOD.

  METHOD copy_ref_data_over_oref.
    " the damage the wrong answer did: conv_copy_ref_data took the `from->*`
    " branch for an object reference and copied nothing. It must copy the
    " reference itself instead
    DATA lo_obj  TYPE REF TO ltcl_test_app.
    DATA lo_back TYPE REF TO ltcl_test_app.
    FIELD-SYMBOLS <copy> TYPE any.

    lo_obj = NEW #( ).
    lo_obj->mv_val = `payload`.

    DATA(lr_copy) = zabaputil_cl_util_util_context=>conv_copy_ref_data( lo_obj ).
    cl_abap_unit_assert=>assert_bound( lr_copy ).

    ASSIGN lr_copy->* TO <copy>.
    cl_abap_unit_assert=>assert_subrc( ).

    lo_back ?= <copy>.
    cl_abap_unit_assert=>assert_equals( act = lo_back->mv_val
                                        exp = `payload` ).
  ENDMETHOD.

  METHOD get_classname.
    DATA(lo_obj) = NEW ltcl_test_app( ).
    DATA(lv_name) = zabaputil_cl_util_util_context=>rtti_get_classname_by_ref( lo_obj ).
    cl_abap_unit_assert=>assert_equals( exp = `LTCL_TEST_APP` act = lv_name ).
  ENDMETHOD.

  METHOD get_type_name.
    DATA lv_bool TYPE abap_bool.
    cl_abap_unit_assert=>assert_equals( exp = `ABAP_BOOL`
                                        act = zabaputil_cl_util_util_context=>rtti_get_type_name( lv_bool ) ).
  ENDMETHOD.

  METHOD check_class_exists_true.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_class_exists( `CL_ABAP_TYPEDESCR` ) ).
  ENDMETHOD.

  METHOD check_class_exists_false.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_class_exists( `ZCL_DOES_NOT_EXIST_99` ) ).
  ENDMETHOD.

  METHOD check_class_exists_cached.
    " the second answer comes from the cache and has to be the same one -
    " a negative answer is memoised too, so it must not flip to true
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_class_exists( `CL_ABAP_TYPEDESCR` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_class_exists( `CL_ABAP_TYPEDESCR` ) ).

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_class_exists( `ZCL_DOES_NOT_EXIST_98` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_class_exists( `ZCL_DOES_NOT_EXIST_98` ) ).
  ENDMETHOD.

  METHOD check_class_exists_case.
    " the cache key is upper case, so the two spellings of one name share
    " an entry instead of answering differently
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>rtti_check_class_exists( `cl_abap_typedescr` )
        exp = zabaputil_cl_util_util_context=>rtti_check_class_exists( `CL_ABAP_TYPEDESCR` ) ).
  ENDMETHOD.

  METHOD check_class_exists_no_class.
    " a table, a built-in type, an interface: types, but no class
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_class_exists( `T100` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_class_exists( `STRING` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_class_exists( `IF_MESSAGE` ) ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! EXCEPTION HANDLING
"! ================================================================
CLASS ltcl_exception_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS x_raise_basic                  FOR TESTING.
    METHODS x_raise_custom_msg             FOR TESTING.
    METHODS x_check_raise_true             FOR TESTING.
    METHODS x_check_raise_false            FOR TESTING.
    METHODS x_get_last_t100_basic          FOR TESTING.

ENDCLASS.

CLASS ltcl_exception_ops IMPLEMENTATION.

  METHOD x_raise_basic.
    TRY.
        zabaputil_cl_util_util_context=>x_raise( ).
        cl_abap_unit_assert=>fail( `Exception expected` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_not_initial( lx ).
    ENDTRY.
  ENDMETHOD.

  METHOD x_raise_custom_msg.
    TRY.
        zabaputil_cl_util_util_context=>x_raise( `MY_ERROR` ).
        cl_abap_unit_assert=>fail( `Exception expected` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>c_contains( val = lx->get_text( ) sub = `MY_ERROR` ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD x_check_raise_true.
    TRY.
        zabaputil_cl_util_util_context=>x_check_raise( v = `OOPS` when = abap_true ).
        cl_abap_unit_assert=>fail( `Exception expected` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_not_initial( lx ).
    ENDTRY.
  ENDMETHOD.

  METHOD x_check_raise_false.
    TRY.
        zabaputil_cl_util_util_context=>x_check_raise( v = `OOPS` when = abap_false ).
        " No exception — test passes
      CATCH zabaputil_cx_util_util_error.
        cl_abap_unit_assert=>fail( `No exception expected` ).
    ENDTRY.
  ENDMETHOD.

  METHOD x_get_last_t100_basic.
    TRY.
        RAISE EXCEPTION TYPE zabaputil_cx_util_util_error EXPORTING val = `INNER_ERROR`.
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        DATA(lv_result) = zabaputil_cl_util_util_context=>x_get_last_t100( lx ).
        cl_abap_unit_assert=>assert_not_initial( lv_result ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! REFERENCE / BOUND / INITIAL CHECKS
"! ================================================================
CLASS ltcl_ref_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS bound_not_initial_true         FOR TESTING.
    METHODS bound_not_initial_unbound      FOR TESTING.
    METHODS bound_not_initial_initial      FOR TESTING.
    METHODS unassign_initial_null          FOR TESTING.
    METHODS unassign_initial_empty         FOR TESTING.
    METHODS unassign_initial_filled        FOR TESTING.
    METHODS conv_get_as_data_ref           FOR TESTING.
    METHODS copy_ref_data_unbound          FOR TESTING.
    METHODS copy_ref_data_bound            FOR TESTING.
    METHODS copy_ref_data_plain_value      FOR TESTING.

ENDCLASS.

CLASS ltcl_ref_ops IMPLEMENTATION.

  METHOD bound_not_initial_true.
    DATA lv_val TYPE string VALUE `hello`.
    DATA lr_ref TYPE REF TO data.
    lr_ref = REF #( lv_val ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_bound_a_not_initial( lr_ref ) ).
  ENDMETHOD.

  METHOD bound_not_initial_unbound.
    DATA lr_ref TYPE REF TO data.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_bound_a_not_initial( lr_ref ) ).
  ENDMETHOD.

  METHOD bound_not_initial_initial.
    DATA lv_val TYPE string.
    DATA lr_ref TYPE REF TO data.
    lr_ref = REF #( lv_val ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_bound_a_not_initial( lr_ref ) ).
  ENDMETHOD.

  METHOD unassign_initial_null.
    DATA lr_ref TYPE REF TO data.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_unassign_initial( lr_ref ) ).
  ENDMETHOD.

  METHOD unassign_initial_empty.
    DATA lv_val TYPE string.
    DATA lr_ref TYPE REF TO data.
    lr_ref = REF #( lv_val ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_unassign_initial( lr_ref ) ).
  ENDMETHOD.

  METHOD unassign_initial_filled.
    DATA lv_val TYPE string VALUE `x`.
    DATA lr_ref TYPE REF TO data.
    lr_ref = REF #( lv_val ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_unassign_initial( lr_ref ) ).
  ENDMETHOD.

  METHOD conv_get_as_data_ref.
    DATA lv_val TYPE string VALUE `test`.
    DATA(lr_ref) = zabaputil_cl_util_util_context=>conv_get_as_data_ref( lv_val ).
    cl_abap_unit_assert=>assert_bound( lr_ref ).
    FIELD-SYMBOLS <val> TYPE string.
    ASSIGN lr_ref->* TO <val>.
    cl_abap_unit_assert=>assert_equals( exp = `test` act = <val> ).
  ENDMETHOD.

  METHOD copy_ref_data_unbound.
    " an unbound reference must return an initial result instead of dumping in
    " CREATE DATA ... LIKE <from> with an unassigned field symbol
    DATA lr_ref TYPE REF TO data.
    DATA(lr_copy) = zabaputil_cl_util_util_context=>conv_copy_ref_data( lr_ref ).
    cl_abap_unit_assert=>assert_initial( lr_copy ).
  ENDMETHOD.

  METHOD copy_ref_data_bound.
    DATA lv_val TYPE string VALUE `hello`.
    DATA lr_ref TYPE REF TO data.
    lr_ref = REF #( lv_val ).
    DATA(lr_copy) = zabaputil_cl_util_util_context=>conv_copy_ref_data( lr_ref ).
    cl_abap_unit_assert=>assert_bound( lr_copy ).
    FIELD-SYMBOLS <copy> TYPE string.
    ASSIGN lr_copy->* TO <copy>.
    cl_abap_unit_assert=>assert_equals( exp = `hello` act = <copy> ).
    " a copy, not an alias
    lv_val = `changed`.
    cl_abap_unit_assert=>assert_equals( exp = `hello` act = <copy> ).
  ENDMETHOD.

  METHOD copy_ref_data_plain_value.
    DATA(lr_copy) = zabaputil_cl_util_util_context=>conv_copy_ref_data( `plain` ).
    cl_abap_unit_assert=>assert_bound( lr_copy ).
    FIELD-SYMBOLS <copy> TYPE data.
    ASSIGN lr_copy->* TO <copy>.
    cl_abap_unit_assert=>assert_equals( exp = `plain` act = <copy> ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! TIME OPERATIONS
"! ================================================================
CLASS ltcl_time_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS get_timestampl                 FOR TESTING.
    METHODS add_seconds                    FOR TESTING.
    METHODS subtract_seconds               FOR TESTING.
    METHODS diff_seconds                   FOR TESTING.
    METHODS measure_start_stop             FOR TESTING.
    METHODS stampl_by_date_time            FOR TESTING.
    METHODS text_by_stampl                 FOR TESTING.
    METHODS get_timestamp_short            FOR TESTING.
    METHODS text_by_stampl_fraction        FOR TESTING.
    METHODS text_by_stampl_utc_zone        FOR TESTING.
    METHODS stampl_tz_roundtrip            FOR TESTING.
    METHODS stampl_tz_no_sap_key           FOR TESTING.

ENDCLASS.

CLASS ltcl_time_ops IMPLEMENTATION.

  METHOD get_timestamp_short.
    " whole seconds, never ahead of the precise stamp taken right after
    DATA(lv_short) = zabaputil_cl_util_util_context=>time_get_timestamp( ).
    DATA(lv_long) = zabaputil_cl_util_util_context=>time_get_timestampl( ).
    cl_abap_unit_assert=>assert_not_initial( lv_short ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_short <= lv_long ) ).
  ENDMETHOD.

  METHOD text_by_stampl.
    " a fraction of zero is left out - the shape a short TIMESTAMP gives
    cl_abap_unit_assert=>assert_equals(
        exp = `2026-11-23 14:05:09`
        act = zabaputil_cl_util_util_context=>time_get_text_by_stampl( CONV timestampl( `20261123140509` ) ) ).
  ENDMETHOD.

  METHOD text_by_stampl_fraction.
    cl_abap_unit_assert=>assert_equals(
        exp = `2026-11-23 14:05:09,1234567`
        act = zabaputil_cl_util_util_context=>time_get_text_by_stampl( CONV timestampl( `20261123140509.1234567` ) ) ).
  ENDMETHOD.

  METHOD text_by_stampl_utc_zone.
    " an explicit UTC changes nothing - the stamp is stored in UTC
    cl_abap_unit_assert=>assert_equals(
        exp = zabaputil_cl_util_util_context=>time_get_text_by_stampl( CONV timestampl( `20261123140509` ) )
        act = zabaputil_cl_util_util_context=>time_get_text_by_stampl( val       = CONV timestampl( `20261123140509` )
                                                                  time_zone = `UTC` ) ).
  ENDMETHOD.

  METHOD stampl_tz_roundtrip.
    zabaputil_cl_util_util_context=>time_stampl_to_tz( EXPORTING val  = CONV timestampl( `20261123140509` )
                                                  IMPORTING date = DATA(lv_date)
                                                            time = DATA(lv_time) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20261123` ) act = lv_date ).
    cl_abap_unit_assert=>assert_equals( exp = CONV t( `140509` ) act = lv_time ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV timestampl( `20261123140509` )
        act = zabaputil_cl_util_util_context=>time_stampl_from_tz( date = lv_date
                                                              time = lv_time ) ).
  ENDMETHOD.

  METHOD stampl_tz_no_sap_key.
    " an IANA name was cut to `Europe` and gave an empty date and time
    TRY.
        zabaputil_cl_util_util_context=>time_stampl_to_tz( EXPORTING val  = CONV timestampl( `20261123140509` )
                                                                tz   = `Europe/Berlin`
                                                      IMPORTING date = DATA(lv_date) ).
        cl_abap_unit_assert=>fail( |no exception, date { lv_date }| ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD get_timestampl.
    DATA(lv_ts) = zabaputil_cl_util_util_context=>time_get_timestampl( ).
    cl_abap_unit_assert=>assert_not_initial( lv_ts ).
  ENDMETHOD.

  METHOD add_seconds.
    DATA(lv_ts) = zabaputil_cl_util_util_context=>time_get_timestampl( ).
    DATA(lv_result) = zabaputil_cl_util_util_context=>time_add_seconds( time = lv_ts seconds = 60 ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_result > lv_ts ) ).
    " Difference should be ~60 seconds
    DATA(lv_diff) = zabaputil_cl_util_util_context=>time_diff_seconds( time_from = lv_ts time_to = lv_result ).
    cl_abap_unit_assert=>assert_equals( exp = 60 act = lv_diff ).
  ENDMETHOD.

  METHOD subtract_seconds.
    DATA(lv_ts) = zabaputil_cl_util_util_context=>time_get_timestampl( ).
    DATA(lv_result) = zabaputil_cl_util_util_context=>time_subtract_seconds( time = lv_ts seconds = 30 ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_result < lv_ts ) ).
  ENDMETHOD.

  METHOD diff_seconds.
    DATA(lv_from) = zabaputil_cl_util_util_context=>time_get_timestampl( ).
    DATA(lv_to) = zabaputil_cl_util_util_context=>time_add_seconds( time = lv_from seconds = 120 ).
    DATA(lv_diff) = zabaputil_cl_util_util_context=>time_diff_seconds( time_from = lv_from time_to = lv_to ).
    cl_abap_unit_assert=>assert_equals( exp = 120 act = lv_diff ).
  ENDMETHOD.

  METHOD measure_start_stop.
    DATA(lv_start) = zabaputil_cl_util_util_context=>time_measure_start( ).
    cl_abap_unit_assert=>assert_not_initial( lv_start ).
    " Result is milliseconds, should be >= 0
    DATA(lv_ms) = zabaputil_cl_util_util_context=>time_measure_stop( lv_start ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_ms >= 0 ) ).
  ENDMETHOD.

  METHOD stampl_by_date_time.
    DATA(lv_ts) = zabaputil_cl_util_util_context=>time_get_stampl_by_date_time( date = CONV d( `20240101` )
                                                                time = CONV t( `120000` ) ).
    cl_abap_unit_assert=>assert_not_initial( lv_ts ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! EDGE CASES - Bugs & ABAP-isms critical for JS transpilation
"! ================================================================
CLASS ltcl_edge_cases DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " filter_get_range_by_token edge cases
    METHODS token_empty_input              FOR TESTING.
    METHODS token_single_star              FOR TESTING.
    METHODS token_single_equals            FOR TESTING.
    METHODS token_just_number              FOR TESTING.
    METHODS token_with_spaces              FOR TESTING.

    " c_pad_left with space (same bug pattern as c_pad_right)
    METHODS pad_left_with_space            FOR TESTING.
    METHODS pad_left_default               FOR TESTING.

    " CS operator is always case-insensitive (critical for transpiler)
    METHODS filter_by_val_cs_insensitive   FOR TESTING.

    " c_trim edge cases
    METHODS trim_only_newlines             FOR TESTING.
    METHODS trim_mixed_whitespace          FOR TESTING.
    METHODS trim_unicode                   FOR TESTING.

    " c_split edge cases
    METHODS split_empty_input              FOR TESTING.
    METHODS split_only_separator           FOR TESTING.

    " conv_string_to_number edge cases
    METHODS num_one_thousand_no_dot        FOR TESTING.
    METHODS num_european_format            FOR TESTING.
    METHODS num_thousands_only             FOR TESTING.
    METHODS num_only_minus                 FOR TESTING.
    METHODS num_leading_zeros              FOR TESTING.

    " conv_string_to_date edge cases
    METHODS date_short_input               FOR TESTING.
    METHODS date_single_digit_parts        FOR TESTING.

    " check_is_email edge cases
    METHODS email_with_plus                FOR TESTING.
    METHODS email_with_dots                FOR TESTING.
    METHODS email_only_spaces              FOR TESTING.

    " itab_slice edge cases
    METHODS slice_from_exceeds_lines       FOR TESTING.
    METHODS slice_empty_table              FOR TESTING.

    " c_truncate edge cases
    METHODS truncate_max_zero              FOR TESTING.
    METHODS truncate_empty_string          FOR TESTING.

    " data_get_by_path / data_set_by_path edge cases
    METHODS path_with_leading_dash         FOR TESTING.
    METHODS path_set_nested                FOR TESTING.

    " check_is_guid edge cases
    METHODS guid_empty                     FOR TESTING.
    METHODS guid_mixed_case_dashes         FOR TESTING.

    " url_param_set preserves case (after fix)
    METHODS url_set_preserves_value_case   FOR TESTING.

    " boolean_abap_2_json with different boolean types
    METHODS bool_xfeld_true                FOR TESTING.
    METHODS bool_xfeld_false               FOR TESTING.

    " json roundtrip with special characters
    METHODS json_special_chars             FOR TESTING.

    " c_contains case behavior (TRANSPILER CRITICAL)
    METHODS contains_is_always_ci          FOR TESTING.

ENDCLASS.

CLASS ltcl_edge_cases IMPLEMENTATION.

  METHOD token_empty_input.
    " Empty input should not crash - returns empty/initial range
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `` ).
    cl_abap_unit_assert=>assert_initial( ls_range-option ).
  ENDMETHOD.

  METHOD token_single_star.
    " Single '*' - the match-all pattern, kept as it was typed
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `*` ).
    cl_abap_unit_assert=>assert_equals( exp = `I` act = ls_range-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `CP` act = ls_range-option ).
    cl_abap_unit_assert=>assert_equals( exp = `*` act = ls_range-low ).
  ENDMETHOD.

  METHOD token_single_equals.
    " Just "=" with nothing after → EQ with empty low
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `=` ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ` act = ls_range-option ).
    cl_abap_unit_assert=>assert_initial( ls_range-low ).
  ENDMETHOD.

  METHOD token_just_number.
    " Plain number without operator → EQ
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `42` ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ` act = ls_range-option ).
    cl_abap_unit_assert=>assert_equals( exp = `42` act = ls_range-low ).
  ENDMETHOD.

  METHOD token_with_spaces.
    " Token with spaces in value
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `=hello world` ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ` act = ls_range-option ).
    cl_abap_unit_assert=>assert_equals( exp = `hello world` act = ls_range-low ).
  ENDMETHOD.

  METHOD pad_left_with_space.
    " After fix: space padding should work on c_pad_left too
    cl_abap_unit_assert=>assert_equals( exp = `   hi`
        act = zabaputil_cl_util_util_context=>c_pad_left( val = `hi` len = 5 pad = ' ' ) ).
  ENDMETHOD.

  METHOD pad_left_default.
    " Default '0' should still work
    cl_abap_unit_assert=>assert_equals( exp = `007`
        act = zabaputil_cl_util_util_context=>c_pad_left( val = `7` len = 3 ) ).
  ENDMETHOD.

  METHOD filter_by_val_cs_insensitive.
    " After fix: ignore_case=false now uses find() for true case-sensitivity
    TYPES: BEGIN OF ty, name TYPE string, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( name = `Hello` ) ( name = `WORLD` ) ( name = `test` ) ).

    " Search for 'hello' with ignore_case = FALSE (case-sensitive)
    " After fix: should NOT match 'Hello' (capital H)
    zabaputil_cl_util_util_context=>itab_filter_by_val( EXPORTING val = `hello` ignore_case = abap_false
                                        CHANGING tab = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lines( lt_tab ) ).
  ENDMETHOD.

  METHOD trim_only_newlines.
    " TRANSPILER NOTE: c_trim only removes spaces and horizontal tabs.
    " Newlines are NOT removed by c_trim! (shift_left/right only trim spaces)
    DATA(lv_nl) = zabaputil_cl_util_util_context=>cv_char_util_newline.
    DATA(lv_result) = zabaputil_cl_util_util_context=>c_trim( lv_nl && lv_nl ).
    " Newlines survive trimming
    cl_abap_unit_assert=>assert_not_initial( lv_result ).
  ENDMETHOD.

  METHOD trim_mixed_whitespace.
    DATA(lv_tab) = zabaputil_cl_util_util_context=>cv_char_util_horizontal_tab.
    cl_abap_unit_assert=>assert_equals( exp = `hello`
        act = zabaputil_cl_util_util_context=>c_trim( ` ` && lv_tab && `hello` && lv_tab && ` ` ) ).
  ENDMETHOD.

  METHOD trim_unicode.
    " Regular non-ASCII should not be trimmed
    cl_abap_unit_assert=>assert_equals( exp = `über`
        act = zabaputil_cl_util_util_context=>c_trim( `  über  ` ) ).
  ENDMETHOD.

  METHOD split_empty_input.
    " TRANSPILER NOTE: ABAP SPLIT of empty string gives table with 0 entries!
    " This differs from JS ''.split(',') which gives [''].
    DATA(lt_result) = zabaputil_cl_util_util_context=>c_split( val = `` sep = `,` ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lines( lt_result ) ).
  ENDMETHOD.

  METHOD split_only_separator.
    " TRANSPILER NOTE: ABAP SPLIT ',' AT ',' gives 1 entry (empty string),
    " while JS ','.split(',') gives ['', '']. Different behavior!
    DATA(lt_result) = zabaputil_cl_util_util_context=>c_split( val = `,` sep = `,` ).
    " Document actual ABAP behavior:
    cl_abap_unit_assert=>assert_true( xsdbool( lines( lt_result ) >= 1 ) ).
  ENDMETHOD.

  METHOD num_one_thousand_no_dot.
    " a single separator is the decimal one: '1,000' is 1 (European
    " convention) - see conv_string_to_number
    DATA(lv_result) = zabaputil_cl_util_util_context=>conv_string_to_number( `1,000` ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '1.000' ) act = lv_result ).
  ENDMETHOD.

  METHOD num_european_format.
    " both separators: the last one is the decimal separator
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '1234.56' )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `1.234,56` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '1234567.89' )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `1.234.567,89` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '1234567.89' )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `1,234,567.89` ) ).
  ENDMETHOD.

  METHOD num_thousands_only.
    " one kind of separator, several times: thousands separators
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 1234567 )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `1.234.567` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 1000000 )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `1,000,000` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( -1000000 )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `-1,000,000` ) ).
  ENDMETHOD.

  METHOD num_only_minus.
    " Just a minus sign
    DATA(lv_result) = zabaputil_cl_util_util_context=>conv_string_to_number( `-` ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 0 ) act = lv_result ).
  ENDMETHOD.

  METHOD num_leading_zeros.
    DATA(lv_result) = zabaputil_cl_util_util_context=>conv_string_to_number( `007` ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 7 ) act = lv_result ).
  ENDMETHOD.

  METHOD date_short_input.
    " fewer digits than the format asks for: no date, and no exception
    DATA(lv_result) = zabaputil_cl_util_util_context=>conv_string_to_date( val    = `24`
                                                                      format = `YYYY-MM-DD` ).
    cl_abap_unit_assert=>assert_initial( lv_result ).
  ENDMETHOD.

  METHOD date_single_digit_parts.
    " a day or a month written with one digit is read by its part, not
    " digit by digit - `5.3.2024` was an initial date, with a time behind
    " it the year 2410
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20240305` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val    = `5.3.2024`
                                                                                              format = `DD.MM.YYYY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20240305` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val    = `5.3.2024 10:30`
                                                                                              format = `DD.MM.YYYY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20240105` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( `2024-1-5` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_date_valid( `2024-1-5` ) ).
    " a part longer than the format allows, or a year that is too short
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_string_to_date( val    = `15.003.2024`
                                                                                         format = `DD.MM.YYYY` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_string_to_date( val    = `5.3.24`
                                                                                         format = `DD.MM.YYYY` ) ).
  ENDMETHOD.

  METHOD email_with_plus.
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>check_is_email( `user+tag@example.com` ) ).
  ENDMETHOD.

  METHOD email_with_dots.
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>check_is_email( `first.last@sub.domain.com` ) ).
  ENDMETHOD.

  METHOD email_only_spaces.
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>check_is_email( `   ` ) ).
  ENDMETHOD.

  METHOD slice_from_exceeds_lines.
    TYPES: BEGIN OF ty, id TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( id = 1 ) ( id = 2 ) ).
    DATA(lr_result) = zabaputil_cl_util_util_context=>itab_slice( tab = lt_tab from = 99 ).
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    ASSIGN lr_result->* TO <tab>.
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lines( <tab> ) ).
  ENDMETHOD.

  METHOD slice_empty_table.
    TYPES: BEGIN OF ty, id TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    DATA(lr_result) = zabaputil_cl_util_util_context=>itab_slice( tab = lt_tab from = 1 to = 5 ).
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    ASSIGN lr_result->* TO <tab>.
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lines( <tab> ) ).
  ENDMETHOD.

  METHOD truncate_max_zero.
    " max=0 should return empty
    cl_abap_unit_assert=>assert_equals( exp = ``
        act = zabaputil_cl_util_util_context=>c_truncate( val = `hello` max = 0 ) ).
  ENDMETHOD.

  METHOD truncate_empty_string.
    cl_abap_unit_assert=>assert_equals( exp = ``
        act = zabaputil_cl_util_util_context=>c_truncate( val = `` max = 10 ) ).
  ENDMETHOD.

  METHOD path_with_leading_dash.
    " Leading dash creates an empty first segment - should be skipped
    TYPES: BEGIN OF ty, name TYPE string, END OF ty.
    DATA(ls_data) = VALUE ty( name = `hello` ).
    cl_abap_unit_assert=>assert_equals( exp = `hello`
        act = zabaputil_cl_util_util_context=>data_get_by_path( data = ls_data path = `-name` ) ).
  ENDMETHOD.

  METHOD path_set_nested.
    TYPES: BEGIN OF ty_inner, city TYPE string, END OF ty_inner.
    TYPES: BEGIN OF ty, address TYPE ty_inner, END OF ty.
    DATA ls_data TYPE ty.
    zabaputil_cl_util_util_context=>data_set_by_path( EXPORTING path = `address-city` value = `Munich`
                                     CHANGING data = ls_data ).
    cl_abap_unit_assert=>assert_equals( exp = `Munich` act = ls_data-address-city ).
  ENDMETHOD.

  METHOD guid_empty.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_guid( `` ) ).
  ENDMETHOD.

  METHOD guid_mixed_case_dashes.
    " Mixed case with dashes (standard GUID format)
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>check_is_guid( `550e8400-e29b-41d4-a716-446655440000` ) ).
  ENDMETHOD.

  METHOD url_set_preserves_value_case.
    " After fix: value case should be preserved
    DATA(lv_result) = zabaputil_cl_util_util_context=>url_param_set(
        url = `a=1` name = `class` value = `ZCL_MY_CLASS` ).
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>c_contains( val = lv_result sub = `ZCL_MY_CLASS` ) ).
  ENDMETHOD.

  METHOD bool_xfeld_true.
    DATA lv_xfeld TYPE xfeld VALUE 'X'.
    cl_abap_unit_assert=>assert_equals( exp = `true`
        act = zabaputil_cl_util_util_context=>boolean_abap_2_json( lv_xfeld ) ).
  ENDMETHOD.

  METHOD bool_xfeld_false.
    DATA lv_xfeld TYPE xfeld.
    cl_abap_unit_assert=>assert_equals( exp = `false`
        act = zabaputil_cl_util_util_context=>boolean_abap_2_json( lv_xfeld ) ).
  ENDMETHOD.

  METHOD json_special_chars.
    " JSON with quotes, backslashes, newlines
    TYPES: BEGIN OF ty, text TYPE string, END OF ty.
    DATA(ls_data) = VALUE ty( text = `He said "hello" \\ yes` ).
    DATA(lv_json) = zabaputil_cl_util_util_context=>json_stringify( ls_data ).
    DATA ls_back TYPE ty.
    zabaputil_cl_util_util_context=>json_parse( EXPORTING val = lv_json CHANGING data = ls_back ).
    cl_abap_unit_assert=>assert_equals( exp = ls_data-text act = ls_back-text ).
  ENDMETHOD.

  METHOD contains_is_always_ci.
    " TRANSPILER CRITICAL: Proves that c_contains is case-insensitive
    " JS must implement: val.toLowerCase().includes(sub.toLowerCase())
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>c_contains( val = `Hello World` sub = `HELLO` ) ).
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>c_contains( val = `HELLO WORLD` sub = `hello` ) ).
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>c_contains( val = `HeLLo` sub = `hello` ) ).
  ENDMETHOD.

ENDCLASS.

"! ================================================================
"! Z2UI5_CL_UTIL_EXT - Comprehensive Unit Tests for JS Transpilation
"! ================================================================
"! Few BAL tests: the BAL function modules and CL_BALI_* do not exist in
"! the transpiled runtime, and every bal_* method raises when they fail.
"! (The ASSIGN_TYPE_CONFLICT of bal_search is fixed - the BAL tables are
"! typed generically.) What runs here is what happens before any of them
"! is called.
"! ================================================================
CLASS ltcl_bal_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS delete_without_keys FOR TESTING.
    METHODS read_without_handle FOR TESTING.
    METHODS read_unknown_handle FOR TESTING.

ENDCLASS.

CLASS ltcl_bal_ops IMPLEMENTATION.

  METHOD read_without_handle.
    " no handle is no log: a text that says so, before any BAL call
    TRY.
        zabaputil_cl_util_util_context=>bal_read_by_handle( `` ).
        cl_abap_unit_assert=>fail( `no handle must raise` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `*no log handle*` ).
    ENDTRY.
  ENDMETHOD.

  METHOD read_unknown_handle.
    " a handle no log has raises - it is never an empty log
    TRY.
        zabaputil_cl_util_util_context=>bal_read_by_handle( `ZABAPUTIL_NO_LOG_HANDLE_00000000` ).
        cl_abap_unit_assert=>fail( `an unknown handle must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD delete_without_keys.
    " no keys are no filter - they would delete every log of the client
    " (or of every object), so nothing is searched and nothing deleted:
    " no call that could fail is made
    TRY.
        zabaputil_cl_util_util_context=>bal_delete( object    = ``
                                               subobject = ``
                                               id        = `` ).
        zabaputil_cl_util_util_context=>bal_delete_before( `` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>fail( lx->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.


CLASS ltcl_dyn_call DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS interface_method FOR TESTING RAISING cx_static_check.
    METHODS missing_member   FOR TESTING.
    METHODS typed_values     FOR TESTING.

ENDCLASS.

CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_dyn_call.

CLASS ltcl_dyn_call IMPLEMENTATION.

  METHOD interface_method.
    " the cloud branches of tr_* reach XCO this way: GET_NODE_TYPE is a
    " method of the interface only (no alias in the class), so it is
    " called as ZABAPUTIL_IF_UTIL_AJS~GET_NODE_TYPE, its one importing
    " parameter filled from arg
    FIELD-SYMBOLS <value> TYPE any.
    DATA(lo_json) = zabaputil_cl_util_ajs=>parse( `{"a":"x"}` ).
    DATA(lr_value) = zabaputil_cl_util_util_context=>dyn_call( obj  = lo_json
                                                         name = `get_node_type`
                                                         arg  = `/a` ).
    ASSIGN lr_value->* TO <value>.
    cl_abap_unit_assert=>assert_equals( exp = `str`
                                        act = <value> ).
  ENDMETHOD.

  METHOD missing_member.
    TRY.
        zabaputil_cl_util_util_context=>dyn_call( obj  = zabaputil_cl_util_ajs=>create_empty( )
                                             name = `NO_SUCH_MEMBER` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD typed_values.
    " what a dynamic call passes is typed like the parameter: a string for
    " a CHAR parameter, a structure by its component names
    TYPES:
      BEGIN OF ty_s_in,
        b TYPE string,
        a TYPE string,
      END OF ty_s_in,
      BEGIN OF ty_s_out,
        a TYPE c LENGTH 2,
        b TYPE i,
      END OF ty_s_out.
    DATA ls_out TYPE ty_s_out.
    FIELD-SYMBOLS <value> TYPE any.

    DATA(lr_value) = zabaputil_cl_util_util_context=>dyn_value( type = cl_abap_elemdescr=>get_c( 3 )
                                                           val  = `abcdef` ).
    ASSIGN lr_value->* TO <value>.
    cl_abap_unit_assert=>assert_equals( exp = `abc`
                                        act = <value> ).

    lr_value = zabaputil_cl_util_util_context=>dyn_value(
                   type = CAST cl_abap_datadescr( cl_abap_typedescr=>describe_by_data( ls_out ) )
                   val  = VALUE ty_s_in( a = `xy` b = `7` ) ).
    ASSIGN lr_value->* TO <value>.
    ls_out = <value>.
    cl_abap_unit_assert=>assert_equals( exp = `xy`
                                        act = ls_out-a ).
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = ls_out-b ).
  ENDMETHOD.

ENDCLASS.

"! ================================================================
"! LOCK / DEQUEUE HELPER
"! ================================================================
CLASS ltcl_lock_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS dequeue_from_enqueue           FOR TESTING.
    METHODS dequeue_from_lower             FOR TESTING.
    METHODS dequeue_already_dequeue        FOR TESTING.
    METHODS dequeue_short_name             FOR TESTING.

ENDCLASS.

CLASS ltcl_lock_ops IMPLEMENTATION.

  METHOD dequeue_from_enqueue.
    cl_abap_unit_assert=>assert_equals(
        exp = `DEQUEUE_EVVBAKE`
        act = zabaputil_cl_util_util_context=>lock_get_dequeue_by_enqueue( `ENQUEUE_EVVBAKE` ) ).
  ENDMETHOD.

  METHOD dequeue_from_lower.
    cl_abap_unit_assert=>assert_equals(
        exp = `DEQUEUE_EVVBAKE`
        act = zabaputil_cl_util_util_context=>lock_get_dequeue_by_enqueue( `enqueue_evvbake` ) ).
  ENDMETHOD.

  METHOD dequeue_already_dequeue.
    cl_abap_unit_assert=>assert_equals(
        exp = `DEQUEUE_EVVBAKE`
        act = zabaputil_cl_util_util_context=>lock_get_dequeue_by_enqueue( `DEQUEUE_EVVBAKE` ) ).
  ENDMETHOD.

  METHOD dequeue_short_name.
    cl_abap_unit_assert=>assert_equals(
        exp = `DEQUEUE_EMARA`
        act = zabaputil_cl_util_util_context=>lock_get_dequeue_by_enqueue( `ENQUEUE_EMARA` ) ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! CALENDAR OPERATIONS
"! ================================================================
CLASS ltcl_calendar_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS weekday_monday                 FOR TESTING.
    METHODS weekday_sunday                 FOR TESTING.
    METHODS weekday_wednesday              FOR TESTING.
    METHODS weekday_saturday               FOR TESTING.
    METHODS is_weekend_saturday            FOR TESTING.
    METHODS is_weekend_sunday              FOR TESTING.
    METHODS is_weekend_friday              FOR TESTING.
    METHODS add_workdays_skip_weekend      FOR TESTING.
    METHODS add_workdays_mid_week          FOR TESTING.
    METHODS add_workdays_zero              FOR TESTING.
    METHODS count_workdays_full_week       FOR TESTING.
    METHODS count_workdays_same_day        FOR TESTING.
    METHODS count_workdays_invalid_date    FOR TESTING.
    METHODS count_workdays_backwards       FOR TESTING.

ENDCLASS.

CLASS ltcl_calendar_ops IMPLEMENTATION.

  METHOD weekday_monday.
    cl_abap_unit_assert=>assert_equals( exp = 1
        act = zabaputil_cl_util_util_context=>cal_get_weekday( CONV d( `20240101` ) ) ).
  ENDMETHOD.

  METHOD weekday_sunday.
    cl_abap_unit_assert=>assert_equals( exp = 7
        act = zabaputil_cl_util_util_context=>cal_get_weekday( CONV d( `20240107` ) ) ).
  ENDMETHOD.

  METHOD weekday_wednesday.
    cl_abap_unit_assert=>assert_equals( exp = 3
        act = zabaputil_cl_util_util_context=>cal_get_weekday( CONV d( `20240103` ) ) ).
  ENDMETHOD.

  METHOD weekday_saturday.
    cl_abap_unit_assert=>assert_equals( exp = 6
        act = zabaputil_cl_util_util_context=>cal_get_weekday( CONV d( `20240106` ) ) ).
  ENDMETHOD.

  METHOD is_weekend_saturday.
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>cal_is_weekend( CONV d( `20240106` ) ) ).
  ENDMETHOD.

  METHOD is_weekend_sunday.
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>cal_is_weekend( CONV d( `20240107` ) ) ).
  ENDMETHOD.

  METHOD is_weekend_friday.
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>cal_is_weekend( CONV d( `20240105` ) ) ).
  ENDMETHOD.

  METHOD add_workdays_skip_weekend.
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240318` )
        act = zabaputil_cl_util_util_context=>cal_add_workdays( date = CONV d( `20240315` ) days = 1 ) ).
  ENDMETHOD.

  METHOD add_workdays_mid_week.
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240104` )
        act = zabaputil_cl_util_util_context=>cal_add_workdays( date = CONV d( `20240102` ) days = 2 ) ).
  ENDMETHOD.

  METHOD add_workdays_zero.
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240315` )
        act = zabaputil_cl_util_util_context=>cal_add_workdays( date = CONV d( `20240315` ) days = 0 ) ).
  ENDMETHOD.

  METHOD count_workdays_full_week.
    cl_abap_unit_assert=>assert_equals(
        exp = 5
        act = zabaputil_cl_util_util_context=>cal_count_workdays( date_from = CONV d( `20240101` )
                                                      date_to   = CONV d( `20240108` ) ) ).
  ENDMETHOD.

  METHOD count_workdays_invalid_date.
    " 30 February: the loop never met it and ran forever - a variable, so
    " the syntax check does not reject the literal
    DATA(lv_invalid) = `20240230`.
    TRY.
        zabaputil_cl_util_util_context=>cal_count_workdays( date_from = CONV d( `20240101` )
                                                       date_to   = CONV d( lv_invalid ) ).
        cl_abap_unit_assert=>fail( `invalid date - must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>cal_count_workdays( date_from = CONV d( `20240101` )
                                                       date_to   = VALUE d( ) ).
        cl_abap_unit_assert=>fail( `initial date - must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD count_workdays_backwards.
    cl_abap_unit_assert=>assert_equals(
        exp = 5
        act = zabaputil_cl_util_util_context=>cal_count_workdays( date_from = CONV d( `20240108` )
                                                             date_to   = CONV d( `20240101` ) ) ).
  ENDMETHOD.

  METHOD count_workdays_same_day.
    cl_abap_unit_assert=>assert_equals(
        exp = 0
        act = zabaputil_cl_util_util_context=>cal_count_workdays( date_from = CONV d( `20240101` )
                                                      date_to   = CONV d( `20240101` ) ) ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! ZIP OPERATIONS
"! ================================================================
CLASS ltcl_zip_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS pack_basic                     FOR TESTING.
    METHODS pack_empty                     FOR TESTING.
    METHODS roundtrip                      FOR TESTING.
    METHODS unpack_no_archive              FOR TESTING.
    METHODS one_file_at_a_time             FOR TESTING.

ENDCLASS.

CLASS ltcl_zip_ops IMPLEMENTATION.

  METHOD one_file_at_a_time.
    DATA lo_probe TYPE REF TO object.
    TRY.
        CREATE OBJECT lo_probe TYPE ('CL_ABAP_ZIP').
      CATCH cx_root.
        RETURN.
    ENDTRY.

    DATA(lv_zip) = zabaputil_cl_util_util_context=>zip_pack( VALUE #( ( name    = `a.txt`
                                                                   content = CONV xstring( `41` ) )
                                                                 ( name    = `dir/b.txt`
                                                                   content = CONV xstring( `4242` ) ) ) ).
    DATA(lo_zip) = zabaputil_cl_util_util_context=>zip_load( lv_zip ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `a.txt` ) ( `dir/b.txt` ) )
                                        act = zabaputil_cl_util_util_context=>zip_names( lo_zip ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `4242` )
                                        act = zabaputil_cl_util_util_context=>zip_get( zip  = lo_zip
                                                                                  name = `dir/b.txt` ) ).
    TRY.
        zabaputil_cl_util_util_context=>zip_get( zip  = lo_zip
                                            name = `c.txt` ).
        cl_abap_unit_assert=>fail( `a file the archive does not have has to raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>zip_load( CONV xstring( `48656C6C6F` ) ).
        cl_abap_unit_assert=>fail( `data that is no archive has to raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD unpack_no_archive.
    DATA lo_probe TYPE REF TO object.
    TRY.
        CREATE OBJECT lo_probe TYPE ('CL_ABAP_ZIP').
      CATCH cx_root.
        RETURN.
    ENDTRY.

    " bytes that are no archive raise the one exception of this
    " repository - the ZIP class reports them with a classic exception,
    " which nobody took: a dump
    TRY.
        zabaputil_cl_util_util_context=>zip_unpack( CONV xstring( `48656C6C6F2C20776F726C6421` ) ).
        cl_abap_unit_assert=>fail( `data that is no archive has to raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD pack_basic.
    DATA lo_probe TYPE REF TO object.
    TRY.
        CREATE OBJECT lo_probe TYPE ('CL_ABAP_ZIP').
      CATCH cx_root.
        RETURN.
    ENDTRY.

    DATA(lt_files) = VALUE zabaputil_cl_util_util_context=>ty_t_zip_file(
        ( name = `test.txt` content = CONV xstring( `48656C6C6F` ) ) ).
    DATA(lv_archive) = zabaputil_cl_util_util_context=>zip_pack( lt_files ).
    cl_abap_unit_assert=>assert_not_initial( lv_archive ).
  ENDMETHOD.

  METHOD pack_empty.
    DATA lo_probe TYPE REF TO object.
    TRY.
        CREATE OBJECT lo_probe TYPE ('CL_ABAP_ZIP').
      CATCH cx_root.
        RETURN.
    ENDTRY.

    DATA(lt_files) = VALUE zabaputil_cl_util_util_context=>ty_t_zip_file( ).
    DATA(lv_archive) = zabaputil_cl_util_util_context=>zip_pack( lt_files ).
    cl_abap_unit_assert=>assert_not_initial( lv_archive ).
  ENDMETHOD.

  METHOD roundtrip.
    DATA lo_probe TYPE REF TO object.
    TRY.
        CREATE OBJECT lo_probe TYPE ('CL_ABAP_ZIP').
      CATCH cx_root.
        RETURN.
    ENDTRY.

    DATA(lt_in) = VALUE zabaputil_cl_util_util_context=>ty_t_zip_file(
        ( name = `a.txt` content = CONV xstring( `414141` ) )
        ( name = `b.txt` content = CONV xstring( `424242` ) ) ).

    DATA(lv_archive) = zabaputil_cl_util_util_context=>zip_pack( lt_in ).
    DATA(lt_out) = zabaputil_cl_util_util_context=>zip_unpack( lv_archive ).

    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_out ) ).

    LOOP AT lt_in INTO DATA(ls_in).
      DATA(ls_out) = VALUE #( lt_out[ name = ls_in-name ] OPTIONAL ).
      cl_abap_unit_assert=>assert_equals( exp = ls_in-content act = ls_out-content ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! DEFLATE / ZLIB / ADLER-32 / CODE POINTS
"! ================================================================
CLASS ltcl_gzip_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS gzip_roundtrip                 FOR TESTING.
    METHODS gzip_shrinks                   FOR TESTING.
    METHODS zlib_roundtrip                 FOR TESTING.
    METHODS zlib_header_and_checksum       FOR TESTING.
    METHODS zlib_decompress_foreign        FOR TESTING.
    METHODS zlib_decompress_no_stream      FOR TESTING.
    METHODS adler32_known                  FOR TESTING.
    METHODS adler32_empty                  FOR TESTING.
    METHODS adler32_long                   FOR TESTING.
    METHODS codepoints_ascii               FOR TESTING.
    METHODS codepoints_multibyte           FOR TESTING.
    METHODS codepoints_empty               FOR TESTING.

    METHODS has_gzip
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.

CLASS ltcl_gzip_ops IMPLEMENTATION.

  METHOD has_gzip.
    TRY.
        zabaputil_cl_util_util_context=>gzip_compress( CONV xstring( `00` ) ).
        result = abap_true.
      CATCH cx_root.
        result = abap_false.
    ENDTRY.
  ENDMETHOD.

  METHOD gzip_roundtrip.
    IF has_gzip( ) = abap_false.
      RETURN.
    ENDIF.

    DATA(lv_in) = CONV xstring( `48656C6C6F2C2048656C6C6F2C2048656C6C6F21` ).
    DATA(lv_packed) = zabaputil_cl_util_util_context=>gzip_compress( lv_in ).
    cl_abap_unit_assert=>assert_not_initial( lv_packed ).
    cl_abap_unit_assert=>assert_equals( exp = lv_in
                                        act = zabaputil_cl_util_util_context=>gzip_decompress( lv_packed ) ).
  ENDMETHOD.

  METHOD gzip_shrinks.
    IF has_gzip( ) = abap_false.
      RETURN.
    ENDIF.

    DATA lv_hex TYPE string.
    DO 500 TIMES.
      lv_hex = lv_hex && `41424344`.
    ENDDO.
    DATA(lv_in) = CONV xstring( lv_hex ).
    DATA(lv_packed) = zabaputil_cl_util_util_context=>gzip_compress( lv_in ).
    cl_abap_unit_assert=>assert_true( xsdbool( xstrlen( lv_packed ) < 200 ) ).
  ENDMETHOD.

  METHOD zlib_roundtrip.
    IF has_gzip( ) = abap_false.
      RETURN.
    ENDIF.

    DATA(lv_in) = CONV xstring( `000102030405060708090A0B0C0D0E0FFFFEFDFC` ).
    DATA(lv_packed) = zabaputil_cl_util_util_context=>zlib_compress( lv_in ).
    cl_abap_unit_assert=>assert_equals( exp = lv_in
                                        act = zabaputil_cl_util_util_context=>zlib_decompress( lv_packed ) ).
  ENDMETHOD.

  METHOD zlib_header_and_checksum.
    IF has_gzip( ) = abap_false.
      RETURN.
    ENDIF.

    " `Wikipedia` in ASCII, Adler-32 11E60398
    DATA(lv_packed) = zabaputil_cl_util_util_context=>zlib_compress( CONV xstring( `57696B697065646961` ) ).
    DATA(lv_len) = xstrlen( lv_packed ).
    DATA(lv_off) = lv_len - 4.
    DATA(lv_head) = lv_packed(2).
    DATA(lv_tail) = lv_packed+lv_off(4).
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `789C` )
                                        act = lv_head ).
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `11E60398` )
                                        act = lv_tail ).
  ENDMETHOD.

  METHOD zlib_decompress_foreign.
    IF has_gzip( ) = abap_false.
      RETURN.
    ENDIF.

    " `hello hello hello hello`, packed by another implementation with the
    " best compression - the header is 78 DA there, not 78 9C
    DATA(lv_packed) = CONV xstring( `78DACB48CDC9C957C8402701680308B1` ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `68656C6C6F2068656C6C6F2068656C6C6F2068656C6C6F` )
        act = zabaputil_cl_util_util_context=>zlib_decompress( lv_packed ) ).
  ENDMETHOD.

  METHOD zlib_decompress_no_stream.
    TRY.
        zabaputil_cl_util_util_context=>zlib_decompress( CONV xstring( `0102030405060708` ) ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

    TRY.
        zabaputil_cl_util_util_context=>zlib_decompress( CONV xstring( `789C` ) ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD adler32_known.
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `11E60398` )
        act = zabaputil_cl_util_util_context=>hash_adler32( CONV xstring( `57696B697065646961` ) ) ).
  ENDMETHOD.

  METHOD adler32_empty.
    DATA lv_empty TYPE xstring.
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `00000001` )
                                        act = zabaputil_cl_util_util_context=>hash_adler32( lv_empty ) ).
  ENDMETHOD.

  METHOD adler32_long.
    " 5000 bytes FF, past the deferred modulo - the value another
    " implementation computes for them
    DATA lv_hex TYPE string.
    DO 5000 TIMES.
      lv_hex = lv_hex && `FF`.
    ENDDO.
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `54B27596` )
                                        act = zabaputil_cl_util_util_context=>hash_adler32( CONV xstring( lv_hex ) ) ).
  ENDMETHOD.

  METHOD codepoints_ascii.
    DATA(lt_cp) = zabaputil_cl_util_util_context=>c_get_codepoints( `Az 0` ).
    cl_abap_unit_assert=>assert_equals( exp = 4 act = lines( lt_cp ) ).
    cl_abap_unit_assert=>assert_equals( exp = 65 act = lt_cp[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = 122 act = lt_cp[ 2 ] ).
    cl_abap_unit_assert=>assert_equals( exp = 32 act = lt_cp[ 3 ] ).
    cl_abap_unit_assert=>assert_equals( exp = 48 act = lt_cp[ 4 ] ).
  ENDMETHOD.

  METHOD codepoints_multibyte.
    " a-umlaut (C3 A4), the euro sign (E2 82 AC) and U+1F600 (F0 9F 98 80)
    DATA(lv_text) = zabaputil_cl_util_util_context=>conv_get_string_by_xstring(
                        CONV xstring( `C3A4E282ACF09F9880` ) ).
    DATA(lt_cp) = zabaputil_cl_util_util_context=>c_get_codepoints( lv_text ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lt_cp ) ).
    cl_abap_unit_assert=>assert_equals( exp = 228 act = lt_cp[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = 8364 act = lt_cp[ 2 ] ).
    cl_abap_unit_assert=>assert_equals( exp = 128512 act = lt_cp[ 3 ] ).
  ENDMETHOD.

  METHOD codepoints_empty.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>c_get_codepoints( `` ) ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! RTTI / TABLE DESCRIPTION
"! ================================================================
CLASS ltcl_rtti_ext DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " The on-prem RTTI path needs the DDIC type DFIES and table DD02T,
    " neither exists in the JS transpiler runtime - probe and skip there
    METHODS check_dfies_available
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS dfies_by_table_basic           FOR TESTING.
    METHODS dfies_by_table_has_fields      FOR TESTING.
    METHODS table_descr_basic              FOR TESTING.
    METHODS dfies_by_rollname_basic        FOR TESTING.
    METHODS tab_by_comps                   FOR TESTING.
    METHODS table_buffer_reset_no_raise    FOR TESTING.
    METHODS type_exists                    FOR TESTING.
    METHODS type_nodes_by_name             FOR TESTING.
    METHODS data_by_nodes                  FOR TESTING.
    METHODS dfies_by_rollname_unknown      FOR TESTING.
    METHODS data_element_text_types        FOR TESTING.

ENDCLASS.

CLASS ltcl_rtti_ext IMPLEMENTATION.

  METHOD check_dfies_available.
    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    cl_abap_typedescr=>describe_by_name(
      EXPORTING
        p_name         = `DFIES`
      RECEIVING
        p_descr_ref    = lo_descr
      EXCEPTIONS
        type_not_found = 1
        OTHERS         = 2 ).
    result = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD dfies_by_table_basic.
    IF check_dfies_available( ) = abap_false.
      RETURN.
    ENDIF.
    DATA(lt_result) = zabaputil_cl_util_util_context=>rtti_get_t_dfies_by_table_name( `ZABAPUTIL_T_91` ).
    cl_abap_unit_assert=>assert_not_initial( lt_result ).
  ENDMETHOD.

  METHOD dfies_by_table_has_fields.
    IF check_dfies_available( ) = abap_false.
      RETURN.
    ENDIF.
    DATA(lt_result) = zabaputil_cl_util_util_context=>rtti_get_t_dfies_by_table_name( `ZABAPUTIL_T_91` ).
    DATA(lv_found) = abap_false.
    LOOP AT lt_result INTO DATA(ls_dfies).
      IF ls_dfies-fieldname = `ID`.
        lv_found = abap_true.
        EXIT.
      ENDIF.
    ENDLOOP.
    cl_abap_unit_assert=>assert_true( lv_found ).
  ENDMETHOD.

  METHOD table_buffer_reset_no_raise.
    " no table of that name, or no SBUF_GENERIC_RESET (ABAP Cloud, the JS
    " runtime): nothing happens, and nothing reaches the caller
    zabaputil_cl_util_util_context=>db_reset_table_buffer( `ZZ_NO_SUCH_TABLE_AT_ALL` ).
  ENDMETHOD.

  METHOD tab_by_comps.
    DATA lv_id   TYPE string.
    DATA lv_qty  TYPE i.
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    DATA(lr_tab) = zabaputil_cl_util_util_context=>rtti_create_tab_by_comps( VALUE #(
        ( name = `ID`  type = CAST #( cl_abap_datadescr=>describe_by_data( lv_id ) ) )
        ( name = `QTY` type = CAST #( cl_abap_datadescr=>describe_by_data( lv_qty ) ) ) ) ).
    cl_abap_unit_assert=>assert_bound( lr_tab ).
    ASSIGN lr_tab->* TO <tab>.
    cl_abap_unit_assert=>assert_initial( <tab> ).
    INSERT INITIAL LINE INTO TABLE <tab> ASSIGNING FIELD-SYMBOL(<row>).
    ASSIGN COMPONENT `QTY` OF STRUCTURE <row> TO FIELD-SYMBOL(<qty>).
    cl_abap_unit_assert=>assert_subrc( ).
    <qty> = 7.
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( <tab> ) ).
  ENDMETHOD.

  METHOD type_exists.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_type_exists( `STRING` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_type_exists( `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_type_exists( `ZZ_NO_SUCH_TYPE_AT_ALL` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_type_exists( `` ) ).
  ENDMETHOD.

  METHOD type_nodes_by_name.
    " a table of the dictionary: a structure of fields of characters
    DATA(lt_node) = zabaputil_cl_util_util_context=>rtti_get_t_type_node_by_name( `zabaputil_t_91` ).
    cl_abap_unit_assert=>assert_not_initial( lt_node ).
    cl_abap_unit_assert=>assert_equals( exp = `S` act = lt_node[ 1 ]-kind ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lt_node[ 1 ]-parent ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_node[ name = `ID` ] ) ) ).
    DATA(ls_id) = lt_node[ name = `ID` ].
    cl_abap_unit_assert=>assert_equals( exp = 1 act = ls_id-parent ).
    cl_abap_unit_assert=>assert_equals( exp = `E` act = ls_id-kind ).
    cl_abap_unit_assert=>assert_equals( exp = `C` act = ls_id-type ).
    cl_abap_unit_assert=>assert_equals( exp = 32 act = ls_id-length ).
    " an elementary type of the language
    lt_node = zabaputil_cl_util_util_context=>rtti_get_t_type_node_by_name( `STRING` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_node ) ).
    cl_abap_unit_assert=>assert_equals( exp = `STRING` act = lt_node[ 1 ]-type ).
    " no data type, and no type at all
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>rtti_get_t_type_node_by_name( `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT` ) ).
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>rtti_get_t_type_node_by_name( `ZZ_NO_SUCH_TYPE_AT_ALL` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_t_type_node_by_name( `` ) ).
  ENDMETHOD.

  METHOD data_by_nodes.
    FIELD-SYMBOLS <data>  TYPE any.
    FIELD-SYMBOLS <rows>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <field> TYPE any.

    " a structure: a number text, an amount, a table of rows of two
    " components, a structure without components
    DATA(lr_data) = zabaputil_cl_util_util_context=>rtti_create_data_by_nodes( VALUE #(
        ( id = 1 parent = 0 kind = `S` )
        ( id = 2 parent = 1 kind = `E` name = `VBELN` type = `N` length = 10 )
        ( id = 3 parent = 1 kind = `E` name = `AMOUNT` type = `P` length = 8 decimals = 2 )
        ( id = 4 parent = 1 kind = `T` name = `T_ITEMS` )
        ( id = 5 parent = 4 kind = `S` )
        ( id = 6 parent = 5 kind = `E` name = `POS` type = `I` )
        ( id = 7 parent = 5 kind = `E` name = `TEXT` type = `STRING` )
        ( id = 8 parent = 1 kind = `S` name = `EMPTY` )
        ( id = 9 parent = 1 kind = `D` name = `NOWHERE` type = `ZZ_NO_SUCH_TYPE_AT_ALL` ) ) ).
    cl_abap_unit_assert=>assert_bound( lr_data ).
    ASSIGN lr_data->* TO <data>.

    ASSIGN COMPONENT `VBELN` OF STRUCTURE <data> TO <field>.
    cl_abap_unit_assert=>assert_subrc( ).
    <field> = 42.
    cl_abap_unit_assert=>assert_equals( exp = `0000000042` act = |{ <field> }| ).

    ASSIGN COMPONENT `AMOUNT` OF STRUCTURE <data> TO <field>.
    <field> = '12.345'.
    cl_abap_unit_assert=>assert_equals( exp = `12.35` act = |{ <field> }| ).

    ASSIGN COMPONENT `T_ITEMS` OF STRUCTURE <data> TO <rows>.
    cl_abap_unit_assert=>assert_subrc( ).
    INSERT INITIAL LINE INTO TABLE <rows> ASSIGNING FIELD-SYMBOL(<row>).
    ASSIGN COMPONENT `TEXT` OF STRUCTURE <row> TO <field>.
    cl_abap_unit_assert=>assert_subrc( ).

    " what cannot be made is a text
    ASSIGN COMPONENT `EMPTY` OF STRUCTURE <data> TO <field>.
    <field> = `a text`.
    cl_abap_unit_assert=>assert_equals( exp = `a text` act = <field> ).
    ASSIGN COMPONENT `NOWHERE` OF STRUCTURE <data> TO <field>.
    <field> = `a text`.
    cl_abap_unit_assert=>assert_equals( exp = `a text` act = <field> ).

    " no type, no data
    cl_abap_unit_assert=>assert_not_bound( zabaputil_cl_util_util_context=>rtti_create_data_by_nodes( VALUE #( ) ) ).
  ENDMETHOD.

  METHOD dfies_by_rollname_basic.
    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    IF check_dfies_available( ) = abap_false.
      RETURN.
    ENDIF.
    " the JS runtime knows DFIES but not every DDIC data element
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = `MANDT`
                                         RECEIVING  p_descr_ref    = lo_descr
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    DATA(ls_result) = zabaputil_cl_util_util_context=>rtti_get_s_dfies_by_rollname( `MANDT` ).
    " rollname and inttype hold on every runtime - DATATYPE and LENG do
    " not: the JS runtime reports MANDT as CHAR of 6 bytes, a system as CLNT 3
    cl_abap_unit_assert=>assert_equals( exp = `MANDT`
                                        act = condense( CONV string( ls_result-rollname ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `C`
                                        act = ls_result-inttype ).
  ENDMETHOD.

  METHOD dfies_by_rollname_unknown.
    " no data element of that name - empty, not an exception; also the
    " answer on ABAP Cloud and in the JS runtime, which have no DFIES
    DATA(ls_result) = zabaputil_cl_util_util_context=>rtti_get_s_dfies_by_rollname( `ZZ_NO_SUCH_DATA_ELEMENT` ).
    cl_abap_unit_assert=>assert_initial( ls_result ).
  ENDMETHOD.

  METHOD data_element_text_types.
    " each type picks its field of rtti_get_data_element_texts - compared
    " against that method, so the test holds whatever the texts are
    DATA(ls_texts) = zabaputil_cl_util_util_context=>rtti_get_data_element_texts( `MANDT` ).
    cl_abap_unit_assert=>assert_equals(
        exp = ls_texts-header
        act = zabaputil_cl_util_util_context=>rtti_get_data_element_text( val = `MANDT` type = `H` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = ls_texts-medium
        act = zabaputil_cl_util_util_context=>rtti_get_data_element_text( val = `MANDT` type = `m` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = ls_texts-long
        act = zabaputil_cl_util_util_context=>rtti_get_data_element_text( val = `MANDT` type = `L` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = ls_texts-short
        act = zabaputil_cl_util_util_context=>rtti_get_data_element_text( `MANDT` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = ls_texts-short
        act = zabaputil_cl_util_util_context=>rtti_get_data_element_text( val = `MANDT` type = `X` ) ).
  ENDMETHOD.

  METHOD table_descr_basic.
    IF check_dfies_available( ) = abap_false.
      RETURN.
    ENDIF.
    DATA(lv_result) = zabaputil_cl_util_util_context=>rtti_get_table_desrc( `ZABAPUTIL_T_91` ).
    cl_abap_unit_assert=>assert_not_initial( lv_result ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! TRANSPORT REQUEST OPERATIONS
"! ================================================================
CLASS ltcl_transport_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS get_user_requests              FOR TESTING.

ENDCLASS.

CLASS ltcl_transport_ops IMPLEMENTATION.

  METHOD get_user_requests.
    DATA(lt_result) = zabaputil_cl_util_util_context=>tr_get_user_requests( ) ##NEEDED.
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! TABLE OF STRINGS BY NAMES, TYPE KINDS
"! ================================================================
CLASS ltcl_tab_by_names DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS string_columns                 FOR TESTING.
    METHODS type_kinds                     FOR TESTING.

ENDCLASS.

CLASS ltcl_tab_by_names IMPLEMENTATION.

  METHOD string_columns.
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.

    DATA(lr_tab) = zabaputil_cl_util_util_context=>rtti_create_tab_by_names(
                       VALUE #( ( `ORDER_ID` ) ( `TEXT` ) ) ).
    ASSIGN lr_tab->* TO <tab>.
    cl_abap_unit_assert=>assert_initial( <tab> ).

    INSERT INITIAL LINE INTO TABLE <tab> ASSIGNING FIELD-SYMBOL(<row>).
    ASSIGN COMPONENT `TEXT` OF STRUCTURE <row> TO FIELD-SYMBOL(<text>).
    cl_abap_unit_assert=>assert_subrc( ).
    " a string: nothing of a long value is cut off
    <text> = repeat( val = `x`
                     occ = 500 ).
    cl_abap_unit_assert=>assert_equals( exp = 500
                                        act = strlen( <text> ) ).
    " two names, two components
    ASSIGN COMPONENT 3 OF STRUCTURE <row> TO <text>.
    cl_abap_unit_assert=>assert_subrc( exp = 4 ).
  ENDMETHOD.

  METHOD type_kinds.
    DATA lv_char   TYPE c LENGTH 3.
    DATA lv_numc   TYPE n LENGTH 3.
    DATA lv_string TYPE string.
    DATA lv_hex    TYPE x LENGTH 2.
    DATA lv_bytes  TYPE xstring.
    DATA lv_packed TYPE p LENGTH 8 DECIMALS 2.

    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_util_context=>cv_typedescr_typekind_char
                                        act = zabaputil_cl_util_util_context=>rtti_get_type_kind( lv_char ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_util_context=>cv_typedescr_typekind_num
                                        act = zabaputil_cl_util_util_context=>rtti_get_type_kind( lv_numc ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_util_context=>cv_typedescr_typekind_string
                                        act = zabaputil_cl_util_util_context=>rtti_get_type_kind( lv_string ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_util_context=>cv_typedescr_typekind_hex
                                        act = zabaputil_cl_util_util_context=>rtti_get_type_kind( lv_hex ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_util_context=>cv_typedescr_typekind_xstring
                                        act = zabaputil_cl_util_util_context=>rtti_get_type_kind( lv_bytes ) ).

    " a number by its type kind - a NUMC and a text are none
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_typekind_number(
                                          zabaputil_cl_util_util_context=>rtti_get_type_kind( lv_packed ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_typekind_number(
                                           zabaputil_cl_util_util_context=>rtti_get_type_kind( lv_numc ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_typekind_number(
                                           zabaputil_cl_util_util_context=>rtti_get_type_kind( lv_string ) ) ).
  ENDMETHOD.

ENDCLASS.

"! ================================================================
"! XML PULL READER
"! ================================================================
CLASS ltcl_xml_reader DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS read
      IMPORTING
        xml           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS nodes_in_order                 FOR TESTING.
    METHODS attributes                     FOR TESTING.
    METHODS entities_and_blanks            FOR TESTING.
    METHODS namespace_prefix               FOR TESTING.
    METHODS broken_document                FOR TESTING.

ENDCLASS.

CLASS ltcl_xml_reader IMPLEMENTATION.

  METHOD read.
    " every node as one token: +name[attr=value] for an opening, =value for
    " a text, -name for an end
    DATA lv_kind  TYPE string.
    DATA lv_name  TYPE string.
    DATA lv_value TYPE string.
    DATA lt_attr  TYPE zabaputil_cl_util_util_context=>ty_t_xml_attribute.

    DATA(lo_reader) = zabaputil_cl_util_util_context=>xml_reader_create(
                          zabaputil_cl_util_util_context=>conv_get_xstring_by_string( xml ) ).
    DO.
      zabaputil_cl_util_util_context=>xml_reader_next( EXPORTING reader      = lo_reader
                                                  IMPORTING kind        = lv_kind
                                                            name        = lv_name
                                                            value       = lv_value
                                                            t_attribute = lt_attr ).
      CASE lv_kind.
        WHEN zabaputil_cl_util_util_context=>cs_xml_node-open.
          result = |{ result }+{ lv_name }|.
          LOOP AT lt_attr INTO DATA(ls_attr).
            result = |{ result }[{ ls_attr-name }={ ls_attr-value }]|.
          ENDLOOP.
        WHEN zabaputil_cl_util_util_context=>cs_xml_node-value.
          result = |{ result }={ lv_value }|.
        WHEN zabaputil_cl_util_util_context=>cs_xml_node-close.
          result = |{ result }-{ lv_name }|.
        WHEN OTHERS.
          EXIT.
      ENDCASE.
    ENDDO.
  ENDMETHOD.

  METHOD nodes_in_order.
    cl_abap_unit_assert=>assert_equals( exp = `+a+b=1-b+c-c-a`
                                        act = read( `<a><b>1</b><c/></a>` ) ).
  ENDMETHOD.

  METHOD attributes.
    cl_abap_unit_assert=>assert_equals(
        exp = `+row[r=2][spans=1:3]+c[r=A2][t=s]-c-row`
        act = read( `<?xml version="1.0" encoding="UTF-8"?><row r="2" spans="1:3"><c r="A2" t="s"/></row>` ) ).
  ENDMETHOD.

  METHOD entities_and_blanks.
    " an entity arrives decoded, and a text of blanks only is kept
    cl_abap_unit_assert=>assert_equals( exp = `+a+t=a&b<c-t+t=  -t-a`
                                        act = read( `<a><t>a&amp;b&lt;c</t><t>  </t></a>` ) ).
  ENDMETHOD.

  METHOD namespace_prefix.
    " the name without its prefix, on an element and on an attribute
    DATA(lv_act) = read( `<x:a xmlns:x="urn:x" xmlns:r="urn:r"><x:b r:id="rId1"/></x:a>` ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_act CS `+b[id=rId1]-b-a` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `+a`
                                        act = substring( val = lv_act
                                                         len = 2 ) ).
  ENDMETHOD.

  METHOD broken_document.
    TRY.
        read( `<a><b></a>` ).
        cl_abap_unit_assert=>fail( `a document that is not well-formed has to raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.

"! ================================================================
"! XLSX CONVERSION
"! ================================================================
CLASS ltcl_xlsx_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS xlsx_by_itab_basic             FOR TESTING.
    METHODS xlsx_by_itab_elementary        FOR TESTING.
    METHODS itab_by_xlsx_empty             FOR TESTING.

ENDCLASS.

CLASS ltcl_xlsx_ops IMPLEMENTATION.

  METHOD xlsx_by_itab_basic.
    TYPES: BEGIN OF ty_row,
             text   TYPE string,
             num    TYPE i,
             amount TYPE p LENGTH 8 DECIMALS 2,
             date   TYPE d,
             numc   TYPE n LENGTH 4,
             sub    TYPE string_table,
           END OF ty_row.
    DATA lt_tab TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    lt_tab = VALUE #( ( text = `  a&b<c` num = -5 amount = `-12.5` date = `20240315` numc = `0042` )
                      ( text = |x{ cl_abap_char_utilities=>form_feed }y| ) ).

    DATA(lt_files) = zabaputil_cl_util_util_context=>zip_unpack( zabaputil_cl_util_util_context=>conv_get_xlsx_by_itab( lt_tab ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( lt_files ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_files[ name = `[Content_Types].xml` ] ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_files[ name = `xl/workbook.xml` ] ) ) ).

    DATA(lv_sheet) = zabaputil_cl_util_util_context=>conv_get_string_by_xstring(
                         lt_files[ name = `xl/worksheets/sheet1.xml` ]-content ).
    " a number as value, leading blanks kept, & and < escaped, the form
    " feed XML forbids dropped, a NUMC as text, a date in ISO form, a table
    " column and an initial date empty
    DATA(lv_text) = `<c t="inlineStr"><is><t xml:space="preserve">`.
    DATA(lv_end) = `</t></is></c>`.
    DATA(lv_exp) = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>`
                && `<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>`
                && |<row>{ lv_text }TEXT{ lv_end }{ lv_text }NUM{ lv_end }{ lv_text }AMOUNT{ lv_end }|
                && |{ lv_text }DATE{ lv_end }{ lv_text }NUMC{ lv_end }{ lv_text }SUB{ lv_end }</row>|
                && |<row>{ lv_text }  a&amp;b&lt;c{ lv_end }<c><v>-5</v></c><c><v>-12.50</v></c>|
                && |{ lv_text }2024-03-15{ lv_end }{ lv_text }0042{ lv_end }<c/></row>|
                && |<row>{ lv_text }xy{ lv_end }<c><v>0</v></c><c><v>0.00</v></c><c/>{ lv_text }0000{ lv_end }<c/></row>|
                && `</sheetData></worksheet>`.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_sheet ).
  ENDMETHOD.

  METHOD xlsx_by_itab_elementary.
    " a table without components is one column
    DATA(lt_files) = zabaputil_cl_util_util_context=>zip_unpack(
                         zabaputil_cl_util_util_context=>conv_get_xlsx_by_itab( VALUE string_table( ( `a` ) ) ) ).
    DATA(lv_sheet) = zabaputil_cl_util_util_context=>conv_get_string_by_xstring(
                         lt_files[ name = `xl/worksheets/sheet1.xml` ]-content ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_sheet CS `<row><c t="inlineStr"><is><t xml:space="preserve">a</t></is></c></row>` ) ).
  ENDMETHOD.

  METHOD itab_by_xlsx_empty.
    DATA lv_xstring TYPE xstring.
    DATA lr_result TYPE REF TO data.
    TRY.
        zabaputil_cl_util_util_context=>conv_get_itab_by_xlsx( EXPORTING val    = lv_xstring
                                                          IMPORTING result = lr_result ).
        cl_abap_unit_assert=>fail( `not implemented - must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! SOURCE CODE READING
"! ================================================================
CLASS ltcl_source_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS source_get_method_basic        FOR TESTING.

ENDCLASS.

CLASS ltcl_source_ops IMPLEMENTATION.

  METHOD source_get_method_basic.
    DATA(lt_source) = zabaputil_cl_util_util_context=>source_get_method(
        iv_classname  = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT`
        iv_methodname = `C_TRIM` ).
    cl_abap_unit_assert=>assert_not_initial( lt_source ).
  ENDMETHOD.

ENDCLASS.

"! ================================================================
"! THE DIGEST CLASSES, CALLED BY NAME
"! ================================================================
CLASS ltcl_hash_digest DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS hash_of_a_text                 FOR TESTING.
    METHODS hash_of_bytes                  FOR TESTING.
    METHODS hash_algorithm_as_written      FOR TESTING.
    METHODS hmac_of_a_text                 FOR TESTING.

ENDCLASS.

CLASS ltcl_hash_digest IMPLEMENTATION.

  METHOD hash_of_a_text.
    " the published test vectors of `abc`; where the runtime has no digest
    " class there is nothing to assert
    IF zabaputil_cl_util_util_context=>rtti_check_class_exists( `CL_ABAP_MESSAGE_DIGEST` ) = abap_false.
      RETURN.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = `BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD`
        act = to_upper( zabaputil_cl_util_util_context=>hash_calculate( `abc` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `900150983CD24FB0D6963F7D28E17F72`
        act = to_upper( zabaputil_cl_util_util_context=>hash_calculate( val       = `abc`
                                                                   algorithm = `MD5` ) ) ).
  ENDMETHOD.

  METHOD hash_of_bytes.
    DATA lv_abc TYPE xstring.

    IF zabaputil_cl_util_util_context=>rtti_check_class_exists( `CL_ABAP_MESSAGE_DIGEST` ) = abap_false.
      RETURN.
    ENDIF.
    lv_abc = `616263`.
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `900150983CD24FB0D6963F7D28E17F72` )
        act = zabaputil_cl_util_util_context=>hash_calculate_raw( val       = lv_abc
                                                             algorithm = `MD5` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `A9993E364706816ABA3E25717850C26C9CD0D89D` )
        act = zabaputil_cl_util_util_context=>hash_calculate_raw( val       = lv_abc
                                                             algorithm = `SHA1` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD` )
        act = zabaputil_cl_util_util_context=>hash_calculate_raw( lv_abc ) ).
  ENDMETHOD.

  METHOD hash_algorithm_as_written.
    " a character field, lower case and padded: the caller's spelling is
    " not what reaches the digest class
    DATA lv_abc       TYPE xstring.
    DATA lv_algorithm TYPE c LENGTH 10.

    IF zabaputil_cl_util_util_context=>rtti_check_class_exists( `CL_ABAP_MESSAGE_DIGEST` ) = abap_false.
      RETURN.
    ENDIF.
    lv_abc = `616263`.
    lv_algorithm = `md5`.
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `900150983CD24FB0D6963F7D28E17F72` )
        act = zabaputil_cl_util_util_context=>hash_calculate_raw( val       = lv_abc
                                                             algorithm = lv_algorithm ) ).
  ENDMETHOD.

  METHOD hmac_of_a_text.
    IF zabaputil_cl_util_util_context=>rtti_check_class_exists( `CL_ABAP_HMAC` ) = abap_false.
      RETURN.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = `F7BC83F430538424B13298E6AA6FB143EF4D59A14946175997479DBC2D1A3CD8`
        act = to_upper( zabaputil_cl_util_util_context=>hash_hmac(
                            val = `The quick brown fox jumps over the lazy dog`
                            key = `key` ) ) ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_escaping DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS escape_html_special_chars     FOR TESTING.
    METHODS escape_html_no_special        FOR TESTING.
    METHODS escape_json_special_chars     FOR TESTING.
    METHODS url_encode_unreserved         FOR TESTING.
    METHODS url_encode_special            FOR TESTING.
    METHODS url_encode_umlaut             FOR TESTING.
    METHODS url_encode_emoji              FOR TESTING.
    METHODS url_decode_simple             FOR TESTING.
    METHODS url_decode_plus_as_space      FOR TESTING.
    METHODS url_roundtrip                 FOR TESTING.

ENDCLASS.

CLASS ltcl_escaping IMPLEMENTATION.

  METHOD escape_html_special_chars.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>c_escape_html( `<a href="x">Tom & Jerry's</a>` )
        exp = `&lt;a href=&quot;x&quot;&gt;Tom &amp; Jerry&#39;s&lt;/a&gt;` ).
  ENDMETHOD.

  METHOD escape_html_no_special.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>c_escape_html( `hello world` )
        exp = `hello world` ).
  ENDMETHOD.

  METHOD escape_json_special_chars.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>c_escape_json( `say "hi" \ end` )
        exp = `say \"hi\" \\ end` ).
  ENDMETHOD.

  METHOD url_encode_unreserved.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>url_encode( `Hello-World_1.2~x` )
        exp = `Hello-World_1.2~x` ).
  ENDMETHOD.

  METHOD url_encode_special.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>url_encode( `a b&c=d` )
        exp = `a%20b%26c%3Dd` ).
  ENDMETHOD.

  METHOD url_encode_umlaut.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>url_encode( `ä` )
        exp = `%C3%A4` ).
  ENDMETHOD.

  METHOD url_encode_emoji.
    " a character outside the BMP is two UTF-16 code units - encoded as one
    " UTF-8 sequence, not as two broken halves. Built from its bytes: the
    " source stays 7-bit
    DATA(lv_emoji) = zabaputil_cl_util_util_context=>conv_get_string_by_xstring( CONV xstring( `F09F9880` ) ).
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>url_encode( |a{ lv_emoji }b| )
        exp = `a%F0%9F%98%80b` ).
  ENDMETHOD.

  METHOD url_decode_simple.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>url_decode( `a%20b%26c%3Dd` )
        exp = `a b&c=d` ).
  ENDMETHOD.

  METHOD url_decode_plus_as_space.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>url_decode( `a+b` )
        exp = `a b` ).
  ENDMETHOD.

  METHOD url_roundtrip.
    DATA(lv_original) = `Straße 5 / Haus?x=1&y=äöü`.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>url_decode( zabaputil_cl_util_util_context=>url_encode( lv_original ) )
        exp = lv_original ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_levenshtein DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS distance_classic              FOR TESTING.
    METHODS distance_equal                FOR TESTING.
    METHODS distance_empty_first          FOR TESTING.
    METHODS distance_empty_second         FOR TESTING.
    METHODS distance_single_swap          FOR TESTING.

ENDCLASS.

CLASS ltcl_levenshtein IMPLEMENTATION.

  METHOD distance_classic.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>c_levenshtein( val1 = `kitten`
                                                        val2 = `sitting` )
        exp = 3 ).
  ENDMETHOD.

  METHOD distance_equal.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>c_levenshtein( val1 = `abap`
                                                        val2 = `abap` )
        exp = 0 ).
  ENDMETHOD.

  METHOD distance_empty_first.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>c_levenshtein( val1 = ``
                                                        val2 = `abc` )
        exp = 3 ).
  ENDMETHOD.

  METHOD distance_empty_second.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>c_levenshtein( val1 = `abc`
                                                        val2 = `` )
        exp = 3 ).
  ENDMETHOD.

  METHOD distance_single_swap.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>c_levenshtein( val1 = `flaw`
                                                        val2 = `lawn` )
        exp = 2 ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_uuid_conv DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS c32_to_c36                    FOR TESTING.
    METHODS c36_to_c32                    FOR TESTING.
    METHODS c32_to_c22_zero               FOR TESTING.
    METHODS c22_roundtrip                 FOR TESTING.
    METHODS c22_length                    FOR TESTING.

ENDCLASS.

CLASS ltcl_uuid_conv IMPLEMENTATION.

  METHOD c32_to_c36.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>uuid_conv_c32_to_c36( `550E8400E29B41D4A716446655440000` )
        exp = `550E8400-E29B-41D4-A716-446655440000` ).
  ENDMETHOD.

  METHOD c36_to_c32.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>uuid_conv_c36_to_c32( `550e8400-e29b-41d4-a716-446655440000` )
        exp = `550E8400E29B41D4A716446655440000` ).
  ENDMETHOD.

  METHOD c32_to_c22_zero.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>uuid_conv_c32_to_c22( `00000000000000000000000000000000` )
        exp = `AAAAAAAAAAAAAAAAAAAAAA` ).
  ENDMETHOD.

  METHOD c22_roundtrip.
    DATA(lv_c32) = `00112233445566778899AABBCCDDEEFF`.
    DATA(lv_c22) = zabaputil_cl_util_util_context=>uuid_conv_c32_to_c22( lv_c32 ).
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>uuid_conv_c22_to_c32( lv_c22 )
        exp = lv_c32 ).
  ENDMETHOD.

  METHOD c22_length.
    DATA(lv_c22) = zabaputil_cl_util_util_context=>uuid_conv_c32_to_c22( `550E8400E29B41D4A716446655440000` ).
    cl_abap_unit_assert=>assert_equals(
        act = strlen( lv_c22 )
        exp = 22 ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_itab_aggregations DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_flight,
        carrid TYPE string,
        price  TYPE i,
      END OF ty_s_flight.
    TYPES ty_t_flight TYPE STANDARD TABLE OF ty_s_flight WITH EMPTY KEY.

    METHODS get_flights
      RETURNING
        VALUE(result) TYPE ty_t_flight.

    METHODS sum_by                        FOR TESTING.
    METHODS sum_by_unknown_field          FOR TESTING.
    METHODS distinct                      FOR TESTING.
    METHODS group_sum_by                  FOR TESTING.
    METHODS group_negative_numbers        FOR TESTING.

ENDCLASS.

CLASS ltcl_itab_aggregations IMPLEMENTATION.

  METHOD get_flights.
    result = VALUE #( ( carrid = `LH` price = 100 )
                      ( carrid = `LH` price = 150 )
                      ( carrid = `AA` price = 200 )
                      ( carrid = `LH` price = 50 ) ).
  ENDMETHOD.

  METHOD sum_by.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>itab_sum_by( tab       = get_flights( )
                                                      fieldname = `PRICE` )
        exp = CONV decfloat34( 500 ) ).
  ENDMETHOD.

  METHOD sum_by_unknown_field.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>itab_sum_by( tab       = get_flights( )
                                                      fieldname = `DOES_NOT_EXIST` )
        exp = CONV decfloat34( 0 ) ).
  ENDMETHOD.

  METHOD distinct.
    DATA(lt_distinct) = zabaputil_cl_util_util_context=>itab_distinct( tab       = get_flights( )
                                                                  fieldname = `CARRID` ).
    cl_abap_unit_assert=>assert_equals(
        act = lines( lt_distinct )
        exp = 2 ).
    cl_abap_unit_assert=>assert_equals(
        act = lt_distinct[ 1 ]
        exp = `LH` ).
    cl_abap_unit_assert=>assert_equals(
        act = lt_distinct[ 2 ]
        exp = `AA` ).
  ENDMETHOD.

  METHOD group_negative_numbers.
    " a negative number is written `-5` by distinct, group_sum_by and
    " count_by alike - a plain move wrote `5-`
    TYPES: BEGIN OF ty, grp TYPE i, val TYPE i, END OF ty.
    DATA lt_tab TYPE STANDARD TABLE OF ty WITH EMPTY KEY.
    lt_tab = VALUE #( ( grp = -5 val = 1 ) ( grp = 3 val = 2 ) ( grp = -5 val = 4 ) ).

    DATA(lt_distinct) = zabaputil_cl_util_util_context=>itab_distinct( tab       = lt_tab
                                                                  fieldname = `GRP` ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `-5` ) ( `3` ) )
                                        act = lt_distinct ).

    DATA(lt_sums) = zabaputil_cl_util_util_context=>itab_group_sum_by( tab      = lt_tab
                                                                  group_by = `GRP`
                                                                  sum_by   = `VAL` ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_sums ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-5`
                                        act = lt_sums[ 1 ]-n ).
    cl_abap_unit_assert=>assert_equals( exp = `5`
                                        act = lt_sums[ 1 ]-v ).

    DATA(lt_count) = zabaputil_cl_util_util_context=>itab_count_by( tab       = lt_tab
                                                               fieldname = `GRP` ).
    cl_abap_unit_assert=>assert_equals( exp = `-5`
                                        act = lt_count[ 1 ]-n ).
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = lt_count[ 1 ]-v ).
    cl_abap_unit_assert=>assert_equals( exp = `3`
                                        act = lt_count[ 2 ]-n ).
  ENDMETHOD.

  METHOD group_sum_by.
    DATA(lt_sums) = zabaputil_cl_util_util_context=>itab_group_sum_by( tab      = get_flights( )
                                                                  group_by = `CARRID`
                                                                  sum_by   = `PRICE` ).
    cl_abap_unit_assert=>assert_equals(
        act = lines( lt_sums )
        exp = 2 ).
    cl_abap_unit_assert=>assert_equals(
        act = lt_sums[ 1 ]-n
        exp = `LH` ).
    cl_abap_unit_assert=>assert_equals(
        act = lt_sums[ 1 ]-v
        exp = `300` ).
    cl_abap_unit_assert=>assert_equals(
        act = lt_sums[ 2 ]-n
        exp = `AA` ).
    cl_abap_unit_assert=>assert_equals(
        act = lt_sums[ 2 ]-v
        exp = `200` ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_num_round DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS round_half_up                 FOR TESTING.
    METHODS round_half_up_negative        FOR TESTING.
    METHODS round_up                      FOR TESTING.
    METHODS round_down                    FOR TESTING.
    METHODS round_two_decimals            FOR TESTING.

ENDCLASS.

CLASS ltcl_num_round IMPLEMENTATION.

  METHOD round_half_up.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>num_round( CONV decfloat34( '2.5' ) )
        exp = CONV decfloat34( 3 ) ).
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>num_round( CONV decfloat34( '2.4' ) )
        exp = CONV decfloat34( 2 ) ).
  ENDMETHOD.

  METHOD round_half_up_negative.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>num_round( CONV decfloat34( '-2.5' ) )
        exp = CONV decfloat34( -3 ) ).
  ENDMETHOD.

  METHOD round_up.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>num_round( val  = CONV decfloat34( '2.1' )
                                                    mode = `UP` )
        exp = CONV decfloat34( 3 ) ).
  ENDMETHOD.

  METHOD round_down.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>num_round( val  = CONV decfloat34( '2.9' )
                                                    mode = `DOWN` )
        exp = CONV decfloat34( 2 ) ).
  ENDMETHOD.

  METHOD round_two_decimals.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>num_round( val      = CONV decfloat34( '2.345' )
                                                    decimals = 2 )
        exp = CONV decfloat34( '2.35' ) ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_mimetype_lang DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS mimetype_json                 FOR TESTING.
    METHODS mimetype_xlsx                 FOR TESTING.
    METHODS mimetype_uppercase            FOR TESTING.
    METHODS mimetype_unknown              FOR TESTING.
    METHODS lang_sap_to_iso_german        FOR TESTING.
    METHODS lang_sap_to_iso_lowercase     FOR TESTING.
    METHODS lang_iso_to_sap_english       FOR TESTING.
    METHODS lang_iso_to_sap_uppercase     FOR TESTING.

ENDCLASS.

CLASS ltcl_mimetype_lang IMPLEMENTATION.

  METHOD mimetype_json.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>file_get_mimetype( `data.json` )
        exp = `application/json` ).
  ENDMETHOD.

  METHOD mimetype_xlsx.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>file_get_mimetype( `report.xlsx` )
        exp = `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet` ).
  ENDMETHOD.

  METHOD mimetype_uppercase.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>file_get_mimetype( `IMAGE.PNG` )
        exp = `image/png` ).
  ENDMETHOD.

  METHOD mimetype_unknown.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>file_get_mimetype( `file.xyz` )
        exp = `application/octet-stream` ).
  ENDMETHOD.

  METHOD lang_sap_to_iso_german.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>lang_sap_to_iso( `D` )
        exp = `de` ).
  ENDMETHOD.

  METHOD lang_sap_to_iso_lowercase.
    " SAP language keys are case-sensitive - a lower-case key is another
    " language than its upper-case twin (c Catalan vs C Czech), never English
    cl_abap_unit_assert=>assert_differs(
        act = zabaputil_cl_util_util_context=>lang_sap_to_iso( `e` )
        exp = `en` ).
    cl_abap_unit_assert=>assert_differs(
        act = zabaputil_cl_util_util_context=>lang_sap_to_iso( `c` )
        exp = `cs` ).
  ENDMETHOD.

  METHOD lang_iso_to_sap_english.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>lang_iso_to_sap( `en` )
        exp = `E` ).
  ENDMETHOD.

  METHOD lang_iso_to_sap_uppercase.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>lang_iso_to_sap( `DE` )
        exp = `D` ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_cur_amounts DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS to_external_zero_decimals     FOR TESTING.
    METHODS to_external_three_decimals    FOR TESTING.
    METHODS to_external_two_decimals      FOR TESTING.
    METHODS to_internal_zero_decimals     FOR TESTING.
    METHODS roundtrip                     FOR TESTING.
    METHODS decimals_not_listed           FOR TESTING.
    METHODS convert_same_currency         FOR TESTING.
    METHODS convert_without_rate          FOR TESTING.

ENDCLASS.

CLASS ltcl_cur_amounts IMPLEMENTATION.

  METHOD convert_same_currency.
    " the same currency is no conversion - no rate is read, the amount stays
    DATA lv_val TYPE decfloat34.
    DATA lv_act TYPE decfloat34.
    lv_val = `12.34`.
    lv_act = zabaputil_cl_util_util_context=>currency_convert( val           = lv_val
                                                          currency_from = `EUR`
                                                          currency_to   = ` eur` ).
    cl_abap_unit_assert=>assert_equals( exp = lv_val
                                        act = lv_act ).
  ENDMETHOD.

  METHOD convert_without_rate.
    " no rate - here: no TCURR and no function module, as in the transpiled
    " runtime - raises instead of answering 0
    DATA lv_act    TYPE decfloat34.
    DATA lv_raised TYPE abap_bool.
    TRY.
        lv_act = zabaputil_cl_util_util_context=>currency_convert( val           = 1
                                                              currency_from = `XYZ`
                                                              currency_to   = `EUR` ).
      CATCH zabaputil_cx_util_util_error.
        lv_raised = abap_true.
    ENDTRY.
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = lv_raised ).
    cl_abap_unit_assert=>assert_initial( lv_act ).
  ENDMETHOD.

  METHOD decimals_not_listed.
    " what the system does not list - or no table to read, as in the
    " transpiled runtime: a currency has two, a unit is unknown
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = zabaputil_cl_util_util_context=>currency_get_decimals( `XYZ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = zabaputil_cl_util_util_context=>currency_get_decimals( `` ) ).
    cl_abap_unit_assert=>assert_equals( exp = -1
                                        act = zabaputil_cl_util_util_context=>unit_get_decimals( `XYZ` ) ).
  ENDMETHOD.

  METHOD to_external_zero_decimals.
    " JPY-style currency: stored 123.45 means 12345
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>cur_amount_to_external( val      = CONV decfloat34( '123.45' )
                                                                 decimals = 0 )
        exp = CONV decfloat34( 12345 ) ).
  ENDMETHOD.

  METHOD to_external_three_decimals.
    " BHD-style currency: stored 123.45 means 12.345
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>cur_amount_to_external( val      = CONV decfloat34( '123.45' )
                                                                 decimals = 3 )
        exp = CONV decfloat34( '12.345' ) ).
  ENDMETHOD.

  METHOD to_external_two_decimals.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>cur_amount_to_external( val      = CONV decfloat34( '123.45' )
                                                                 decimals = 2 )
        exp = CONV decfloat34( '123.45' ) ).
  ENDMETHOD.

  METHOD to_internal_zero_decimals.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>cur_amount_to_internal( val      = CONV decfloat34( 12345 )
                                                                 decimals = 0 )
        exp = CONV decfloat34( '123.45' ) ).
  ENDMETHOD.

  METHOD roundtrip.
    DATA(lv_val) = CONV decfloat34( '987.65' ).
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>cur_amount_to_internal(
                  val      = zabaputil_cl_util_util_context=>cur_amount_to_external( val      = lv_val
                                                                                decimals = 3 )
                  decimals = 3 )
        exp = lv_val ).
  ENDMETHOD.

ENDCLASS.

"! Local exception used by the error_* tests below - a class-specific
"! attribute is exactly what error_get_attributes has to surface.
CLASS lcx_sync_test DEFINITION INHERITING FROM cx_static_check FINAL.

  PUBLIC SECTION.

    DATA mv_detail TYPE string.
    DATA mv_empty  TYPE string ##NEEDED.
    DATA mt_tab    TYPE string_table ##NEEDED.

    METHODS constructor
      IMPORTING
        detail TYPE string OPTIONAL.

ENDCLASS.

CLASS lcx_sync_test IMPLEMENTATION.

  METHOD constructor.
    super->constructor( ).
    mv_detail = detail.
  ENDMETHOD.

ENDCLASS.

"! An exception whose text comes from get_text( ) and that has public
"! attributes named like message parts - filled or not.
CLASS lcx_sync_msg DEFINITION INHERITING FROM cx_static_check FINAL.

  PUBLIC SECTION.

    DATA text TYPE string.
    DATA type TYPE string.

    METHODS if_message~get_text REDEFINITION.

ENDCLASS.

CLASS lcx_sync_msg IMPLEMENTATION.

  METHOD if_message~get_text.
    result = `the text of get_text`.
  ENDMETHOD.

ENDCLASS.

"! An exception class with public CONSTANTS named like message parts.
CLASS lcx_sync_const DEFINITION INHERITING FROM cx_static_check FINAL.

  PUBLIC SECTION.

    CONSTANTS type TYPE string VALUE `BAPI`.
    CONSTANTS text TYPE string VALUE `a constant`.

    METHODS if_message~get_text REDEFINITION.

ENDCLASS.

CLASS lcx_sync_const IMPLEMENTATION.

  METHOD if_message~get_text.
    result = `the text of get_text`.
  ENDMETHOD.

ENDCLASS.

"! ================================================================
"! Methods and fixes synced back from the consumers' context classes
"! ================================================================
CLASS ltcl_sync_back DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " rtti_check_clike / rtti_check_printable
    METHODS clike_string                   FOR TESTING.
    METHODS clike_date_time_num            FOR TESTING.
    METHODS clike_int_is_false             FOR TESTING.
    METHODS printable_elementary           FOR TESTING.
    METHODS printable_complex_is_false     FOR TESTING.
    METHODS printable_xstring              FOR TESTING.

    " rtti_check_same_type
    METHODS same_type                      FOR TESTING.

    " msg_get_by_oref_attri
    METHODS msg_cx_empty_attribute         FOR TESTING.
    METHODS msg_cx_constant                FOR TESTING.

    " class_constructor
    METHODS constants_are_filled           FOR TESTING.

    " no-CONV-string( ) rewrites - behaviour must be identical
    METHODS attributes_name_is_trimmed     FOR TESTING.
    METHODS attri_by_any_cache_hits        FOR TESTING.
    METHODS date_valid_after_rewrite       FOR TESTING.

    " error_get_source_position / error_get_attributes
    METHODS position_unbound_is_empty      FOR TESTING.
    METHODS position_bound_no_dump         FOR TESTING.
    METHODS attributes_unbound_is_empty    FOR TESTING.
    METHODS attributes_own_attribute       FOR TESTING.
    METHODS attributes_skip_general        FOR TESTING.

    " unassign_* / rtti_get_classname_by_ref guards
    METHODS unassign_data_unbound          FOR TESTING.
    METHODS unassign_object_unbound        FOR TESTING.
    METHODS unassign_data_bound            FOR TESTING.
    METHODS unassign_object_bound          FOR TESTING.
    METHODS unassign_data_dirty_subrc      FOR TESTING.
    METHODS unassign_data_unbound_dirty    FOR TESTING.
    METHODS classname_unbound_is_empty     FOR TESTING.

    " itab_* fixes
    METHODS filter_elementary_line_type    FOR TESTING.
    METHODS struc_skips_complex_components FOR TESTING.

    " filter tokens / url params
    METHODS token_excluding_is_negated     FOR TESTING.
    METHODS token_including_unchanged      FOR TESTING.
    METHODS token_negated_roundtrip        FOR TESTING.
    METHODS url_lower_case_encoded_equals  FOR TESTING.
    METHODS url_startup_params_first       FOR TESTING.
    METHODS url_startup_encoded_value      FOR TESTING.
    METHODS url_encoded_value_survives     FOR TESTING.
    METHODS url_second_question_is_value   FOR TESTING.
    METHODS url_startup_with_siblings      FOR TESTING.
    METHODS url_full_url_with_path         FOR TESTING.

    " msg_get_rap_row - `%CID` / `%MSG` / `%FAIL` are no legal component
    " names in a locally declared type, so the row is built through RTTI.
    " fail = -1 leaves the %FAIL cause out of the row entirely
    METHODS build_rap_row
      IMPORTING
        cid           TYPE string
        msg           TYPE string
        fail          TYPE i
      RETURNING
        VALUE(result) TYPE REF TO data.

    METHODS rap_row_msg_carries_meta       FOR TESTING.
    METHODS rap_row_fail_carries_meta      FOR TESTING.
    METHODS rap_row_quiet_row_is_empty     FOR TESTING.

    " ui5_msg_box_format
    METHODS msg_box_empty_is_skipped       FOR TESTING.
    METHODS msg_box_single_message         FOR TESTING.
    METHODS msg_box_several_messages       FOR TESTING.

ENDCLASS.

CLASS ltcl_sync_back IMPLEMENTATION.

  METHOD clike_string.
    DATA lv_str TYPE string.
    DATA lv_char TYPE c LENGTH 4.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_clike( lv_str ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_clike( lv_char ) ).
  ENDMETHOD.

  METHOD clike_date_time_num.
    " N/D/T are character-like - they used to be reported as non-clike, so a
    " date handed to msg_get_t was silently dropped instead of rendered
    DATA lv_date TYPE d.
    DATA lv_time TYPE t.
    DATA lv_num  TYPE n LENGTH 4.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_clike( lv_date ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_clike( lv_time ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_clike( lv_num ) ).
  ENDMETHOD.

  METHOD clike_int_is_false.
    DATA lv_int TYPE i.
    DATA lt_tab TYPE string_table.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_clike( lv_int ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_clike( lt_tab ) ).
  ENDMETHOD.

  METHOD printable_elementary.
    DATA lv_int  TYPE i.
    DATA lv_pack TYPE p LENGTH 8 DECIMALS 2.
    DATA lv_str  TYPE string.
    DATA lv_date TYPE d.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_printable( lv_int ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_printable( lv_pack ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_printable( lv_str ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_printable( lv_date ) ).
  ENDMETHOD.

  METHOD printable_complex_is_false.
    " these are the ones a generic |{ val }| would dump on
    DATA lt_tab TYPE string_table.
    DATA ls_struc TYPE ltcl_test_app=>ty_row.
    DATA lo_obj TYPE REF TO ltcl_test_app.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_printable( lt_tab ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_printable( ls_struc ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_printable( lo_obj ) ).
  ENDMETHOD.

  METHOD printable_xstring.
    " both byte-like kinds render as their hex digits: an xstring handed to
    " the exception class as its text was UNKNOWN_ERROR, a fixed-length x
    " beside it was not
    DATA lv_xstring TYPE xstring.
    DATA lv_hex     TYPE x LENGTH 2.
    lv_xstring = `0AFF`.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_printable( lv_xstring ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_printable( lv_hex ) ).
  ENDMETHOD.

  METHOD same_type.
    DATA lr_int    TYPE REF TO data.
    DATA lr_int2   TYPE REF TO data.
    DATA lr_string TYPE REF TO data.
    DATA lr_tab    TYPE REF TO data.
    DATA lr_none   TYPE REF TO data.

    CREATE DATA lr_int TYPE i.
    CREATE DATA lr_int2 TYPE i.
    CREATE DATA lr_string TYPE string.
    CREATE DATA lr_tab TYPE string_table.

    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>rtti_check_same_type( a = lr_int
                                                              b = lr_int2 ) ).
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>rtti_check_same_type( a = lr_int
                                                              b = lr_string ) ).
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>rtti_check_same_type( a = lr_tab
                                                              b = lr_string ) ).
    " a reference that is not bound has no type to be the same
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>rtti_check_same_type( a = lr_int
                                                              b = lr_none ) ).
  ENDMETHOD.

  METHOD msg_cx_constant.
    " a constant of the class is no part of the message
    DATA(lt_msg) = zabaputil_cl_util_util_context=>msg_get_t( NEW lcx_sync_const( ) ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_msg ) ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = lt_msg[ 1 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `the text of get_text`
                                        act = lt_msg[ 1 ]-text ).
    cl_abap_unit_assert=>assert_differs( exp = lcx_sync_const=>type
                                         act = lt_msg[ 1 ]-type ).
    cl_abap_unit_assert=>assert_differs( exp = lcx_sync_const=>text
                                         act = lt_msg[ 1 ]-text ).
  ENDMETHOD.

  METHOD msg_cx_empty_attribute.
    " TEXT and TYPE are public attributes the class does not fill: the
    " message keeps what the exception itself says - it was an entry with
    " neither a text nor a type, a message box with nothing in it
    DATA(lx) = NEW lcx_sync_msg( ).
    DATA(lt_msg) = zabaputil_cl_util_util_context=>msg_get_t( lx ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_msg ) ).
    cl_abap_unit_assert=>assert_equals( exp = `the text of get_text`
                                        act = lt_msg[ 1 ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = lt_msg[ 1 ]-type ).

    " an attribute that IS filled still says it over the exception's own
    lx->text = `the attribute's text`.
    lx->type = `W`.
    lt_msg = zabaputil_cl_util_util_context=>msg_get_t( lx ).

    cl_abap_unit_assert=>assert_equals( exp = `the attribute's text`
                                        act = lt_msg[ 1 ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = `W`
                                        act = lt_msg[ 1 ]-type ).
  ENDMETHOD.

  METHOD constants_are_filled.
    " every environment-abstracted constant the class publishes is set by
    " class_constructor and carries the value of the SAP standard class
    " behind it - a consumer branching on a stored type_kind reads these
    " instead of cl_abap_typedescr directly
    cl_abap_unit_assert=>assert_equals( act = zabaputil_cl_util_util_context=>cv_typedescr_typekind_date
                                        exp = cl_abap_typedescr=>typekind_date ).
    cl_abap_unit_assert=>assert_equals( act = zabaputil_cl_util_util_context=>cv_typedescr_typekind_time
                                        exp = cl_abap_typedescr=>typekind_time ).
    cl_abap_unit_assert=>assert_equals( act = zabaputil_cl_util_util_context=>cv_typedescr_typekind_packed
                                        exp = cl_abap_typedescr=>typekind_packed ).
    cl_abap_unit_assert=>assert_equals( act = zabaputil_cl_util_util_context=>cv_typedescr_kind_elem
                                        exp = cl_abap_typedescr=>kind_elem ).

    " the ones that were already there stay filled - cv_char_util_charsize
    " in particular has callers here that abap2UI5's trimmed copy has not,
    " so it must not follow the downstream class_constructor into removal
    cl_abap_unit_assert=>assert_equals( act = zabaputil_cl_util_util_context=>cv_char_util_charsize
                                        exp = cl_abap_char_utilities=>charsize ).
    cl_abap_unit_assert=>assert_equals( act = zabaputil_cl_util_util_context=>cv_typedescr_kind_struct
                                        exp = cl_abap_typedescr=>kind_struct ).
    cl_abap_unit_assert=>assert_equals( act = zabaputil_cl_util_util_context=>cv_objectdescr_public
                                        exp = cl_abap_objectdescr=>public ).
  ENDMETHOD.

  METHOD attributes_name_is_trimmed.
    " the RTTI name is a CHAR field; the plain assignment into a string
    " drops its trailing blanks, exactly as CONV string( ) did - the name
    " is used both as the lookup key and in ASSIGN val->(lv_name), so a
    " padded name would find no attribute at all
    DATA(lx) = NEW lcx_sync_test( `the_detail` ).
    DATA(lt_attri) = zabaputil_cl_util_util_context=>error_get_attributes( lx ).

    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_attri[ n = `MV_DETAIL` ] ) ) ).
    LOOP AT lt_attri REFERENCE INTO DATA(lr_attri).
      cl_abap_unit_assert=>assert_equals( act = strlen( lr_attri->n )
                                          exp = strlen( condense( lr_attri->n ) ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD attri_by_any_cache_hits.
    " the cache key is the descriptor's absolute_name, now assigned instead
    " of CONV string( ) - a second call over the same type must still hit
    " the entry the first one wrote, not build a second one
    TYPES: BEGIN OF ty_cached,
             alpha TYPE string,
             beta  TYPE i,
           END OF ty_cached.
    DATA ls_val TYPE ty_cached ##NEEDED.

    DATA(lt_first)  = zabaputil_cl_util_util_context=>rtti_get_t_attri_by_any( ls_val ).
    DATA(lt_second) = zabaputil_cl_util_util_context=>rtti_get_t_attri_by_any( ls_val ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_first )
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_second
                                        exp = lt_first ).
  ENDMETHOD.

  METHOD date_valid_after_rewrite.
    " the same shape outside the vendored surface: the rendered date is
    " compared against `00000000`, so the assignment has to produce the
    " eight-character form the CONV produced
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_date_valid( `2024-03-15` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_date_valid( `0000-00-00` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_date_valid( `not-a-date` ) ).
  ENDMETHOD.

  METHOD position_unbound_is_empty.
    DATA lx TYPE REF TO cx_root.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>error_get_source_position( lx ) ).
  ENDMETHOD.

  METHOD position_bound_no_dump.
    " the contract is "never let the diagnostic be the reason a caller fails"
    " - the content depends on the runtime (empty on the transpiler), that it
    " returns at all is what is asserted here
    TRY.
        RAISE EXCEPTION TYPE lcx_sync_test.
      CATCH lcx_sync_test INTO DATA(lx).
        DATA(lv_position) = zabaputil_cl_util_util_context=>error_get_source_position( lx ).
        cl_abap_unit_assert=>assert_equals( act = zabaputil_cl_util_util_context=>rtti_check_clike( lv_position )
                                            exp = abap_true ).
    ENDTRY.
  ENDMETHOD.

  METHOD attributes_unbound_is_empty.
    DATA lx TYPE REF TO cx_root.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>error_get_attributes( lx ) ).
  ENDMETHOD.

  METHOD attributes_own_attribute.
    DATA(lx) = NEW lcx_sync_test( `the_detail` ).
    DATA(lt_attri) = zabaputil_cl_util_util_context=>error_get_attributes( lx ).
    cl_abap_unit_assert=>assert_equals( act = lt_attri[ n = `MV_DETAIL` ]-v
                                        exp = `the_detail` ).
  ENDMETHOD.

  METHOD attributes_skip_general.
    DATA(lx) = NEW lcx_sync_test( `the_detail` ).
    DATA(lt_attri) = zabaputil_cl_util_util_context=>error_get_attributes( lx ).
    " rendered by the caller or without information value
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_attri[ n = `PREVIOUS` ] ) ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_attri[ n = `TEXTID` ] ) ) ).
    " initial and non-printable attributes carry nothing to show
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_attri[ n = `MV_EMPTY` ] ) ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_attri[ n = `MT_TAB` ] ) ) ).
  ENDMETHOD.

  METHOD unassign_data_unbound.
    DATA lr_data TYPE REF TO data.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>unassign_data( lr_data ) ).
  ENDMETHOD.

  METHOD unassign_object_unbound.
    DATA lr_data TYPE REF TO data.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>unassign_object( lr_data ) ).
  ENDMETHOD.

  METHOD unassign_data_bound.
    DATA lv_str   TYPE string VALUE `payload`.
    DATA lr_inner TYPE REF TO data.
    DATA lr_outer TYPE REF TO data.
    FIELD-SYMBOLS <val> TYPE any.

    lr_inner = REF #( lv_str ).
    lr_outer = REF #( lr_inner ).

    DATA(lr_act) = zabaputil_cl_util_util_context=>unassign_data( lr_outer ).
    cl_abap_unit_assert=>assert_bound( lr_act ).
    ASSIGN lr_act->* TO <val>.
    cl_abap_unit_assert=>assert_equals( act = <val>
                                        exp = `payload` ).
  ENDMETHOD.

  METHOD unassign_object_bound.
    DATA lo_inner TYPE REF TO object.
    DATA lr_outer TYPE REF TO data.

    lo_inner = NEW ltcl_test_app( ).
    lr_outer = REF #( lo_inner ).

    cl_abap_unit_assert=>assert_equals( act = zabaputil_cl_util_util_context=>unassign_object( lr_outer )
                                        exp = lo_inner ).
  ENDMETHOD.

  METHOD unassign_data_dirty_subrc.
    " the guard is the field symbol, not sy-subrc: ASSIGN ref->* of an
    " unbound reference leaves sy-subrc untouched on some runtimes, so a
    " value left over from an earlier statement must not decide the answer.
    " Here a stale 4 must not suppress a perfectly good dereference
    DATA lv_str   TYPE string VALUE `payload`.
    DATA lr_inner TYPE REF TO data.
    DATA lr_outer TYPE REF TO data.
    DATA lt_empty TYPE string_table.

    lr_inner = REF #( lv_str ).
    lr_outer = REF #( lr_inner ).

    ASSIGN lt_empty[ 1 ] TO FIELD-SYMBOL(<lv_none>).
    IF <lv_none> IS ASSIGNED.
      cl_abap_unit_assert=>fail( `lt_empty[ 1 ] must not be assigned` ).
    ENDIF.

    cl_abap_unit_assert=>assert_bound( zabaputil_cl_util_util_context=>unassign_data( lr_outer ) ).
  ENDMETHOD.

  METHOD unassign_data_unbound_dirty.
    " and the other direction: a stale 0 must not let the unassigned field
    " symbol through into `result = <unassign>`
    DATA lr_data  TYPE REF TO data.
    DATA lt_one   TYPE string_table.

    INSERT `x` INTO TABLE lt_one.
    ASSIGN lt_one[ 1 ] TO FIELD-SYMBOL(<lv_one>).
    IF <lv_one> IS NOT ASSIGNED.
      cl_abap_unit_assert=>fail( `lt_one[ 1 ] must be assigned` ).
    ENDIF.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>unassign_data( lr_data ) ).
  ENDMETHOD.

  METHOD classname_unbound_is_empty.
    DATA lo_obj TYPE REF TO object.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_classname_by_ref( lo_obj ) ).
  ENDMETHOD.

  METHOD filter_elementary_line_type.
    " a table without components used to lose every row, because the failing
    " ASSIGN COMPONENT 1 was read as "no more fields, nothing matched"
    DATA(lt_tab) = VALUE string_table( ( `alpha` ) ( `beta` ) ( `gamma` ) ).
    zabaputil_cl_util_util_context=>itab_filter_by_val( EXPORTING val = `et`
                                                   CHANGING  tab = lt_tab ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_tab )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_tab[ 1 ]
                                        exp = `beta` ).
  ENDMETHOD.

  METHOD struc_skips_complex_components.
    " only the elementary components survive - a nested structure or a
    " reference would raise an unhandled move error on the value assignment
    DATA:
      BEGIN OF ls_struc,
        name   TYPE string,
        tab    TYPE string_table,
        nested TYPE ltcl_test_app=>ty_row,
        ref    TYPE REF TO data,
        obj    TYPE REF TO object,
      END OF ls_struc.

    ls_struc-name = `the_name`.
    DATA(lt_result) = zabaputil_cl_util_util_context=>itab_get_by_struc( ls_struc ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_result )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_result[ 1 ]-n
                                        exp = `NAME` ).
    cl_abap_unit_assert=>assert_equals( act = lt_result[ 1 ]-v
                                        exp = `the_name` ).
  ENDMETHOD.

  METHOD token_excluding_is_negated.
    DATA(lt_range) = VALUE zabaputil_cl_util_util_context=>ty_t_range(
                             ( sign = `E` option = `EQ` low = `4711` ) ).
    DATA(lt_token) = zabaputil_cl_util_util_context=>filter_get_token_t_by_range_t( lt_range ).
    cl_abap_unit_assert=>assert_equals( act = lt_token[ 1 ]-text
                                        exp = `!(=4711)` ).
  ENDMETHOD.

  METHOD token_negated_roundtrip.
    " every negated token comes back as the range it was rendered from (or
    " its equivalent: I NE x is E EQ x)
    DATA(lt_range) = VALUE zabaputil_cl_util_util_context=>ty_t_range(
                             ( sign = `E` option = `EQ` low = `4711` )
                             ( sign = `I` option = `NE` low = `4711` )
                             ( sign = `I` option = `NB` low = `1` high = `9` )
                             ( sign = `I` option = `NP` low = `ab*` )
                             ( sign = `E` option = `NE` low = `5` ) ).
    DATA(lt_token) = zabaputil_cl_util_util_context=>filter_get_token_t_by_range_t( lt_range ).
    DATA(lt_back) = zabaputil_cl_util_util_context=>filter_get_range_t_by_token_t( lt_token ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE zabaputil_cl_util_util_context=>ty_s_range( sign = `E` option = `EQ` low = `4711` )
                                        act = lt_back[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabaputil_cl_util_util_context=>ty_s_range( sign = `E` option = `EQ` low = `4711` )
                                        act = lt_back[ 2 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabaputil_cl_util_util_context=>ty_s_range( sign = `E` option = `BT` low = `1` high = `9` )
                                        act = lt_back[ 3 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabaputil_cl_util_util_context=>ty_s_range( sign = `E` option = `CP` low = `ab*` )
                                        act = lt_back[ 4 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabaputil_cl_util_util_context=>ty_s_range( sign = `I` option = `EQ` low = `5` )
                                        act = lt_back[ 5 ] ).
  ENDMETHOD.

  METHOD token_including_unchanged.
    DATA(lt_range) = VALUE zabaputil_cl_util_util_context=>ty_t_range(
                             ( sign = `I` option = `EQ` low = `4711` ) ).
    DATA(lt_token) = zabaputil_cl_util_util_context=>filter_get_token_t_by_range_t( lt_range ).
    cl_abap_unit_assert=>assert_equals( act = lt_token[ 1 ]-text
                                        exp = `=4711` ).
  ENDMETHOD.

  METHOD url_lower_case_encoded_equals.
    " RFC 3986 allows lowercase hex digits in percent-encodings, so the
    " packed value decodes %3d the same way as %3D
    DATA(lt_param) = zabaputil_cl_util_util_context=>url_param_get_tab( `?sap-startup-params=name%3dvalue` ).
    cl_abap_unit_assert=>assert_equals( act = lt_param[ n = `name` ]-v
                                        exp = `value` ).
  ENDMETHOD.

  METHOD url_startup_encoded_value.
    " a value that was percent-encoded before the launchpad packed it comes
    " out as a query string carries it - one level is the wrapper's
    DATA(lt_param) = zabaputil_cl_util_util_context=>url_param_get_tab(
                         `?sap-startup-params=app_start%3D%252FNS%252FCL_X%26a%3Dx%2526y%253Dz` ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_param ) ).
    cl_abap_unit_assert=>assert_equals( exp = `%2FNS%2FCL_X`
                                        act = lt_param[ n = `app_start` ]-v ).
    cl_abap_unit_assert=>assert_equals( exp = `x%26y%3Dz`
                                        act = lt_param[ n = `a` ]-v ).
  ENDMETHOD.

  METHOD url_startup_params_first.
    " sap-startup-params as the first/only parameter has no leading & to
    " match on - the wrapper used to stay in the parameter name
    DATA(lt_param) = zabaputil_cl_util_util_context=>url_param_get_tab( `?sap-startup-params=name%3Dvalue` ).
    cl_abap_unit_assert=>assert_equals( act = lt_param[ n = `name` ]-v
                                        exp = `value` ).
  ENDMETHOD.

  METHOD url_encoded_value_survives.
    " decoding the WHOLE query first tore every legitimately encoded `&`
    " apart: `a=x%26y` became the two parameters a=x and y= , and
    " url_param_create_url wrote the damage back into every generated link.
    " Only the sap-startup-params value is decoded now
    DATA(lt_param) = zabaputil_cl_util_util_context=>url_param_get_tab( `?a=x%26y&b=2` ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_param )
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_param[ n = `a` ]-v
                                        exp = `x%26y` ).
    cl_abap_unit_assert=>assert_equals( act = lt_param[ n = `b` ]-v
                                        exp = `2` ).
  ENDMETHOD.

  METHOD url_second_question_is_value.
    " the cut is at the FIRST `?` only - a later one is a legal, unencoded
    " character of a value, and cutting there dropped every parameter
    " before it
    DATA(lt_param) = zabaputil_cl_util_util_context=>url_param_get_tab( `?app_start=zcl_x&title=why?` ).
    cl_abap_unit_assert=>assert_equals( act = lt_param[ n = `app_start` ]-v
                                        exp = `zcl_x` ).
    cl_abap_unit_assert=>assert_equals( act = lt_param[ n = `title` ]-v
                                        exp = `why?` ).
  ENDMETHOD.

  METHOD url_startup_with_siblings.
    " the packed value is unwrapped in place: what stood next to
    " sap-startup-params in the query stays a parameter of its own
    DATA(lt_param) = zabaputil_cl_util_util_context=>url_param_get_tab(
                         `?sap-ui-tech=x&sap-startup-params=name%3Dvalue%26other%3D2&sap-lang=EN` ).
    cl_abap_unit_assert=>assert_equals( act = lt_param[ n = `name` ]-v
                                        exp = `value` ).
    cl_abap_unit_assert=>assert_equals( act = lt_param[ n = `other` ]-v
                                        exp = `2` ).
    cl_abap_unit_assert=>assert_equals( act = lt_param[ n = `sap-lang` ]-v
                                        exp = `EN` ).
  ENDMETHOD.

  METHOD url_full_url_with_path.
    " a full URL, not just a query string - the path in front of the first
    " `?` is not a parameter
    DATA(lt_param) = zabaputil_cl_util_util_context=>url_param_get_tab(
                         `https://host/sap/bc/z2ui5?app_start=zcl_x&b=2` ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_param )
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_param[ n = `app_start` ]-v
                                        exp = `zcl_x` ).
  ENDMETHOD.

  METHOD build_rap_row.

    DATA lt_comp TYPE cl_abap_structdescr=>component_table.
    DATA lo_struct TYPE REF TO cl_abap_structdescr.
    FIELD-SYMBOLS <row>  TYPE any.
    FIELD-SYMBOLS <comp> TYPE any.

    DATA(lo_string) = cl_abap_elemdescr=>get_string( ).

    INSERT VALUE #( name = `%CID`
                    type = lo_string ) INTO TABLE lt_comp.
    INSERT VALUE #( name = `%MSG`
                    type = lo_string ) INTO TABLE lt_comp.
    IF fail >= 0.
      INSERT VALUE #( name = `%FAIL`
                      type = cl_abap_structdescr=>create(
                                 VALUE #( ( name = `CAUSE`
                                            type = cl_abap_elemdescr=>get_i( ) ) ) ) ) INTO TABLE lt_comp.
    ENDIF.

    " the handle in a variable: TYPE HANDLE takes no functional method call
    lo_struct = cl_abap_structdescr=>create( lt_comp ).
    CREATE DATA result TYPE HANDLE lo_struct.
    ASSIGN result->* TO <row>.

    ASSIGN COMPONENT `%CID` OF STRUCTURE <row> TO <comp>.
    <comp> = cid.

    ASSIGN COMPONENT `%MSG` OF STRUCTURE <row> TO <comp>.
    <comp> = msg.

    IF fail >= 0.
      ASSIGN COMPONENT `%FAIL-CAUSE` OF STRUCTURE <row> TO <comp>.
      <comp> = fail.
    ENDIF.

  ENDMETHOD.

  METHOD rap_row_msg_carries_meta.
    " the meta block is built lazily now - a row that DOES carry a message
    " must still get it. The row is built through RTTI: `%CID` is no legal
    " component name in a locally declared type
    DATA(lr_row) = build_rap_row( cid  = `CID_1`
                                  msg  = `the_message`
                                  fail = -1 ).
    FIELD-SYMBOLS <row> TYPE any.
    ASSIGN lr_row->* TO <row>.

    DATA(lt_msg) = zabaputil_cl_util_util_context=>msg_get_t( <row> ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_msg )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_msg[ 1 ]-t_meta[ n = `cid` ]-v
                                        exp = `CID_1` ).
  ENDMETHOD.

  METHOD rap_row_fail_carries_meta.
    " the %FAIL branch is reached without the %MSG branch having built the
    " block - it has to build it itself, or the meta silently went missing
    " on exactly the rows that failed
    DATA(lr_row) = build_rap_row( cid  = `CID_2`
                                  msg  = ``
                                  fail = 1 ).
    FIELD-SYMBOLS <row> TYPE any.
    ASSIGN lr_row->* TO <row>.

    DATA(lt_msg) = zabaputil_cl_util_util_context=>msg_get_t( <row> ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_msg )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_msg[ 1 ]-type
                                        exp = `E` ).
    cl_abap_unit_assert=>assert_equals( act = lt_msg[ 1 ]-t_meta[ n = `cid` ]-v
                                        exp = `CID_2` ).
  ENDMETHOD.

  METHOD rap_row_quiet_row_is_empty.
    " the common row: neither a filled %MSG nor a %FAIL. Nothing is
    " reported and - the point of the change - no meta block is built
    DATA(lr_row) = build_rap_row( cid  = `CID_3`
                                  msg  = ``
                                  fail = -1 ).
    FIELD-SYMBOLS <row> TYPE any.
    ASSIGN lr_row->* TO <row>.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>msg_get_t( <row> ) ).
  ENDMETHOD.

  METHOD msg_box_empty_is_skipped.
    DATA lv_empty TYPE string.
    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_msg_box_format( lv_empty ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-skip
                                        exp = abap_true ).
    cl_abap_unit_assert=>assert_initial( ls_box-text ).
  ENDMETHOD.

  METHOD msg_box_single_message.
    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_msg_box_format( `the_message` ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-skip
                                        exp = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-text
                                        exp = `the_message` ).
    " title and type come from the message type, both are always filled
    cl_abap_unit_assert=>assert_not_initial( ls_box-title ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-type
                                        exp = to_lower( ls_box-title ) ).
    cl_abap_unit_assert=>assert_initial( ls_box-details ).
  ENDMETHOD.

  METHOD msg_box_several_messages.
    DATA(lt_msg) = VALUE zabaputil_cl_util_util_context=>ty_t_msg( ( type = `E` text = `first` )
                                                              ( type = `E` text = `second` ) ).
    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_msg_box_format( lt_msg ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-skip
                                        exp = abap_false ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-text
                                         exp = `*2*` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-details
                                         exp = `*<li>first</li>*<li>second</li>*` ).
    " type/title of the box come from the FIRST message, not from the last
    cl_abap_unit_assert=>assert_not_initial( ls_box-title ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-type
                                        exp = to_lower( ls_box-title ) ).
  ENDMETHOD.

ENDCLASS.

"! ================================================================
"! ui5_data_box_format - everything a box can be built from that is
"! not a message, plus rtti_check_table_standard
"! ================================================================
CLASS ltcl_data_box DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_s_node,
        name TYPE string,
        next TYPE REF TO data,
      END OF ty_s_node.

  PRIVATE SECTION.

    " elementary values
    METHODS char_is_its_own_text        FOR TESTING.
    METHODS char_empty_is_not_skipped   FOR TESTING.
    METHODS char_markup_moves_to_detail FOR TESTING.
    METHODS number_is_trimmed           FOR TESTING.
    METHODS date_renders                FOR TESTING.

    " complex values
    METHODS empty_table_is_skipped      FOR TESTING.
    METHODS empty_struct_is_skipped     FOR TESTING.
    METHODS table_headline_and_list     FOR TESTING.
    METHODS table_one_entry_is_singular FOR TESTING.
    METHODS table_row_cap_is_announced  FOR TESTING.
    METHODS struct_headline_and_fields  FOR TESTING.
    METHODS object_headline_and_attris  FOR TESTING.
    METHODS exception_renders_its_text  FOR TESTING.
    METHODS dref_renders_the_target     FOR TESTING.
    METHODS cycle_stops_at_depth        FOR TESTING.

    " escaping and the text cap
    METHODS values_are_escaped          FOR TESTING.
    METHODS plain_text_is_capped        FOR TESTING.

    " the hand-over from ui5_msg_box_format
    METHODS non_message_struct_skips    FOR TESTING.

    " rtti_check_table_standard
    METHODS table_standard_true         FOR TESTING.
    METHODS table_sorted_false          FOR TESTING.
    METHODS table_hashed_false          FOR TESTING.
    METHODS table_non_table_false       FOR TESTING.

ENDCLASS.

CLASS ltcl_data_box IMPLEMENTATION.

  METHOD char_is_its_own_text.
    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( `plain text` ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-skip
                                        exp = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-text
                                        exp = `plain text` ).
    cl_abap_unit_assert=>assert_initial( ls_box-details ).
  ENDMETHOD.

  METHOD char_empty_is_not_skipped.
    " an empty character value is the shape a plain text box has always
    " had, and is not this method's to turn into silence
    DATA lv_empty TYPE string.
    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( lv_empty ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-skip
                                        exp = abap_false ).
    cl_abap_unit_assert=>assert_initial( ls_box-text ).
  ENDMETHOD.

  METHOD char_markup_moves_to_detail.
    " markup in the box text would be shown as the tags it is written with,
    " so it goes into the details and the plain text behind it stays the
    " headline
    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( `<b>bold</b> and <i>italic</i>` ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-details
                                        exp = `<b>bold</b> and <i>italic</i>` ).
    cl_abap_unit_assert=>assert_false( xsdbool( ls_box-text CS `<b>` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( ls_box-text CS `bold` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( ls_box-text CS `italic` ) ).
  ENDMETHOD.

  METHOD number_is_trimmed.
    " a number reaches a character target right-aligned in the length its
    " type needs - ` 42` is not what the value says
    DATA lv_int TYPE i VALUE 42.
    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( lv_int ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-text
                                        exp = `42` ).
    cl_abap_unit_assert=>assert_initial( ls_box-details ).
  ENDMETHOD.

  METHOD date_renders.
    DATA lv_date TYPE d VALUE '20260904'.
    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( lv_date ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-text
                                        exp = `20260904` ).
  ENDMETHOD.

  METHOD empty_table_is_skipped.
    " a caller that hands over the result table of a call it just made
    " expects no box when the call returned nothing
    DATA lt_empty TYPE string_table.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>ui5_data_box_format( lt_empty )-skip
        exp = abap_true ).
  ENDMETHOD.

  METHOD empty_struct_is_skipped.
    TYPES: BEGIN OF ty_s,
             alpha TYPE string,
             beta  TYPE i,
           END OF ty_s.
    DATA ls_empty TYPE ty_s.
    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>ui5_data_box_format( ls_empty )-skip
        exp = abap_true ).
  ENDMETHOD.

  METHOD table_headline_and_list.
    DATA lt_tab TYPE string_table.

    INSERT `first` INTO TABLE lt_tab.
    INSERT `second` INTO TABLE lt_tab.

    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( lt_tab ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-skip
                                        exp = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-text
                                        exp = `Table with 2 entries` ).
    " rows are an ORDERED list - the position of a row is information
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-details
                                         exp = `<ol>*<li>first</li>*<li>second</li>*</ol>` ).
  ENDMETHOD.

  METHOD table_one_entry_is_singular.
    DATA lt_tab TYPE string_table.

    INSERT `only` INTO TABLE lt_tab.

    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>ui5_data_box_format( lt_tab )-text
        exp = `Table with 1 entry` ).
  ENDMETHOD.

  METHOD table_row_cap_is_announced.
    " the cap is announced in the output rather than applied silently -
    " a truncated dump that does not say so is a wrong dump
    DATA lt_tab TYPE string_table.
    DATA lv_no  TYPE i.

    DO 120 TIMES.
      lv_no = lv_no + 1.
      INSERT |row{ lv_no }| INTO TABLE lt_tab.
    ENDDO.

    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( lt_tab ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-text
                                        exp = `Table with 120 entries` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-details
                                         exp = `*20 more entries*` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-details
                                         exp = `*<li>row100</li>*` ).
    cl_abap_unit_assert=>assert_false( xsdbool( ls_box-details CS `<li>row101</li>` ) ).
  ENDMETHOD.

  METHOD struct_headline_and_fields.
    TYPES: BEGIN OF ty_s,
             alpha TYPE string,
             beta  TYPE i,
           END OF ty_s.
    DATA ls_val TYPE ty_s.

    ls_val-alpha = `the_value`.
    ls_val-beta  = 7.

    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( ls_val ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-text
                                        exp = `Structure with 2 fields` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-details
                                         exp = `*<strong>ALPHA</strong>: the_value*` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-details
                                         exp = `*<strong>BETA</strong>: 7*` ).
  ENDMETHOD.

  METHOD object_headline_and_attris.
    DATA(lo_obj) = NEW ltcl_test_app( ).
    lo_obj->mv_val = `instance_state`.

    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( lo_obj ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-text
                                        exp = `Object LTCL_TEST_APP` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-details
                                         exp = `*<strong>MV_VAL</strong>: instance_state*` ).
    " a constant belongs to the type and a class attribute to nobody -
    " neither is this instance's state
    cl_abap_unit_assert=>assert_false( xsdbool( ls_box-details CS `SV_STATUS` ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( ls_box-details CS `SV_VAR` ) ).
  ENDMETHOD.

  METHOD exception_renders_its_text.
    " an exception carries its own text, and that text is the whole story -
    " its attributes are the placeholders already substituted into it
    DATA(lx) = NEW zabaputil_cx_util_util_error( `the_failure` ).

    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( lx ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-text
                                         exp = `Object ZABAPUTIL_CX_UTIL_UTIL_ERROR*` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-details
                                         exp = `*the_failure*` ).
    cl_abap_unit_assert=>assert_false( xsdbool( ls_box-details CS `<strong>MS_ERROR` ) ).
  ENDMETHOD.

  METHOD dref_renders_the_target.
    DATA lv_str  TYPE string VALUE `behind_the_reference`.
    DATA lr_data TYPE REF TO data.

    lr_data = REF #( lv_str ).

    cl_abap_unit_assert=>assert_char_cp(
        act = zabaputil_cl_util_util_context=>ui5_data_box_format( lr_data )-details
        exp = `*behind_the_reference*` ).
  ENDMETHOD.

  METHOD cycle_stops_at_depth.
    " a structure that points at itself: the walk has to stop, and say in
    " the output where it did, instead of running the stack out
    DATA ls_node TYPE ty_s_node.

    ls_node-name = `loop`.
    ls_node-next = REF #( ls_node ).

    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( ls_node ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-details
                                         exp = `*<em>...</em>*` ).
  ENDMETHOD.

  METHOD values_are_escaped.
    " every rendered value goes through the catalogue's own escaping - a
    " value is data, never markup of the report it appears in
    TYPES: BEGIN OF ty_s,
             payload TYPE string,
           END OF ty_s.
    DATA ls_val TYPE ty_s.

    ls_val-payload = `<script>alert("x")</script>`.

    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( ls_val ).
    cl_abap_unit_assert=>assert_false( xsdbool( ls_box-details CS `<script>` ) ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-details
                                         exp = `*&lt;script&gt;*` ).
  ENDMETHOD.

  METHOD plain_text_is_capped.
    " the headline is one line of a box - what does not fit is in the
    " details anyway, and the cut says that it was cut
    DATA lv_markup TYPE string.
    DATA lv_no     TYPE i.

    lv_markup = `<p>`.
    DO 60 TIMES.
      lv_no = lv_no + 1.
      lv_markup = lv_markup && |word{ lv_no } |.
    ENDDO.
    lv_markup = lv_markup && `</p>`.

    DATA(ls_box) = zabaputil_cl_util_util_context=>ui5_data_box_format( lv_markup ).
    cl_abap_unit_assert=>assert_equals( act = ls_box-details
                                        exp = lv_markup ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_box-text
                                         exp = `*...` ).
    cl_abap_unit_assert=>assert_equals( act = strlen( ls_box-text )
                                        exp = 203 ).
  ENDMETHOD.

  METHOD non_message_struct_skips.
    " the hand-over: a structure carrying none of the message components
    " is data, not a message. ui5_msg_box_format says so with `skip`, and
    " that is what lets a caller fall through to ui5_data_box_format
    TYPES: BEGIN OF ty_s,
             alpha TYPE string,
             beta  TYPE i,
           END OF ty_s.
    DATA ls_val TYPE ty_s.

    ls_val-alpha = `not_a_message`.
    ls_val-beta  = 3.

    cl_abap_unit_assert=>assert_equals(
        act = zabaputil_cl_util_util_context=>ui5_msg_box_format( ls_val )-skip
        exp = abap_true ).

    " and the fall-through has something to show
    DATA(ls_data) = zabaputil_cl_util_util_context=>ui5_data_box_format( ls_val ).
    cl_abap_unit_assert=>assert_equals( act = ls_data-skip
                                        exp = abap_false ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_data-details
                                         exp = `*not_a_message*` ).
  ENDMETHOD.

  METHOD table_standard_true.
    DATA lt_tab  TYPE STANDARD TABLE OF string WITH EMPTY KEY.
    DATA lr_data TYPE REF TO data.

    lr_data = REF #( lt_tab ).

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_table_standard( lr_data ) ).
  ENDMETHOD.

  METHOD table_sorted_false.
    DATA lt_tab  TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.
    DATA lr_data TYPE REF TO data.

    lr_data = REF #( lt_tab ).

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_table_standard( lr_data ) ).
  ENDMETHOD.

  METHOD table_hashed_false.
    DATA lt_tab  TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
    DATA lr_data TYPE REF TO data.

    lr_data = REF #( lt_tab ).

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_table_standard( lr_data ) ).
  ENDMETHOD.

  METHOD table_non_table_false.
    " (the unbound reference has no test here: the transpiled
    " describe_by_data_ref throws a raw runtime error the CATCH does not
    " see, where ABAP raises a catchable exception)
    DATA lv_str  TYPE string.
    DATA lr_data TYPE REF TO data.

    lr_data = REF #( lv_str ).

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_table_standard( lr_data ) ).
  ENDMETHOD.

ENDCLASS.


" methods harvested from abap2UI5 (z2ui5_cl_ui5_util_context, 2026-10): the
" generic escape, string, URL and HTTP helpers its core classes carried
CLASS ltcl_sync_core_helpers DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS test_url_origin        FOR TESTING RAISING cx_static_check.
    METHODS test_etag_match_rules  FOR TESTING RAISING cx_static_check.
    METHODS test_escape_json       FOR TESTING RAISING cx_static_check.
    METHODS test_escape_js         FOR TESTING RAISING cx_static_check.
    METHODS test_escape_xml        FOR TESTING RAISING cx_static_check.
    METHODS test_base64_roundtrip  FOR TESTING RAISING cx_static_check.
    METHODS test_truncate          FOR TESTING RAISING cx_static_check.
    METHODS test_filter_chars      FOR TESTING RAISING cx_static_check.
    METHODS test_cut_at            FOR TESTING RAISING cx_static_check.
    METHODS test_url_authority     FOR TESTING RAISING cx_static_check.
    METHODS test_hash_checksum     FOR TESTING RAISING cx_static_check.
    METHODS test_ui5_binding_literal FOR TESTING RAISING cx_static_check.
    METHODS test_ui5_handler_string FOR TESTING RAISING cx_static_check.
    METHODS test_ui5_braces_balanced FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS ltcl_sync_core_helpers IMPLEMENTATION.

  METHOD test_ui5_binding_literal.

    cl_abap_unit_assert=>assert_equals( exp = `a \{/PATH\} \\\\server`
                                        act = zabaputil_cl_util_util_context=>ui5_escape_binding_literal( `a {/PATH} \\server` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `plain`
                                        act = zabaputil_cl_util_util_context=>ui5_escape_binding_literal( `plain` ) ).

  ENDMETHOD.

  METHOD test_ui5_handler_string.

    DATA(lv_raw) = `it's a\b` && zabaputil_cl_util_util_context=>cv_char_util_cr_lf && `c`.
    cl_abap_unit_assert=>assert_equals( exp = `it\'s a\\b\nc`
                                        act = zabaputil_cl_util_util_context=>ui5_escape_handler_string( lv_raw ) ).
    cl_abap_unit_assert=>assert_equals( exp = `EVENT_ID`
                                        act = zabaputil_cl_util_util_context=>ui5_escape_handler_string( `EVENT_ID` ) ).

  ENDMETHOD.

  METHOD test_ui5_braces_balanced.

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>ui5_check_braces_balanced( `{/A}` ) ).
    " a brace inside a string of the expression is text
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>ui5_check_braces_balanced( `{= ${/A} === '}' }` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>ui5_check_braces_balanced( `{0` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>ui5_check_braces_balanced( `}{` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>ui5_check_braces_balanced( `{'a}` ) ).

  ENDMETHOD.

  METHOD test_url_origin.

    cl_abap_unit_assert=>assert_equals( exp = `https://sdk.openui5.org`
                                        act = zabaputil_cl_util_util_context=>url_get_origin(
                                                  `https://sdk.openui5.org/resources/sap-ui-cachebuster/sap-ui-core.js` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `https://cdn.example:8443`
                                        act = zabaputil_cl_util_util_context=>url_get_origin(
                                                  `https://cdn.example:8443/ui5/resources/sap-ui-core.js?x=1` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `http://cdn.example`
                                        act = zabaputil_cl_util_util_context=>url_get_origin( `HTTP://cdn.example?q` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `//cdn.example`
                                        act = zabaputil_cl_util_util_context=>url_get_origin( `//cdn.example/resources/sap-ui-core.js` ) ).
    " the host alone, no path at all
    cl_abap_unit_assert=>assert_equals( exp = `https://cdn.example`
                                        act = zabaputil_cl_util_util_context=>url_get_origin( `https://cdn.example` ) ).
    " relative: the page's own origin, nothing to announce
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>url_get_origin(
                                             `/sap/public/bc/ui5_ui5/1/resources/sap-ui-core.js` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>url_get_origin( `resources/sap-ui-core.js` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>url_get_origin( `` ) ).
    " no host, or userinfo in front of it: nothing rather than a guess
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>url_get_origin( `https:///x.js` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>url_get_origin( `https://u:p@cdn.example/x.js` ) ).

  ENDMETHOD.

  METHOD test_etag_match_rules.

    DATA(lv_tag) = `"1.0-11-22-33"`.

    " exact, weak, listed, any, the Apache suffix - all a match
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = `"1.0-11-22-33"`
        etag          = lv_tag ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = `W/"1.0-11-22-33"`
        etag          = lv_tag ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = `"a" , "1.0-11-22-33" ,"b"`
        etag          = lv_tag ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = `*`
        etag          = lv_tag ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = `"1.0-11-22-33-gzip"`
        etag          = lv_tag ) ).

    " another tag, a tag that merely starts like ours, nothing at all
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = `"1.0-99-99-99"`
        etag          = lv_tag ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = `"1.0-11-22-33-x"`
        etag          = lv_tag ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = ``
        etag          = lv_tag ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = `*`
        etag          = `` ) ).

  ENDMETHOD.

  METHOD test_escape_json.

    DATA(lv_raw) = `a"b\c` && zabaputil_cl_util_util_context=>cv_char_util_horizontal_tab
                   && zabaputil_cl_util_util_context=>cv_char_util_cr_lf && `d`.
    cl_abap_unit_assert=>assert_equals( exp = `a\"b\\c\t\r\nd`
                                        act = zabaputil_cl_util_util_context=>c_escape_json( lv_raw ) ).
    cl_abap_unit_assert=>assert_equals( exp = `plain </b>`
                                        act = zabaputil_cl_util_util_context=>c_escape_json( `plain </b>` ) ).

  ENDMETHOD.

  METHOD test_escape_js.

    " both quotes, the backslash, the line terminators and the end of an
    " inline script - the backslash first, or it would double the others
    DATA(lv_raw) = `a"b'c\d</e` && zabaputil_cl_util_util_context=>cv_char_util_cr_lf && `f`.
    cl_abap_unit_assert=>assert_equals( exp = `a\"b\'c\\d<\/e\r\nf`
                                        act = zabaputil_cl_util_util_context=>c_escape_js( lv_raw ) ).
    cl_abap_unit_assert=>assert_equals( exp = `/sap/bc/z2ui5`
                                        act = zabaputil_cl_util_util_context=>c_escape_js( `/sap/bc/z2ui5` ) ).

  ENDMETHOD.

  METHOD test_escape_xml.

    " the entities, the whitespace as character references, and a form feed
    " (illegal in XML 1.0 even as a reference) dropped
    DATA(lv_ff) = zabaputil_cl_util_util_context=>conv_get_string_by_xstring( CONV xstring( `0C` ) ).
    DATA(lv_raw) = `a&b<c>d"e'f` && zabaputil_cl_util_util_context=>cv_char_util_newline
                   && zabaputil_cl_util_util_context=>cv_char_util_horizontal_tab && lv_ff && `g`.
    cl_abap_unit_assert=>assert_equals( exp = `a&amp;b&lt;c&gt;d&quot;e'f&#xA;&#x9;g`
                                        act = zabaputil_cl_util_util_context=>c_escape_xml( lv_raw ) ).
    cl_abap_unit_assert=>assert_equals( exp = `plain`
                                        act = zabaputil_cl_util_util_context=>c_escape_xml( `plain` ) ).

    " the non-characters U+FFFE and U+FFFF are dropped like a control
    " character - the XMLView parser refuses the document for one of them
    DATA(lv_nonchar) = zabaputil_cl_util_util_context=>conv_get_string_by_xstring( CONV xstring( `EFBFBE` && `EFBFBF` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ab`
                                        act = zabaputil_cl_util_util_context=>c_escape_xml( `a` && lv_nonchar && `b` ) ).

  ENDMETHOD.

  METHOD test_base64_roundtrip.

    DATA lv_empty TYPE xstring.

    DATA(lv_xstr) = zabaputil_cl_util_util_context=>conv_get_xstring_by_string( `Hello` ).
    DATA(lv_b64) = zabaputil_cl_util_util_context=>conv_encode_x_base64( lv_xstr ).

    cl_abap_unit_assert=>assert_equals( exp = `SGVsbG8=`
                                        act = lv_b64 ).
    cl_abap_unit_assert=>assert_equals( exp = lv_xstr
                                        act = zabaputil_cl_util_util_context=>conv_decode_x_base64( lv_b64 ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_encode_x_base64( lv_empty ) ).

  ENDMETHOD.

  METHOD test_truncate.

    cl_abap_unit_assert=>assert_equals( exp = `abcdefg...`
                                        act = zabaputil_cl_util_util_context=>c_truncate( val = `abcdefghijklmn`
                                                                                     max = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `abcdefghij`
                                        act = zabaputil_cl_util_util_context=>c_truncate( val = `abcdefghij`
                                                                                     max = 10 ) ).
    " no room for the ellipsis: a plain cut
    cl_abap_unit_assert=>assert_equals( exp = `ab`
                                        act = zabaputil_cl_util_util_context=>c_truncate( val = `abcdef`
                                                                                     max = 2 ) ).

  ENDMETHOD.

  METHOD test_filter_chars.

    cl_abap_unit_assert=>assert_equals( exp = `ZCL_X`
                                        act = zabaputil_cl_util_util_context=>c_filter_chars(
                                                  val     = `ZCL_X"><script>`
                                                  allowed = `ABCDEFGHIJKLMNOPQRSTUVWXYZ_` ) ).
    " nothing to strip: the value itself
    cl_abap_unit_assert=>assert_equals( exp = `abc`
                                        act = zabaputil_cl_util_util_context=>c_filter_chars( val     = `abc`
                                                                                         allowed = `abc` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>c_filter_chars( val     = ``
                                                                                    allowed = `abc` ) ).

  ENDMETHOD.

  METHOD test_cut_at.

    cl_abap_unit_assert=>assert_equals( exp = `ZCL_X`
                                        act = zabaputil_cl_util_util_context=>c_cut_at( val = `ZCL_X?a=1`
                                                                                   sub = `?` ) ).
    " sub absent: the whole value, not the empty one substring_before answers
    cl_abap_unit_assert=>assert_equals( exp = `ZCL_X`
                                        act = zabaputil_cl_util_util_context=>c_cut_at( val = `ZCL_X`
                                                                                   sub = `?` ) ).

  ENDMETHOD.

  METHOD test_url_authority.

    cl_abap_unit_assert=>assert_equals( exp = `host.example:8443`
                                        act = zabaputil_cl_util_util_context=>url_get_authority(
                                                  `HTTPS://Host.Example:8443/path?q#f` ) ).
    " a default port is no port, whatever the scheme
    cl_abap_unit_assert=>assert_equals( exp = `host.example`
                                        act = zabaputil_cl_util_util_context=>url_get_authority( `host.example:443` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `host.example`
                                        act = zabaputil_cl_util_util_context=>url_get_authority( `http://host.example:80/` ) ).

  ENDMETHOD.

  METHOD test_hash_checksum.

    DATA(lv_a) = zabaputil_cl_util_util_context=>hash_checksum( `<html>shell content A</html>` ).
    DATA(lv_b) = zabaputil_cl_util_util_context=>hash_checksum( `<html>shell content B</html>` ).
    cl_abap_unit_assert=>assert_not_initial( lv_a ).
    cl_abap_unit_assert=>assert_differs( exp = lv_a
                                         act = lv_b ).
    cl_abap_unit_assert=>assert_equals( exp = lv_a
                                        act = zabaputil_cl_util_util_context=>hash_checksum( `<html>shell content A</html>` ) ).
    " the byte count leads
    cl_abap_unit_assert=>assert_true( xsdbool( lv_a CP `28-*` ) ).

  ENDMETHOD.

ENDCLASS.


" an object with one public attribute, for rtti_get_t_attri_by_oref
CLASS ltcl_attri_probe DEFINITION FINAL FOR TESTING.
  PUBLIC SECTION.
    DATA mv_text TYPE string ##NEEDED.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS ltcl_attri_probe IMPLEMENTATION.
ENDCLASS.


" harvested from abap2UI5 (z2ui5_cl_ui5_util_context, ltcl_coverage): the
" methods its framework calls, each with a test of its own
CLASS ltcl_coverage DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_flat,
        text TYPE string,
        date TYPE d,
        time TYPE t,
        flag TYPE abap_bool,
        num  TYPE i,
      END OF ty_s_flat.
    TYPES ty_t_flat TYPE STANDARD TABLE OF ty_s_flat WITH EMPTY KEY.
    TYPES ty_t_sorted TYPE SORTED TABLE OF ty_s_flat WITH UNIQUE KEY text.
    TYPES ty_t_hashed TYPE HASHED TABLE OF ty_s_flat WITH UNIQUE KEY text.
    TYPES:
      BEGIN OF ty_s_nested,
        id   TYPE string,
        flat TYPE ty_s_flat,
      END OF ty_s_nested.
    TYPES ty_t_sorted_nested TYPE SORTED TABLE OF ty_s_nested WITH UNIQUE KEY id.
    TYPES BEGIN OF ty_s_incl.
    TYPES name TYPE string.
    TYPES END OF ty_s_incl.
    TYPES BEGIN OF ty_s_with_incl.
    INCLUDE TYPE ty_s_incl.
    TYPES zip TYPE string.
    TYPES END OF ty_s_with_incl.
    TYPES BEGIN OF ty_s_with_suffix.
    TYPES zip TYPE string.
    INCLUDE TYPE ty_s_flat AS s_flat RENAMING WITH SUFFIX _x.
    TYPES END OF ty_s_with_suffix.
    TYPES BEGIN OF ty_s_with_deep.
    TYPES zip TYPE string.
    INCLUDE TYPE ty_s_nested AS s_nested RENAMING WITH SUFFIX _x.
    TYPES END OF ty_s_with_deep.
    TYPES:
      BEGIN OF ty_s_stamps,
        ts  TYPE timestamp,
        tsl TYPE timestampl,
      END OF ty_s_stamps.
    " one structure with every kind of include: a plain one, one that has
    " an include itself, and one with a suffix that has an include itself
    TYPES BEGIN OF ty_s_incl_city.
    TYPES city TYPE string.
    TYPES END OF ty_s_incl_city.
    TYPES BEGIN OF ty_s_incl_street.
    TYPES street TYPE string.
    INCLUDE TYPE ty_s_incl_city.
    TYPES END OF ty_s_incl_street.
    TYPES BEGIN OF ty_s_incl_fax.
    TYPES fax TYPE i.
    TYPES END OF ty_s_incl_fax.
    TYPES BEGIN OF ty_s_incl_phone.
    TYPES phone TYPE d.
    INCLUDE TYPE ty_s_incl_fax.
    TYPES END OF ty_s_incl_phone.
    TYPES BEGIN OF ty_s_incl_all.
    TYPES id TYPE i.
    INCLUDE TYPE ty_s_incl.
    INCLUDE TYPE ty_s_incl_street AS s_street.
    INCLUDE TYPE ty_s_incl_phone AS s_phone RENAMING WITH SUFFIX _o.
    TYPES zip TYPE string.
    TYPES END OF ty_s_incl_all.

    METHODS test_check_table_standard FOR TESTING RAISING cx_static_check.
    METHODS test_typedescr_by_data    FOR TESTING RAISING cx_static_check.
    METHODS test_flat_components      FOR TESTING RAISING cx_static_check.
    METHODS test_wide_numbers         FOR TESTING RAISING cx_static_check.
    METHODS test_flat_components_none FOR TESTING RAISING cx_static_check.
    METHODS test_flat_components_incl FOR TESTING RAISING cx_static_check.
    METHODS test_flat_components_stamp FOR TESTING RAISING cx_static_check.
    METHODS test_iso_by_stamp         FOR TESTING RAISING cx_static_check.
    METHODS test_attri_by_include     FOR TESTING RAISING cx_static_check.
    METHODS test_attri_by_include_view FOR TESTING RAISING cx_static_check.
    METHODS test_flat_components_keyed FOR TESTING RAISING cx_static_check.
    METHODS test_unassign_initial     FOR TESTING RAISING cx_static_check.
    METHODS test_unassign_object      FOR TESTING RAISING cx_static_check.
    METHODS test_unassign_data        FOR TESTING RAISING cx_static_check.
    METHODS test_as_data_ref          FOR TESTING RAISING cx_static_check.
    METHODS test_timestampl           FOR TESTING RAISING cx_static_check.
    METHODS test_attri_by_oref        FOR TESTING RAISING cx_static_check.
    METHODS test_check_abap_cloud     FOR TESTING RAISING cx_static_check.
    METHODS test_classes_impl_intf    FOR TESTING RAISING cx_static_check.
    METHODS test_sy_get               FOR TESTING RAISING cx_static_check.
    METHODS test_class_load_error     FOR TESTING RAISING cx_static_check.
    METHODS test_namespaced           FOR TESTING RAISING cx_static_check.
    METHODS test_int_digits           FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_coverage IMPLEMENTATION.

  METHOD test_check_table_standard.

    DATA lt_std TYPE ty_t_flat.
    DATA lt_sorted TYPE ty_t_sorted.
    DATA ls_flat TYPE ty_s_flat.

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_table_standard( REF #( lt_std ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_table_standard( REF #( lt_sorted ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_table_standard( REF #( ls_flat ) ) ).

  ENDMETHOD.

  METHOD test_typedescr_by_data.

    DATA ls_flat TYPE ty_s_flat.
    DATA lt_flat TYPE ty_t_flat.

    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>kind_struct
                                        act = zabaputil_cl_util_util_context=>rtti_get_typedescr_by_data( ls_flat )->kind ).
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>kind_table
                                        act = zabaputil_cl_util_util_context=>rtti_get_typedescr_by_data( lt_flat )->kind ).

  ENDMETHOD.

  METHOD test_flat_components.

    DATA lt_flat TYPE ty_t_flat.

    " the line of a standard table, every component with its json_kind
    DATA(lt_comp) = zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( lt_flat ) ).

    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( lt_comp ) ).
    cl_abap_unit_assert=>assert_equals( exp = `TEXT`
                                        act = lt_comp[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `S`
                                        act = lt_comp[ 1 ]-json_kind ).
    cl_abap_unit_assert=>assert_equals( exp = `D`
                                        act = lt_comp[ 2 ]-json_kind ).
    cl_abap_unit_assert=>assert_equals( exp = `T`
                                        act = lt_comp[ 3 ]-json_kind ).
    cl_abap_unit_assert=>assert_equals( exp = `B`
                                        act = lt_comp[ 4 ]-json_kind ).
    cl_abap_unit_assert=>assert_equals( exp = `N`
                                        act = lt_comp[ 5 ]-json_kind ).

  ENDMETHOD.

  METHOD test_wide_numbers.

    TYPES ty_p9 TYPE p LENGTH 9 DECIMALS 2.
    TYPES ty_p8 TYPE p LENGTH 8 DECIMALS 2.
    TYPES:
      BEGIN OF ty_s_wide,
        text   TYPE string,
        amount TYPE ty_p9,
      END OF ty_s_wide.
    TYPES ty_t_wide TYPE STANDARD TABLE OF ty_s_wide WITH EMPTY KEY.
    DATA lv_p9 TYPE ty_p9.
    DATA lv_p8 TYPE ty_p8.
    DATA lv_f TYPE f.
    DATA lv_i TYPE i.
    DATA lv_stampl TYPE timestampl.
    DATA lt_wide TYPE ty_t_wide.
    DATA lt_flat TYPE ty_t_flat.
    DATA lr_null TYPE REF TO data.

    " more than 15 digits: wide - a double would round it
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_wide_numbers( REF #( lv_p9 ) ) ).
    " 15 digits fit, a float IS a double, an integer is short
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_wide_numbers( REF #( lv_p8 ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_wide_numbers( REF #( lv_f ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_wide_numbers( REF #( lv_i ) ) ).
    " a timestamp travels as ISO text, not as a number
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_wide_numbers( REF #( lv_stampl ) ) ).
    " anywhere below a table: in the line's components
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_wide_numbers( REF #( lt_wide ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_wide_numbers( REF #( lt_flat ) ) ).
    " nothing to describe
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_wide_numbers( lr_null ) ).

    " the json_kind of a wide number is P, of a short one N
    DATA(lt_comp) = zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( lt_wide ) ).
    cl_abap_unit_assert=>assert_equals( exp = `P`
                                        act = lt_comp[ name = `AMOUNT` ]-json_kind ).

  ENDMETHOD.

  METHOD test_flat_components_none.

    DATA lt_scalar TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.
    DATA lt_sorted_nested TYPE ty_t_sorted_nested.
    DATA ls_nested TYPE ty_s_nested.
    DATA lv_text TYPE string.

    " a table of scalars, a table of nested rows, a nested structure, a
    " scalar: none is flat - whatever the table kind
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( lt_scalar ) ) ).
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( lt_sorted_nested ) ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( ls_nested ) ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( lv_text ) ) ).

  ENDMETHOD.

  METHOD test_flat_components_keyed.

    DATA lt_std    TYPE ty_t_flat.
    DATA lt_sorted TYPE ty_t_sorted.
    DATA lt_hashed TYPE ty_t_hashed.
    DATA ls_flat   TYPE ty_s_flat.

    " the row type is what is asked: a sorted and a hashed table answer
    " what the standard table and the row itself answer - empty or filled
    DATA(lt_exp) = zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( ls_flat ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( lt_exp ) ).
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( lt_std ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( lt_sorted ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( lt_hashed ) ) ).

    INSERT VALUE #( text = `a` ) INTO TABLE lt_sorted.
    INSERT VALUE #( text = `a` ) INTO TABLE lt_hashed.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( lt_sorted ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( lt_hashed ) ) ).

    " the table kind is not in the answer - it is still asked here
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_table_standard( REF #( lt_sorted ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_table_standard( REF #( lt_hashed ) ) ).

  ENDMETHOD.

  METHOD test_attri_by_include.

    DATA ls_with_incl TYPE ty_s_with_incl.
    DATA lv_text TYPE string.

    DATA(lt_comp) = zabaputil_cl_util_util_context=>rtti_get_t_attri_by_include(
        CAST cl_abap_datadescr( cl_abap_typedescr=>describe_by_data( ls_with_incl ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_comp ) ).
    cl_abap_unit_assert=>assert_equals( exp = `NAME`
                                        act = lt_comp[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `ZIP`
                                        act = lt_comp[ 2 ]-name ).

    " no structure: the error names it, it is no dump
    TRY.
        zabaputil_cl_util_util_context=>rtti_get_t_attri_by_include(
            CAST cl_abap_datadescr( cl_abap_typedescr=>describe_by_data( lv_text ) ) ).
        cl_abap_unit_assert=>fail( `a non-structure include must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD test_attri_by_include_view.

    DATA ls_all TYPE ty_s_incl_all.
    DATA lt_name TYPE string_table.
    FIELD-SYMBOLS <cell> TYPE any.

    DATA(lo_struct) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data( ls_all ) ).
    DATA(lt_comp) = zabaputil_cl_util_util_context=>rtti_get_t_attri_by_include( lo_struct ).

    " a plain include, an include of an include, and an include with a
    " suffix that has an include itself: every field once, in the order of
    " the structure, under the name the structure addresses it by - the
    " suffix on the fields of the inner include too, and the names of the
    " includes themselves (S_STREET, S_PHONE) are none of them.
    " Not in here: an include that has a NAME inside an include with a
    " suffix. The transpiled runtime describes that one shape differently
    " from a system - its included view lists the inner name as a field -
    " so the test would pin the runtime, not the method
    LOOP AT lt_comp REFERENCE INTO DATA(lr_comp).
      INSERT lr_comp->name INTO TABLE lt_name.
      cl_abap_unit_assert=>assert_false( act = lr_comp->as_include
                                         msg = lr_comp->name ).
      cl_abap_unit_assert=>assert_initial( act = lr_comp->suffix
                                           msg = lr_comp->name ).
      UNASSIGN <cell>.
      ASSIGN COMPONENT lr_comp->name OF STRUCTURE ls_all TO <cell>.
      cl_abap_unit_assert=>assert_true( act = xsdbool( <cell> IS ASSIGNED )
                                        msg = lr_comp->name ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = `ID NAME STREET CITY PHONE_O FAX_O ZIP`
                                        act = concat_lines_of( table = lt_name
                                                               sep   = ` ` ) ).

    " the types are those of the fields, not of the includes
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>typekind_date
                                        act = lt_comp[ name = `PHONE_O` ]-type->type_kind ).
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>typekind_int
                                        act = lt_comp[ name = `FAX_O` ]-type->type_kind ).
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>typekind_string
                                        act = lt_comp[ name = `CITY` ]-type->type_kind ).

    " row for row the included view of the structure - the source
    " rtti_get_flat_components and ajson read
    DATA(lt_view) = lo_struct->get_included_view( ).
    cl_abap_unit_assert=>assert_equals( exp = lines( lt_view )
                                        act = lines( lt_comp ) ).
    LOOP AT lt_view REFERENCE INTO DATA(lr_view).
      DATA(lv_tabix) = sy-tabix.
      cl_abap_unit_assert=>assert_equals( exp = lr_view->name
                                          act = lt_comp[ lv_tabix ]-name ).
      cl_abap_unit_assert=>assert_true( act = xsdbool( lr_view->type = lt_comp[ lv_tabix ]-type )
                                        msg = lr_view->name ).
    ENDLOOP.

    " and what rtti_get_t_attri_by_any answers for the structure
    DATA(lt_any) = zabaputil_cl_util_util_context=>rtti_get_t_attri_by_any( ls_all ).
    cl_abap_unit_assert=>assert_equals( exp = lt_comp
                                        act = lt_any ).

  ENDMETHOD.

  METHOD test_unassign_initial.

    DATA lv_empty TYPE string.
    DATA lv_full TYPE string VALUE `x`.
    DATA lr_none TYPE REF TO data.

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_unassign_initial( lr_none ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_unassign_initial( REF #( lv_empty ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_unassign_initial( REF #( lv_full ) ) ).

  ENDMETHOD.

  METHOD test_unassign_object.

    DATA lo_probe TYPE REF TO ltcl_attri_probe.
    lo_probe = NEW #( ).
    DATA lr_oref TYPE REF TO data.
    lr_oref = REF #( lo_probe ).

    DATA(lo_back) = zabaputil_cl_util_util_context=>unassign_object( lr_oref ).

    cl_abap_unit_assert=>assert_bound( lo_back ).
    cl_abap_unit_assert=>assert_true( xsdbool( lo_back = lo_probe ) ).

  ENDMETHOD.

  METHOD test_unassign_data.

    DATA lv_text TYPE string VALUE `x`.
    DATA lr_text TYPE REF TO data.
    lr_text = REF #( lv_text ).
    DATA lr_outer TYPE REF TO data.
    lr_outer = REF #( lr_text ).

    DATA(lr_back) = zabaputil_cl_util_util_context=>unassign_data( lr_outer ).

    cl_abap_unit_assert=>assert_true( xsdbool( lr_back = lr_text ) ).

  ENDMETHOD.

  METHOD test_as_data_ref.

    DATA lv_text TYPE string VALUE `x`.

    DATA(lr_ref) = zabaputil_cl_util_util_context=>conv_get_as_data_ref( lv_text ).

    cl_abap_unit_assert=>assert_bound( lr_ref ).
    ASSIGN lr_ref->* TO FIELD-SYMBOL(<val>).
    cl_abap_unit_assert=>assert_equals( exp = `x`
                                        act = <val> ).

  ENDMETHOD.

  METHOD test_timestampl.

    DATA(lv_first) = zabaputil_cl_util_util_context=>time_get_timestampl( ).
    DATA(lv_second) = zabaputil_cl_util_util_context=>time_get_timestampl( ).

    cl_abap_unit_assert=>assert_not_initial( lv_first ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_second >= lv_first ) ).

  ENDMETHOD.

  METHOD test_attri_by_oref.

    DATA lo_probe TYPE REF TO ltcl_attri_probe.
    lo_probe = NEW #( ).

    DATA(lt_attri) = zabaputil_cl_util_util_context=>rtti_get_t_attri_by_oref( lo_probe ).

    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_attri[ name = `MV_TEXT` ] ) ) ).

  ENDMETHOD.

  METHOD test_check_abap_cloud.

    " the answer is latched - the second call gives the first one's answer
    DATA(lv_first) = zabaputil_cl_util_util_context=>check_abap_cloud( ).

    cl_abap_unit_assert=>assert_equals( exp = lv_first
                                        act = zabaputil_cl_util_util_context=>check_abap_cloud( ) ).

  ENDMETHOD.

  METHOD test_flat_components_incl.

    DATA ls_incl   TYPE ty_s_with_incl.
    DATA ls_suffix TYPE ty_s_with_suffix.
    DATA ls_deep   TYPE ty_s_with_deep.

    " the fields of an include in its place, under the names the structure
    " addresses them by - the name of the include itself is none of them
    DATA(lt_comp) = zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( ls_incl ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_comp ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_comp[ name = `NAME` ] ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_comp[ name = `ZIP` ] ) ) ).

    lt_comp = zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( ls_suffix ) ).
    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = lines( lt_comp ) ).
    cl_abap_unit_assert=>assert_equals( exp = `S`
                                        act = lt_comp[ name = `TEXT_X` ]-json_kind ).
    cl_abap_unit_assert=>assert_equals( exp = `D`
                                        act = lt_comp[ name = `DATE_X` ]-json_kind ).
    cl_abap_unit_assert=>assert_equals( exp = `B`
                                        act = lt_comp[ name = `FLAG_X` ]-json_kind ).
    cl_abap_unit_assert=>assert_equals( exp = `N`
                                        act = lt_comp[ name = `NUM_X` ]-json_kind ).
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_comp[ name = `S_FLAT` ] ) ) ).
    " every name is one the row can be read by
    FIELD-SYMBOLS <cell> TYPE any.
    LOOP AT lt_comp REFERENCE INTO DATA(lr_comp).
      UNASSIGN <cell>.
      ASSIGN COMPONENT lr_comp->name OF STRUCTURE ls_suffix TO <cell>.
      cl_abap_unit_assert=>assert_true( act = xsdbool( <cell> IS ASSIGNED )
                                        msg = lr_comp->name ).
    ENDLOOP.

    " an include that brings a nested structure: not flat
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( ls_deep ) ) ).

  ENDMETHOD.

  METHOD test_flat_components_stamp.

    DATA ls_stamps TYPE ty_s_stamps.

    DATA(lt_comp) = zabaputil_cl_util_util_context=>rtti_get_flat_components( REF #( ls_stamps ) ).

    cl_abap_unit_assert=>assert_equals( exp = `U`
                                        act = lt_comp[ name = `TS` ]-json_kind ).
    cl_abap_unit_assert=>assert_equals( exp = `L`
                                        act = lt_comp[ name = `TSL` ]-json_kind ).

  ENDMETHOD.

  METHOD test_iso_by_stamp.

    DATA lv_ts  TYPE timestamp.
    DATA lv_tsl TYPE timestampl.

    cl_abap_unit_assert=>assert_equals( exp = `0000-00-00T00:00:00Z`
                                        act = zabaputil_cl_util_util_context=>time_get_iso_by_stamp( lv_ts ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0000-00-00T00:00:00.0Z`
                                        act = zabaputil_cl_util_util_context=>time_get_iso_by_stampl( lv_tsl ) ).

    lv_ts  = '20240229230000'.
    lv_tsl = '20240229230000.5'.
    cl_abap_unit_assert=>assert_equals( exp = `2024-02-29T23:00:00Z`
                                        act = zabaputil_cl_util_util_context=>time_get_iso_by_stamp( lv_ts ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2024-02-29T23:00:00.5Z`
                                        act = zabaputil_cl_util_util_context=>time_get_iso_by_stampl( lv_tsl ) ).
    " set from a literal, so exact on every runtime - every digit of the
    " fraction, and the trailing zeros of a shorter one dropped
    lv_tsl = '20240229235959.1234567'.
    cl_abap_unit_assert=>assert_equals( exp = `2024-02-29T23:59:59.1234567Z`
                                        act = zabaputil_cl_util_util_context=>time_get_iso_by_stampl( lv_tsl ) ).
    lv_tsl = '20240229235959.1200000'.
    cl_abap_unit_assert=>assert_equals( exp = `2024-02-29T23:59:59.12Z`
                                        act = zabaputil_cl_util_util_context=>time_get_iso_by_stampl( lv_tsl ) ).

  ENDMETHOD.

  METHOD test_sy_get.

    " the one reader of the system fields hands out what SYST holds - the
    " user the draft service binds a draft to, and a date and a time the
    " error context can print
    DATA(ls_sy) = zabaputil_cl_util_util_context=>sy_get( ).

    cl_abap_unit_assert=>assert_equals( exp = sy-uname
                                        act = ls_sy-uname ).
    cl_abap_unit_assert=>assert_equals( exp = sy-sysid
                                        act = ls_sy-sysid ).
    cl_abap_unit_assert=>assert_not_initial( ls_sy-datum ).
    cl_abap_unit_assert=>assert_not_initial( ls_sy-saprl ).

  ENDMETHOD.

  METHOD test_class_load_error.

    " a class that describes fine and one that does not exist at all have
    " no load error - only a class that exists and fails to load has one
    cl_abap_unit_assert=>assert_not_bound(
        zabaputil_cl_util_util_context=>rtti_get_class_load_error( `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT` ) ).
    cl_abap_unit_assert=>assert_not_bound(
        zabaputil_cl_util_util_context=>rtti_get_class_load_error( `ZCL_THIS_CLASS_DOES_NOT_EXIST` ) ).

  ENDMETHOD.

  METHOD test_namespaced.

    DATA ls_flat   TYPE ty_s_flat.
    DATA lt_flat   TYPE ty_t_flat.
    DATA ls_suffix TYPE ty_s_with_suffix.
    DATA lr_none   TYPE REF TO data.

    " no component name starts with a namespace - not even one of an
    " include, nor one in a table line; an initial reference is no type
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_namespaced( REF #( ls_flat ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_namespaced( REF #( lt_flat ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_namespaced( REF #( ls_suffix ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_namespaced( lr_none ) ).

  ENDMETHOD.

  METHOD test_int_digits.

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_int_digits( `42` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_int_digits( ` 007 ` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_int_digits( `999999999` ) ).
    " what would round, carry a sign or an exponent, overflow, or is empty
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_int_digits( `1.5` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_int_digits( `-1` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_int_digits( `1e3` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_int_digits( `1 000` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_int_digits( `1234567890` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_int_digits( `  ` ) ).

  ENDMETHOD.

  METHOD test_classes_impl_intf.

    " the repository lookup is the environment's, and this catalog ships no
    " interface with a known implementation - so the test holds what any
    " answer must hold: no row without a class name, and nothing for an
    " interface that does not exist
    DATA lt_classes TYPE zabaputil_cl_util_util_context=>ty_t_classes.
    TRY.
        lt_classes = zabaputil_cl_util_util_context=>rtti_get_classes_impl_intf( `IF_SERIALIZABLE_OBJECT` ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_classes[ classname = `` ] ) ) ).

    TRY.
        lt_classes = zabaputil_cl_util_util_context=>rtti_get_classes_impl_intf( `ZABAPUTIL_IF_DOES_NOT_EXIST` ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    cl_abap_unit_assert=>assert_initial( lt_classes ).

  ENDMETHOD.

ENDCLASS.


" methods harvested from abap2UI5 in the full sync (2026-10): the tests its
" copy carries for them, the class lookups on the ajson mirror, which ships
" a class with a known interface here
CLASS ltcl_sync_downstream DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS test_hash_string           FOR TESTING RAISING cx_static_check.
    METHODS test_hash_fallback         FOR TESTING RAISING cx_static_check.
    METHODS test_impl_intf_app         FOR TESTING RAISING cx_static_check.
    METHODS test_impl_intf_lower_case  FOR TESTING RAISING cx_static_check.
    METHODS test_impl_intf_no_app      FOR TESTING RAISING cx_static_check.
    METHODS test_impl_intf_no_class    FOR TESTING RAISING cx_static_check.
    METHODS test_impl_intf_interface   FOR TESTING RAISING cx_static_check.
    METHODS test_ref_type_name_lookup  FOR TESTING RAISING cx_static_check.
    METHODS test_ref_type_name_intf    FOR TESTING RAISING cx_static_check.
    METHODS test_html_check            FOR TESTING RAISING cx_static_check.
    METHODS test_ref_type_name_class   FOR TESTING RAISING cx_static_check.
    METHODS test_ref_type_name_no_ref  FOR TESTING RAISING cx_static_check.
    METHODS test_create_by_ref_string  FOR TESTING RAISING cx_static_check.
    METHODS test_create_by_ref_struct  FOR TESTING RAISING cx_static_check.
    METHODS test_create_by_ref_generic FOR TESTING RAISING cx_static_check.
    METHODS test_rtti_initial_reference FOR TESTING RAISING cx_static_check.
    METHODS test_class_exists_lower    FOR TESTING RAISING cx_static_check.
    METHODS test_class_exists_case     FOR TESTING RAISING cx_static_check.
    METHODS test_diff_ms_fraction      FOR TESTING RAISING cx_static_check.
    METHODS test_diff_ms_minute_wrap   FOR TESTING RAISING cx_static_check.
    METHODS test_diff_ms_midnight      FOR TESTING RAISING cx_static_check.
    METHODS test_diff_ms_negative      FOR TESTING RAISING cx_static_check.
    METHODS test_diff_ms_initial       FOR TESTING RAISING cx_static_check.
    METHODS test_diff_ms_leap_day      FOR TESTING RAISING cx_static_check.
    METHODS test_srtti_pair_roundtrip  FOR TESTING RAISING cx_static_check.
    METHODS html_get_plain_text        FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_sync_downstream.

CLASS ltcl_sync_downstream IMPLEMENTATION.

  METHOD test_html_check.

    " a tag needs its boundary: `<Gross>`, `<hrs>`, `<image_id>` are placeholders, not markup
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>html_check( `<p>a</p>` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>html_check( `a</DIV>` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>html_check( `a<br>b` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>html_check( `a<BR/>b` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>html_check( `a<br />b` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>html_check( `<hr>` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>html_check( `<img src="x.png">` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>html_check( `a<br` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>html_check( `Amount <Gross> missing` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>html_check( `8 <hrs> left` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>html_check( `<image_id> missing` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>html_check( `1 < 2` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>html_check( `plain` ) ).

  ENDMETHOD.

  METHOD test_hash_string.

    " the one promise: equal texts give equal answers, different texts
    " different ones - on every runtime. Where cl_abap_message_digest
    " exists (a system, and open-abap-core under npm run unit) the answer
    " is the SHA-256 of the characters; where it does not, the text itself,
    " and the comparison holds as before
    DATA(lv_abc)   = zabaputil_cl_util_util_context=>hash_string( `abc` ).
    DATA(lv_again) = zabaputil_cl_util_util_context=>hash_string( `abc` ).
    DATA(lv_other) = zabaputil_cl_util_util_context=>hash_string( `abd` ).
    DATA(lv_empty) = zabaputil_cl_util_util_context=>hash_string( `` ).

    cl_abap_unit_assert=>assert_equals( exp = lv_abc
                                        act = lv_again ).
    cl_abap_unit_assert=>assert_differs( exp = lv_abc
                                         act = lv_other ).
    cl_abap_unit_assert=>assert_differs( exp = lv_abc
                                         act = lv_empty ).

    IF zabaputil_cl_util_util_context=>rtti_check_class_exists( `CL_ABAP_MESSAGE_DIGEST` ) = abap_true.
      cl_abap_unit_assert=>assert_equals( exp = `BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD`
                                          act = to_upper( lv_abc ) ).
      cl_abap_unit_assert=>assert_equals( exp = 64
                                          act = strlen( lv_empty ) ).
    ELSE.
      cl_abap_unit_assert=>assert_equals( exp = `abc`
                                          act = lv_abc ).
      cl_abap_unit_assert=>assert_initial( lv_empty ).
    ENDIF.

  ENDMETHOD.

  METHOD test_hash_fallback.

    " the fallback branch on every runtime: a digest class that does not
    " exist answers nothing, and hash_string( ) then answers the text
    " itself (asserted above where the runtime has no digest class)
    DATA(lv_long) = repeat( val = `{"ROW":"value"}`
                            occ = 1000 ).
    " (a class that exists without the method is the same CATCH on a system
    " - CX_SY_DYN_CALL_ILLEGAL_METHOD - and a JS TypeError no CATCH sees in
    " the transpiled runtime, so it is not asserted here)
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>hash_string_by_class(
                                             val       = lv_long
                                             classname = `ZZ_NO_SUCH_DIGEST_CLASS` ) ).

  ENDMETHOD.

  METHOD test_impl_intf_app.

    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>rtti_check_class_impl_intf( class = `ZABAPUTIL_CL_UTIL_AJS`
                                                               intf  = `ZABAPUTIL_IF_UTIL_AJS` ) ).

  ENDMETHOD.

  METHOD test_impl_intf_lower_case.

    " the interface name is normalised the way a class name is
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>rtti_check_class_impl_intf( class = `ZABAPUTIL_CL_UTIL_AJS`
                                                               intf  = `zabaputil_if_util_ajs` ) ).

  ENDMETHOD.

  METHOD test_impl_intf_no_app.

    " exists, is a class, implements something else entirely
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>rtti_check_class_impl_intf( class = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT`
                                                               intf  = `ZABAPUTIL_IF_UTIL_AJS` ) ).

  ENDMETHOD.

  METHOD test_impl_intf_no_class.

    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>rtti_check_class_impl_intf( class = `ZCL_THIS_CLASS_DOES_NOT_EXIST`
                                                               intf  = `ZABAPUTIL_IF_UTIL_AJS` ) ).

  ENDMETHOD.

  METHOD test_impl_intf_interface.

    " an interface is not a class - it cannot be created, so it is no app
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>rtti_check_class_impl_intf( class = `ZABAPUTIL_IF_UTIL_AJS`
                                                               intf  = `ZABAPUTIL_IF_UTIL_AJS` ) ).

  ENDMETHOD.

  METHOD test_ref_type_name_lookup.

    " what a consumer does with it: the implementation pre-check of a
    " dynamically named class, with no name spelled out at all
    DATA li_app TYPE REF TO zabaputil_if_util_ajs.
    DATA lo_app TYPE REF TO object.

    lo_app = zabaputil_cl_util_ajs=>create_empty( ).
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>rtti_check_class_impl_intf(
            class = zabaputil_cl_util_util_context=>rtti_get_classname_by_ref( lo_app )
            intf  = zabaputil_cl_util_util_context=>rtti_get_ref_type_name( li_app ) ) ).

  ENDMETHOD.

  METHOD test_ref_type_name_intf.

    " the name a dynamic lookup needs, taken from a declaration - which a
    " namespace rename rewrites - instead of a literal, which it does not
    DATA li_app TYPE REF TO zabaputil_if_util_ajs.

    cl_abap_unit_assert=>assert_equals(
        exp = `ZABAPUTIL_IF_UTIL_AJS`
        act = zabaputil_cl_util_util_context=>rtti_get_ref_type_name( li_app ) ).

  ENDMETHOD.

  METHOD test_ref_type_name_class.

    DATA lo_exit TYPE REF TO zabaputil_cl_util_util_context.

    cl_abap_unit_assert=>assert_equals(
        exp = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT`
        act = zabaputil_cl_util_util_context=>rtti_get_ref_type_name( lo_exit ) ).

  ENDMETHOD.

  METHOD test_ref_type_name_no_ref.

    " a value that is no reference is a programming error at the caller -
    " it raises, it never answers with a name
    DATA lv_text TYPE string.

    TRY.
        zabaputil_cl_util_util_context=>rtti_get_ref_type_name( lv_text ).
        cl_abap_unit_assert=>fail( `a string is no typed reference` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_true( xsdbool( lx->get_text( ) CS `RTTI_NOT_AN_OBJECT_REFERENCE` ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD test_create_by_ref_string.

    DATA lr_text TYPE REF TO string.
    FIELD-SYMBOLS <text> TYPE any.

    DATA(lr_new) = zabaputil_cl_util_util_context=>rtti_create_data_by_ref_type( lr_text ).
    cl_abap_unit_assert=>assert_bound( lr_new ).
    " the fresh object is of the declared type: a down-cast onto the typed
    " variable succeeds, and it starts initial
    lr_text ?= lr_new.
    ASSIGN lr_new->* TO <text>.
    cl_abap_unit_assert=>assert_initial( <text> ).
    lr_text->* = `abc`.
    cl_abap_unit_assert=>assert_equals( exp = `abc`
                                        act = <text> ).

  ENDMETHOD.

  METHOD test_create_by_ref_struct.

    TYPES:
      BEGIN OF ty_s_row,
        id   TYPE i,
        name TYPE string,
      END OF ty_s_row.
    DATA lr_row TYPE REF TO ty_s_row.

    DATA(lr_new) = zabaputil_cl_util_util_context=>rtti_create_data_by_ref_type( lr_row ).
    cl_abap_unit_assert=>assert_bound( lr_new ).
    lr_row ?= lr_new.
    lr_row->id = 7.
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = lr_row->id ).

  ENDMETHOD.

  METHOD test_create_by_ref_generic.

    " REF TO data names no type, an object reference and a value are no data
    " references - nothing to create in all three
    DATA lr_data TYPE REF TO data.
    DATA lo_obj  TYPE REF TO object.
    DATA lv_text TYPE string.

    cl_abap_unit_assert=>assert_not_bound( zabaputil_cl_util_util_context=>rtti_create_data_by_ref_type( lr_data ) ).
    cl_abap_unit_assert=>assert_not_bound( zabaputil_cl_util_util_context=>rtti_create_data_by_ref_type( lo_obj ) ).
    cl_abap_unit_assert=>assert_not_bound( zabaputil_cl_util_util_context=>rtti_create_data_by_ref_type( lv_text ) ).

  ENDMETHOD.

  METHOD test_rtti_initial_reference.

    " describe_by_*_ref raise the classic exception REFERENCE_IS_INITIAL for an
    " initial reference, a runtime error no CATCH reaches - the helpers answer
    " empty where every failure means "no", and raise where a result is owed
    DATA lr_data TYPE REF TO data.
    DATA lo_obj  TYPE REF TO object.

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_table_standard( lr_data ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_flat_components( lr_data ) ).

    TRY.
        zabaputil_cl_util_util_context=>rtti_get_typedescr_by_data_ref( lr_data ).
        cl_abap_unit_assert=>fail( `an initial data reference has no type` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_data).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_data->get_text( ) CS `RTTI_REFERENCE_IS_INITIAL` ) ).
    ENDTRY.

    TRY.
        zabaputil_cl_util_util_context=>rtti_get_t_attri_by_oref( lo_obj ).
        cl_abap_unit_assert=>fail( `an initial object reference has no attributes` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_obj).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_obj->get_text( ) CS `RTTI_REFERENCE_IS_INITIAL` ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD test_class_exists_lower.

    " the answer is cached under the upper-case name, and RTTI is asked in
    " that spelling too: it used to be asked in the caller's, so a class
    " first asked in lower case could be cached as missing for the whole
    " roll area. The name comes from a typed reference (a namespace rename
    " rewrites it) and is asked here first - no other test asks for it
    DATA lo_class TYPE REF TO zabaputil_cl_util_util_http.
    DATA(lv_name) = zabaputil_cl_util_util_context=>rtti_get_ref_type_name( lo_class ).

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_class_exists( to_lower( lv_name ) ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_class_exists( lv_name ) ).

  ENDMETHOD.

  METHOD test_class_exists_case.

    " the answer is cached per upper-case name, so the spelling of the FIRST
    " question must not decide the answer to every later one
    DATA li_app TYPE REF TO zabaputil_if_util_ajs.
    DATA(lv_name) = zabaputil_cl_util_util_context=>rtti_get_ref_type_name( li_app ).

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_class_exists( `zz_no_such_class_4711` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_class_exists( `ZZ_NO_SUCH_CLASS_4711` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_class_exists( `` ) ).
    " an interface is no class
    cl_abap_unit_assert=>assert_equals(
        exp = zabaputil_cl_util_util_context=>rtti_check_class_exists( lv_name )
        act = zabaputil_cl_util_util_context=>rtti_check_class_exists( to_lower( lv_name ) ) ).

  ENDMETHOD.

  METHOD test_diff_ms_fraction.

    " below a second - what cl_abap_tstmp=>subtract loses in the transpiled
    " runtime, which answers whole seconds there
    cl_abap_unit_assert=>assert_equals(
        exp = 250
        act = zabaputil_cl_util_util_context=>time_diff_milliseconds( time_from = `20261003101500.1000000`
                                                                 time_to   = `20261003101500.3500000` ) ).

  ENDMETHOD.

  METHOD test_diff_ms_minute_wrap.

    " a timestamp is YYYYMMDDhhmmss, not a count - 10:15:59.75 to
    " 10:16:00.25 is 500 ms, while the digits differ by 40.5. Quarters, not
    " the tenths of abap2UI5's copy of this test: the transpiled runtime
    " this repository pins holds a timestampl as a binary float, where .9
    " and .1 are not exact (the tenths answered 203 for 200 ms) - .75 and
    " .25 are, so the test checks the wrap and not the float
    cl_abap_unit_assert=>assert_equals(
        exp = 500
        act = zabaputil_cl_util_util_context=>time_diff_milliseconds( time_from = `20261003101559.7500000`
                                                                 time_to   = `20261003101600.2500000` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = 3600000
        act = zabaputil_cl_util_util_context=>time_diff_milliseconds( time_from = `20261003095959.0000000`
                                                                 time_to   = `20261003105959.0000000` ) ).

  ENDMETHOD.

  METHOD test_diff_ms_midnight.

    " across midnight and a year end
    cl_abap_unit_assert=>assert_equals(
        exp = 1500
        act = zabaputil_cl_util_util_context=>time_diff_milliseconds( time_from = `20261231235959.5000000`
                                                                 time_to   = `20270101000001.0000000` ) ).

  ENDMETHOD.

  METHOD test_diff_ms_negative.

    cl_abap_unit_assert=>assert_equals(
        exp = -1000
        act = zabaputil_cl_util_util_context=>time_diff_milliseconds( time_from = `20261003101501.0000000`
                                                                 time_to   = `20261003101500.0000000` ) ).

  ENDMETHOD.

  METHOD test_diff_ms_initial.

    DATA lv_initial TYPE timestampl.

    cl_abap_unit_assert=>assert_equals(
        exp = 0
        act = zabaputil_cl_util_util_context=>time_diff_milliseconds( time_from = lv_initial
                                                                 time_to   = `20261003101500.0000000` ) ).

  ENDMETHOD.

  METHOD test_diff_ms_leap_day.

    " the 29th of February counts in a leap year and does not exist in any
    " other - a day is 86 400 000 ms either way
    cl_abap_unit_assert=>assert_equals(
        exp = 2 * 86400000
        act = zabaputil_cl_util_util_context=>time_diff_milliseconds( time_from = `20240228120000.0000000`
                                                                 time_to   = `20240301120000.0000000` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = 86400000
        act = zabaputil_cl_util_util_context=>time_diff_milliseconds( time_from = `20250228120000.0000000`
                                                                 time_to   = `20250301120000.0000000` ) ).

  ENDMETHOD.

  METHOD html_get_plain_text.

    " tags become blanks, entities their characters, an unclosed tag takes
    " the rest with it - and a `<` of the text is no tag
    cl_abap_unit_assert=>assert_equals(
        exp = `a b`
        act = zabaputil_cl_util_util_context=>html_get_plain( `<td>a</td><td>b</td>` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `x < y & z`
        act = zabaputil_cl_util_util_context=>html_get_plain( `<p>x &lt; y &amp; z</p>` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `a`
        act = zabaputil_cl_util_util_context=>html_get_plain( `a <b` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `1 < 2 3`
        act = zabaputil_cl_util_util_context=>html_get_plain( `1 < 2<br>3` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `a < b > c`
        act = zabaputil_cl_util_util_context=>html_get_plain( `a < b > c` ) ).
    " the two entities c_escape_html writes for the quotes, and `&amp;` last:
    " an escaped entity is text
    cl_abap_unit_assert=>assert_equals(
        exp = `"a" isn't`
        act = zabaputil_cl_util_util_context=>html_get_plain( `<p>&quot;a&quot; isn&#39;t</p>` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `&quot;`
        act = zabaputil_cl_util_util_context=>html_get_plain( `<p>&amp;quot;</p>` ) ).

  ENDMETHOD.

  METHOD test_srtti_pair_roundtrip.

    " type and data as two documents: neither carries the other, and the
    " pair parses back into the same table - the combined document (one
    " lex for the type, one for the data) is what every draft used to carry
    FIELD-SYMBOLS <tab>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <back> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>  TYPE any.
    FIELD-SYMBOLS <col>  TYPE any.
    DATA lv_col   TYPE string.
    DATA lv_type  TYPE string.
    DATA lv_data  TYPE string.

    " a runtime-built line type, like a table an app creates dynamically
    DATA(lt_comp) = VALUE cl_abap_structdescr=>component_table(
        ( name = `COL1` type = CAST #( cl_abap_datadescr=>describe_by_data( lv_col ) ) ) ).
    DATA(lo_tab) = cl_abap_tabledescr=>create( p_line_type  = cl_abap_structdescr=>create( lt_comp )
                                               p_table_kind = cl_abap_tabledescr=>tablekind_std ).
    DATA lr_tab TYPE REF TO data.
    CREATE DATA lr_tab TYPE HANDLE lo_tab.
    ASSIGN lr_tab->* TO <tab>.
    INSERT INITIAL LINE INTO TABLE <tab> ASSIGNING <row>.
    ASSIGN COMPONENT `COL1` OF STRUCTURE <row> TO <col>.
    cl_abap_unit_assert=>assert_subrc( ).
    <col> = `payload-value`.

    zabaputil_cl_util_util_context=>xml_srtti_stringify_pair( EXPORTING data    = <tab>
                                                         IMPORTING ev_type = lv_type
                                                                   ev_data = lv_data ).
    cl_abap_unit_assert=>assert_not_initial( lv_type ).
    cl_abap_unit_assert=>assert_not_initial( lv_data ).
    cl_abap_unit_assert=>assert_false( xsdbool( lv_type CS `payload-value` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_data CS `payload-value` ) ).

    DATA(lr_back) = zabaputil_cl_util_util_context=>xml_srtti_parse_pair( iv_type = lv_type
                                                                     iv_data = lv_data ).
    ASSIGN lr_back->* TO <back>.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( <back> ) ).
    ASSIGN <back>[ 1 ] TO <row>.
    cl_abap_unit_assert=>assert_subrc( ).
    ASSIGN COMPONENT `COL1` OF STRUCTURE <row> TO <col>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( exp = `payload-value`
                                        act = <col> ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_filter_where DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS includes_or            FOR TESTING RAISING cx_static_check.
    METHODS excludes_and           FOR TESTING RAISING cx_static_check.
    METHODS include_and_exclude    FOR TESTING RAISING cx_static_check.
    METHODS fields_and             FOR TESTING RAISING cx_static_check.
    METHODS quote_doubled          FOR TESTING RAISING cx_static_check.
    METHODS pattern_escaped        FOR TESTING RAISING cx_static_check.
    METHODS name_not_a_field       FOR TESTING RAISING cx_static_check.
    METHODS dfies_where_escaped    FOR TESTING RAISING cx_static_check.
ENDCLASS.


CLASS ltcl_filter_where IMPLEMENTATION.

  METHOD includes_or.

    DATA(lv_where) = zabaputil_cl_util_util_context=>filter_get_sql_where( VALUE #(
        ( name    = `F`
          t_range = VALUE #( ( sign = `I` option = `EQ` low = `A` )
                             ( sign = `I` option = `EQ` low = `B` ) ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `( F = 'A' OR F = 'B' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD excludes_and.

    " a row is kept only if it misses every excluded value
    DATA(lv_where) = zabaputil_cl_util_util_context=>filter_get_sql_where( VALUE #(
        ( name    = `F`
          t_range = VALUE #( ( sign = `E` option = `EQ` low = `X` )
                             ( sign = `E` option = `EQ` low = `Y` ) ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `( F <> 'X' AND F <> 'Y' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD include_and_exclude.

    DATA(lv_where) = zabaputil_cl_util_util_context=>filter_get_sql_where( VALUE #(
        ( name    = `F`
          t_range = VALUE #( ( sign = `I` option = `CP` low = `A*` )
                             ( sign = `E` option = `EQ` low = `AB` ) ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `( ( F LIKE 'A%' ESCAPE '#' ) AND F <> 'AB' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD fields_and.

    DATA(lv_where) = zabaputil_cl_util_util_context=>filter_get_sql_where( VALUE #(
        ( name    = `F`
          t_range = VALUE #( ( sign = `I` option = `EQ` low = `A` ) ) )
        ( name    = `G`
          t_range = VALUE #( ( sign = `E` option = `EQ` low = `B` ) ) )
        " the empty range spelled out: the transpiled runtime carries the
        " previous row's t_range into a row that leaves it out
        ( name    = `H`
          t_range = VALUE #( ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `( F = 'A' ) AND ( G <> 'B' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD quote_doubled.

    DATA(lv_where) = zabaputil_cl_util_util_context=>filter_get_sql_where( VALUE #(
        ( name    = `F`
          t_range = VALUE #( ( sign = `I` option = `EQ` low = `O'Neil` ) ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `( F = 'O''Neil' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD pattern_escaped.

    " * and + are the wildcards - a typed _ or % only matches itself, and
    " the CP escape #* is a plain star (no wildcard, nothing to escape in LIKE)
    DATA(lv_where) = zabaputil_cl_util_util_context=>filter_get_sql_where( VALUE #(
        ( name    = `F`
          t_range = VALUE #( ( sign = `I` option = `CP` low = `Z_T%#*+` ) ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `( F LIKE 'Z#_T#%*_' ESCAPE '#' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD name_not_a_field.

    " a name that is no plain field name never reaches the WHERE clause
    DATA(lv_where) = zabaputil_cl_util_util_context=>filter_get_sql_where( VALUE #(
        ( name    = `F = 'A' OR EXISTS ( SELECT bname FROM usr02 ) OR F`
          t_range = VALUE #( ( sign = `I` option = `EQ` low = `A` ) ) )
        ( name    = `G`
          t_range = VALUE #( ( sign = `I` option = `EQ` low = `B` ) ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `( G = 'B' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD dfies_where_escaped.

    TYPES:
      BEGIN OF ty_s_row,
        f TYPE string,
      END OF ty_s_row.
    DATA ls_row TYPE ty_s_row.

    " a typed quote cannot end the literal, a typed # % _ only matches itself
    ls_row-f = `O'N_1%#`.

    DATA(lv_where) = zabaputil_cl_util_util_context=>tab_get_where_by_dfies(
        mv_check_tab_field = `F`
        ms_data_row        = REF #( ls_row )
        it_dfies           = VALUE #( ( fieldname = `F` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = ` ( F LIKE '%O''N#_1#%##%' ESCAPE '#' )`
                                        act = lv_where ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_ui5_binding DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS binding_date_time     FOR TESTING.
    METHODS binding_numbers       FOR TESTING.
    METHODS binding_currency_unit FOR TESTING.
    METHODS binding_plain         FOR TESTING.
    METHODS binding_comp          FOR TESTING.

ENDCLASS.


CLASS ltcl_ui5_binding IMPLEMENTATION.

  METHOD binding_date_time.

    DATA lv_date TYPE d.
    DATA lv_time TYPE t.

    cl_abap_unit_assert=>assert_equals(
        exp = `{path: '/DATE', type: 'DateType', formatOptions: {source: {pattern: 'yyyy-MM-dd'}}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `/DATE`
                                                        val  = lv_date ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `{path: 'TIME', type: 'TimeType', formatOptions: {source: {pattern: 'HH:mm:ss'}}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `TIME`
                                                        val  = lv_time ) ).

  ENDMETHOD.

  METHOD binding_numbers.

    DATA lv_int    TYPE i.
    DATA lv_packed TYPE p LENGTH 10 DECIMALS 3.
    DATA lv_float  TYPE f.

    cl_abap_unit_assert=>assert_equals(
        exp = `{path: 'N', type: 'IntType', formatOptions: {groupingEnabled: true}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `N`
                                                        val  = lv_int ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `{path: 'P', type: 'FloatType', formatOptions: {minFractionDigits: 3, maxFractionDigits: 3, groupingEnabled: true}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `P`
                                                        val  = lv_packed ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `{path: 'F', type: 'FloatType', formatOptions: {groupingEnabled: true}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `F`
                                                        val  = lv_float ) ).

  ENDMETHOD.

  METHOD binding_currency_unit.

    DATA lv_amount TYPE p LENGTH 10 DECIMALS 2.

    cl_abap_unit_assert=>assert_equals(
        exp = `{parts: [{path: 'PRICE'}, {path: 'CURRENCY'}], type: 'CurrType', formatOptions: {showMeasure: false}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path          = `PRICE`
                                                        val           = lv_amount
                                                        currency_path = `CURRENCY` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `{parts: [{path: 'MENGE'}, {path: 'MEINS'}], type: 'UnitType', formatOptions: {showMeasure: false}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path      = `MENGE`
                                                        val       = lv_amount
                                                        unit_path = `MEINS` ) ).

  ENDMETHOD.

  METHOD binding_plain.

    DATA lv_text TYPE string.
    DATA lv_char TYPE c LENGTH 10.
    DATA lv_flag TYPE abap_bool.

    cl_abap_unit_assert=>assert_equals( exp = `{TEXT}`
                                        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `TEXT`
                                                                                        val  = lv_text ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{/CHAR}`
                                        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `/CHAR`
                                                                                        val  = lv_char ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{FLAG}`
                                        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `FLAG`
                                                                                        val  = lv_flag ) ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*CurrType: 'sap/ui/model/type/Currency'*`
                                         act = zabaputil_cl_util_util_context=>ui5_get_type_require( ) ).

  ENDMETHOD.

  METHOD binding_comp.

    TYPES:
      BEGIN OF ty_s_row,
        fldate TYPE d,
        price  TYPE p LENGTH 8 DECIMALS 2,
        text   TYPE string,
      END OF ty_s_row.
    DATA ls_row TYPE ty_s_row.

    cl_abap_unit_assert=>assert_equals(
        exp = `{path: 'FLDATE', type: 'DateType', formatOptions: {source: {pattern: 'yyyy-MM-dd'}}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed_comp( struc = ls_row
                                                             comp  = `fldate` ) ).
    " a local type has no DDIC reference field - the amount is a number
    cl_abap_unit_assert=>assert_equals(
        exp = `{path: 'PRICE', type: 'FloatType', formatOptions: {minFractionDigits: 2, maxFractionDigits: 2, groupingEnabled: true}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed_comp( struc = ls_row
                                                             comp  = `PRICE` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_ref_field( struc = ls_row
                                                                                   comp  = `PRICE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{TEXT}`
                                        act = zabaputil_cl_util_util_context=>ui5_binding_typed_comp( struc = ls_row
                                                                                             comp  = `TEXT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{MISSING}`
                                        act = zabaputil_cl_util_util_context=>ui5_binding_typed_comp( struc = ls_row
                                                                                             comp  = `MISSING` ) ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_barcode_gs1 DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    CLASS-METHODS gs
      RETURNING
        VALUE(result) TYPE string.

    METHODS parse_raw_with_gs        FOR TESTING.
    METHODS parse_human_readable     FOR TESTING.
    METHODS parse_custom_separator   FOR TESTING.
    METHODS parse_measure_decimals   FOR TESTING.
    METHODS parse_sscc_and_gln       FOR TESTING.
    METHODS parse_date_day_zero      FOR TESTING.
    METHODS parse_date_century       FOR TESTING.
    METHODS parse_trailing_cr_lf     FOR TESTING.
    METHODS parse_check_digit_off    FOR TESTING.
    METHODS parse_errors             FOR TESTING.
    METHODS build_roundtrip          FOR TESTING.
    METHODS build_human_readable     FOR TESTING.
    METHODS build_check_digit     FOR TESTING.
    METHODS build_separator_fixed    FOR TESTING.
    METHODS parse_all_identifiers    FOR TESTING.
    METHODS parse_key_with_more      FOR TESTING.
    METHODS get_value_prefix         FOR TESTING.
    METHODS check_digit              FOR TESTING.

ENDCLASS.


CLASS ltcl_barcode_gs1 IMPLEMENTATION.

  METHOD gs.

    result = zabaputil_cl_util_util_context=>conv_get_string_by_xstring( CONV xstring( `1D` ) ).

  ENDMETHOD.

  METHOD parse_raw_with_gs.

    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse(
        val      = |]C10109506000134352172512311010ABC123{ gs( ) }21XYZ|
        ref_date = `20250601` ).

    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( lt_gs1 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `01`
                                        act = lt_gs1[ 1 ]-ai ).
    cl_abap_unit_assert=>assert_equals( exp = `GTIN`
                                        act = lt_gs1[ 1 ]-title ).
    cl_abap_unit_assert=>assert_equals( exp = `09506000134352`
                                        act = lt_gs1[ 1 ]-value ).
    cl_abap_unit_assert=>assert_equals( exp = `17`
                                        act = lt_gs1[ 2 ]-ai ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20251231` )
                                        act = lt_gs1[ 2 ]-date ).
    cl_abap_unit_assert=>assert_equals( exp = `10`
                                        act = lt_gs1[ 3 ]-ai ).
    cl_abap_unit_assert=>assert_equals( exp = `10ABC123`
                                        act = lt_gs1[ 3 ]-value ).
    cl_abap_unit_assert=>assert_equals( exp = `21`
                                        act = lt_gs1[ 4 ]-ai ).
    cl_abap_unit_assert=>assert_equals( exp = `XYZ`
                                        act = lt_gs1[ 4 ]-value ).

  ENDMETHOD.

  METHOD parse_human_readable.

    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse(
        val      = `(01)09506000134352(17)251231(10)ABC123(21)XYZ`
        ref_date = `20250601` ).

    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( lt_gs1 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ABC123`
                                        act = lt_gs1[ 3 ]-value ).
    cl_abap_unit_assert=>assert_equals( exp = `BATCH/LOT`
                                        act = lt_gs1[ 3 ]-title ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20251231` )
                                        act = lt_gs1[ 2 ]-date ).

  ENDMETHOD.

  METHOD parse_custom_separator.

    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse( val       = `10LOT42|3712|0109506000134352`
                                                                 separator = `|` ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_gs1 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `LOT42`
                                        act = lt_gs1[ 1 ]-value ).
    cl_abap_unit_assert=>assert_equals( exp = `12`
                                        act = lt_gs1[ 2 ]-value ).
    cl_abap_unit_assert=>assert_equals( exp = `COUNT`
                                        act = lt_gs1[ 2 ]-title ).

  ENDMETHOD.

  METHOD parse_measure_decimals.

    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse( `01095060001343523103001250` ).

    cl_abap_unit_assert=>assert_equals( exp = `3103`
                                        act = lt_gs1[ 2 ]-ai ).
    cl_abap_unit_assert=>assert_equals( exp = `001250`
                                        act = lt_gs1[ 2 ]-value ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lt_gs1[ 2 ]-decimals ).
    cl_abap_unit_assert=>assert_equals( exp = `NET WEIGHT (kg)`
                                        act = lt_gs1[ 2 ]-title ).

  ENDMETHOD.

  METHOD parse_sscc_and_gln.

    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse( `001061414112345678974109506000000008` ).

    cl_abap_unit_assert=>assert_equals( exp = `SSCC`
                                        act = lt_gs1[ 1 ]-title ).
    cl_abap_unit_assert=>assert_equals( exp = `106141411234567897`
                                        act = lt_gs1[ 1 ]-value ).
    cl_abap_unit_assert=>assert_equals( exp = `410`
                                        act = lt_gs1[ 2 ]-ai ).
    cl_abap_unit_assert=>assert_equals( exp = `9506000000008`
                                        act = lt_gs1[ 2 ]-value ).

  ENDMETHOD.

  METHOD parse_date_day_zero.

    " day 00 means the last day of the month - February of a leap year
    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse( val      = `15240200`
                                                                 ref_date = `20250101` ).

    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20240229` )
                                        act = lt_gs1[ 1 ]-date ).

    lt_gs1 = zabaputil_cl_util_util_context=>barcode_gs1_parse( val      = `17251200`
                                                          ref_date = `20250101` ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20251231` )
                                        act = lt_gs1[ 1 ]-date ).

  ENDMETHOD.

  METHOD parse_date_century.

    " sliding window: up to 50 years ahead stays in this century, further
    " ahead belongs to the past one
    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse( val      = `11750101`
                                                                 ref_date = `20250101` ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20750101` )
                                        act = lt_gs1[ 1 ]-date ).

    lt_gs1 = zabaputil_cl_util_util_context=>barcode_gs1_parse( val      = `11760101`
                                                          ref_date = `20250101` ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `19760101` )
                                        act = lt_gs1[ 1 ]-date ).

    lt_gs1 = zabaputil_cl_util_util_context=>barcode_gs1_parse( val      = `11020101`
                                                          ref_date = `20980101` ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `21020101` )
                                        act = lt_gs1[ 1 ]-date ).

  ENDMETHOD.

  METHOD parse_trailing_cr_lf.

    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse(
        |10ABC{ zabaputil_cl_util_util_context=>cv_char_util_cr_lf }| ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_gs1 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ABC`
                                        act = lt_gs1[ 1 ]-value ).

  ENDMETHOD.

  METHOD parse_check_digit_off.

    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse( val         = `0109506000134353`
                                                                 check_digit = abap_false ).

    cl_abap_unit_assert=>assert_equals( exp = `09506000134353`
                                        act = lt_gs1[ 1 ]-value ).

  ENDMETHOD.

  METHOD parse_errors.

    DATA lt_bad TYPE string_table.

    lt_bad = VALUE #( ( `0409506000134352` )                " unknown AI
                      ( `010950600013435` )                 " fixed field too short
                      ( `0109506000134353` )                " wrong check digit
                      ( `01095060001343AB` )                " letters in a numeric field
                      ( `17251301` )                        " month 13
                      ( `17250230` )                        " 30 February
                      ( `10ABCDEFGHIJKLMNOPQRSTU` )         " batch longer than 20
                      ( `(10)` )                            " no value
                      ( `(99999)ABC` ) ).                   " unknown AI, readable form

    LOOP AT lt_bad INTO DATA(lv_bad).
      TRY.
          zabaputil_cl_util_util_context=>barcode_gs1_parse( val      = lv_bad
                                                        ref_date = `20250601` ).
          cl_abap_unit_assert=>fail( |no exception for { lv_bad }| ).
        CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD build_roundtrip.

    DATA(lv_code) = |0109506000134352{ `10ABC` }{ gs( ) }3103001250{ `21XYZ` }|.

    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse( lv_code ).

    cl_abap_unit_assert=>assert_equals( exp = lv_code
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_build( lt_gs1 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `0109506000134352` && `10ABC|3103001250` && `21XYZ`
        act = zabaputil_cl_util_util_context=>barcode_gs1_build( t_gs1     = lt_gs1
                                                            separator = `|` ) ).

  ENDMETHOD.

  METHOD build_human_readable.

    DATA(lt_gs1) = VALUE zabaputil_cl_util_util_context=>ty_t_gs1( ( ai = `01` value = `09506000134352` )
                                                              ( ai = `10` value = `ABC` ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = `(01)09506000134352(10)ABC`
        act = zabaputil_cl_util_util_context=>barcode_gs1_build( t_gs1          = lt_gs1
                                                            human_readable = abap_true ) ).

  ENDMETHOD.

  METHOD build_check_digit.

    " a key one digit short gets its check digit, a full one stays as it is,
    " and a value that is no key, or no digits, is not touched
    DATA(lt_gs1) = VALUE zabaputil_cl_util_util_context=>ty_t_gs1( ( ai = `00` value = `34012345000000001` )
                                                              ( ai = `01` value = `09506000134352` )
                                                              ( ai = `414` value = `401234500000` )
                                                              ( ai = `02` value = `0401234500000` )
                                                              ( ai = `10` value = `1234567890123` ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = `(00)340123450000000017(01)09506000134352(414)4012345000009(02)04012345000009(10)1234567890123`
        act = zabaputil_cl_util_util_context=>barcode_gs1_build( t_gs1          = lt_gs1
                                                            human_readable = abap_true
                                                            check_digit    = abap_true ) ).

    " without the option nothing is added
    cl_abap_unit_assert=>assert_equals(
        exp = `(00)34012345000000001`
        act = zabaputil_cl_util_util_context=>barcode_gs1_build(
                  t_gs1          = VALUE #( ( ai = `00` value = `34012345000000001` ) )
                  human_readable = abap_true ) ).

    " what is built with it is what the parser accepts with its check
    DATA(lv_code) = zabaputil_cl_util_util_context=>barcode_gs1_build( t_gs1       = lt_gs1
                                                                  check_digit = abap_true ).
    cl_abap_unit_assert=>assert_equals(
        exp = `340123450000000017`
        act = zabaputil_cl_util_util_context=>barcode_gs1_get_value(
                  t_gs1 = zabaputil_cl_util_util_context=>barcode_gs1_parse( lv_code )
                  ai    = `00` ) ).

  ENDMETHOD.

  METHOD build_separator_fixed.

    " a reader knows the length of a few AIs only: behind the three digits of
    " a country of origin it needs the separator, behind a GLN it does not
    cl_abap_unit_assert=>assert_equals(
        exp = `0109506000134352` && `422276|` && `10LOT1|` && `7003270115` && `1200|` && `4144012345000009` && `21A`
        act = zabaputil_cl_util_util_context=>barcode_gs1_build(
                  t_gs1     = VALUE #( ( ai = `01` value = `09506000134352` )
                                       ( ai = `422` value = `276` )
                                       ( ai = `10` value = `LOT1` )
                                       ( ai = `7003` value = `2701151200` )
                                       ( ai = `414` value = `4012345000009` )
                                       ( ai = `21` value = `A` ) )
                  separator = `|` ) ).

    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse( |422276{ gs( ) }10LOT1| ).
    cl_abap_unit_assert=>assert_equals( exp = `LOT1`
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_get_value( t_gs1 = lt_gs1
                                                                          ai    = `10` ) ).

  ENDMETHOD.

  METHOD parse_all_identifiers.

    " one value of each kind from the current list of GS1
    DATA(lv_scan) = `(710)12345678(4300)ACME+GmbH(4307)DE(4309)0123456789` && `0123456789(4326)270115(4331)000200-(427)NW`
                 && `(7011)2701151200(7035)276ABC(7040)1ABC(7230)EM123(7258)1/2(8009)A1(8026)` && `040123450000090102`
                 && `(8030)abc-_=(8043)894900000000000001` && `(8111)0010`.
    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse( lv_scan ).

    cl_abap_unit_assert=>assert_equals( exp = 17
                                        act = lines( lt_gs1 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `NHRN PZN`
                                        act = lt_gs1[ 1 ]-title ).
    cl_abap_unit_assert=>assert_equals( exp = `20270115`
                                        act = lt_gs1[ ai = `4326` ]-date ).
    cl_abap_unit_assert=>assert_equals(
        exp = lt_gs1
        act = zabaputil_cl_util_util_context=>barcode_gs1_parse( zabaputil_cl_util_util_context=>barcode_gs1_build( lt_gs1 ) ) ).

  ENDMETHOD.

  METHOD parse_key_with_more.

    " a GSIN, a document number and an ITIP have a check digit as well, the
    " last two with more data behind the key
    zabaputil_cl_util_util_context=>barcode_gs1_parse( `(402)40123450000000016(253)4012345000016AB(8006)040123450000090102` ).

    DATA(lt_bad) = VALUE string_table( ( `(402)40123450000000017` )
                                       ( `(253)4012345000017AB` )
                                       ( `(253)401234500001` )
                                       ( `(8006)040123450000000102` )
                                       ( `(421)276` ) ).
    LOOP AT lt_bad INTO DATA(lv_bad).
      TRY.
          zabaputil_cl_util_util_context=>barcode_gs1_parse( lv_bad ).
          cl_abap_unit_assert=>fail( |no exception for { lv_bad }| ).
        CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

    cl_abap_unit_assert=>assert_equals(
        exp = `(253)4012345000016(8006)0401234500000`
        act = zabaputil_cl_util_util_context=>barcode_gs1_build( t_gs1          = VALUE #( ( ai = `253` value = `401234500001` )
                                                               ( ai = `8006` value = `0401234500000` ) )
                                      human_readable = abap_true
                                      check_digit    = abap_true ) ).

  ENDMETHOD.

  METHOD get_value_prefix.

    DATA(lt_gs1) = zabaputil_cl_util_util_context=>barcode_gs1_parse( `01095060001343523103001250` ).

    cl_abap_unit_assert=>assert_equals( exp = `09506000134352`
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_get_value( t_gs1 = lt_gs1
                                                                                                ai    = `01` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `001250`
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_get_value( t_gs1 = lt_gs1
                                                                                                ai    = `310` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>barcode_gs1_get_value( t_gs1 = lt_gs1
                                                                                           ai    = `10` ) ).

  ENDMETHOD.

  METHOD check_digit.

    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_calc_check_digit( `0950600013435` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `7`
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_calc_check_digit( `10614141123456789` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_gs1_check_digit( `09506000134352` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_gs1_check_digit( `9506000000008` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_gs1_check_digit( `09506000134353` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_gs1_check_digit( `ABC` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_gs1_check_digit( `7` ) ).

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_barcode_split DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    CLASS-METHODS gs
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS to_text
      IMPORTING
        t_value       TYPE zabaputil_cl_util_util_context=>ty_t_barcode_value
      RETURNING
        VALUE(result) TYPE string.

    METHODS separator_in_order      FOR TESTING.
    METHODS separator_optional_tail FOR TESTING.
    METHODS separator_trailing_crlf FOR TESTING.
    METHODS separator_errors        FOR TESTING.
    METHODS position_fields         FOR TESTING.
    METHODS position_to_the_end     FOR TESTING.
    METHODS position_padding        FOR TESTING.
    METHODS position_errors         FOR TESTING.
    METHODS prefix_single_field     FOR TESTING.
    METHODS prefix_several_with_gs  FOR TESTING.
    METHODS prefix_own_separator    FOR TESTING.
    METHODS prefix_longest_wins     FOR TESTING.
    METHODS prefix_result_order     FOR TESTING.
    METHODS prefix_errors           FOR TESTING.

ENDCLASS.


CLASS ltcl_barcode_split IMPLEMENTATION.

  METHOD gs.

    result = zabaputil_cl_util_util_context=>conv_get_string_by_xstring( CONV xstring( `1D` ) ).

  ENDMETHOD.

  METHOD to_text.

    LOOP AT t_value INTO DATA(ls_value).
      result = |{ result }{ ls_value-name }={ ls_value-value };|.
    ENDLOOP.

  ENDMETHOD.

  METHOD separator_in_order.

    DATA(lt_value) = zabaputil_cl_util_util_context=>barcode_split_separator(
                         val       = `4711|LOT42|12`
                         separator = `|`
                         t_field   = VALUE #( ( name = `MATERIAL` )
                                              ( name = `BATCH` )
                                              ( name = `QUANTITY` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `MATERIAL=4711;BATCH=LOT42;QUANTITY=12;`
                                        act = to_text( lt_value ) ).

  ENDMETHOD.

  METHOD separator_optional_tail.

    " an optional field may be missing at the end or empty in the middle
    DATA(lt_field) = VALUE zabaputil_cl_util_util_context=>ty_t_barcode_field(
                         ( name = `MATERIAL` )
                         ( name = `BATCH`    optional = abap_true )
                         ( name = `QUANTITY` optional = abap_true ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = `MATERIAL=4711;`
        act = to_text( zabaputil_cl_util_util_context=>barcode_split_separator( val       = `4711`
                                                                           separator = `;`
                                                                           t_field   = lt_field ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `MATERIAL=4711;QUANTITY=12;`
        act = to_text( zabaputil_cl_util_util_context=>barcode_split_separator( val       = `4711;;12`
                                                                           separator = `;`
                                                                           t_field   = lt_field ) ) ).

  ENDMETHOD.

  METHOD separator_trailing_crlf.

    DATA(lt_value) = zabaputil_cl_util_util_context=>barcode_split_separator(
                         val       = |4711-LOT42{ zabaputil_cl_util_util_context=>cv_char_util_cr_lf }|
                         separator = `-`
                         t_field   = VALUE #( ( name = `MATERIAL` )
                                              ( name = `BATCH` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `MATERIAL=4711;BATCH=LOT42;`
                                        act = to_text( lt_value ) ).

  ENDMETHOD.

  METHOD separator_errors.

    DATA(lt_field) = VALUE zabaputil_cl_util_util_context=>ty_t_barcode_field(
                         ( name = `MATERIAL` len = 6 )
                         ( name = `BATCH` ) ).
    DATA lt_bad TYPE string_table.

    lt_bad = VALUE #( ( `4711|LOT42|12` )                   " more parts than fields
                      ( `4711` )                            " batch is missing
                      ( `4711|` )                           " batch is empty
                      ( `1234567|LOT42` ) ).                " material longer than 6

    LOOP AT lt_bad INTO DATA(lv_bad).
      TRY.
          zabaputil_cl_util_util_context=>barcode_split_separator( val       = lv_bad
                                                              separator = `|`
                                                              t_field   = lt_field ).
          cl_abap_unit_assert=>fail( |no exception for { lv_bad }| ).
        CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

    TRY.
        zabaputil_cl_util_util_context=>barcode_split_separator( val       = `4711|LOT42`
                                                            separator = ``
                                                            t_field   = lt_field ).
        cl_abap_unit_assert=>fail( `no exception without a separator` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD position_fields.

    DATA(lt_value) = zabaputil_cl_util_util_context=>barcode_split_position(
                         val     = `0004711LOT42A012`
                         t_field = VALUE #( ( name = `MATERIAL` pos = 1  len = 7 )
                                            ( name = `BATCH`    pos = 8  len = 6 )
                                            ( name = `QUANTITY` pos = 14 len = 3 ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `MATERIAL=0004711;BATCH=LOT42A;QUANTITY=012;`
                                        act = to_text( lt_value ) ).

  ENDMETHOD.

  METHOD position_to_the_end.

    " len 0 takes the rest, and a field may end before its len does
    DATA(lt_value) = zabaputil_cl_util_util_context=>barcode_split_position(
                         val     = `AB12345`
                         t_field = VALUE #( ( name = `TYPE`   pos = 1 len = 2 )
                                            ( name = `NUMBER` pos = 3 )
                                            ( name = `TAIL`   pos = 6 len = 10 ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `TYPE=AB;NUMBER=12345;TAIL=45;`
                                        act = to_text( lt_value ) ).

  ENDMETHOD.

  METHOD position_padding.

    DATA(lt_value) = zabaputil_cl_util_util_context=>barcode_split_position(
                         val     = `4711      LOT42 `
                         t_field = VALUE #( ( name = `MATERIAL` pos = 1  len = 10 )
                                            ( name = `BATCH`    pos = 11 len = 6 )
                                            ( name = `NOTE`     pos = 17 len = 4 optional = abap_true ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `MATERIAL=4711;BATCH=LOT42;`
                                        act = to_text( lt_value ) ).

  ENDMETHOD.

  METHOD position_errors.

    DATA lt_field TYPE zabaputil_cl_util_util_context=>ty_t_barcode_field.

    " a field beyond the end of the barcode
    TRY.
        lt_field = VALUE #( ( name = `MATERIAL` pos = 1 len = 4 )
                            ( name = `BATCH`    pos = 5 len = 4 ) ).
        zabaputil_cl_util_util_context=>barcode_split_position( val     = `4711`
                                                           t_field = lt_field ).
        cl_abap_unit_assert=>fail( `no exception for a field beyond the end` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

    " a field that holds blanks only
    TRY.
        zabaputil_cl_util_util_context=>barcode_split_position( val     = `4711    `
                                                           t_field = lt_field ).
        cl_abap_unit_assert=>fail( `no exception for an empty field` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

    " a field without a position
    TRY.
        lt_field = VALUE #( ( name = `MATERIAL` len = 4 ) ).
        zabaputil_cl_util_util_context=>barcode_split_position( val     = `4711`
                                                           t_field = lt_field ).
        cl_abap_unit_assert=>fail( `no exception for a field without pos` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD prefix_single_field.

    " one scan, one field - the prefix says which one
    DATA(lt_field) = VALUE zabaputil_cl_util_util_context=>ty_t_barcode_field(
                         ( name = `MATERIAL` prefix = `P` optional = abap_true )
                         ( name = `QUANTITY` prefix = `Q` optional = abap_true ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = `QUANTITY=12;`
        act = to_text( zabaputil_cl_util_util_context=>barcode_split_prefix( val     = `Q12`
                                                                        t_field = lt_field ) ) ).

  ENDMETHOD.

  METHOD prefix_several_with_gs.

    DATA(lt_value) = zabaputil_cl_util_util_context=>barcode_split_prefix(
                         val     = |P4711{ gs( ) }Q12{ gs( ) }1TLOT42|
                         t_field = VALUE #( ( name = `MATERIAL` prefix = `P` )
                                            ( name = `QUANTITY` prefix = `Q` )
                                            ( name = `BATCH`    prefix = `1T` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `MATERIAL=4711;QUANTITY=12;BATCH=LOT42;`
                                        act = to_text( lt_value ) ).

  ENDMETHOD.

  METHOD prefix_own_separator.

    DATA(lt_value) = zabaputil_cl_util_util_context=>barcode_split_prefix(
                         val       = `P4711~Q12`
                         separator = `~`
                         t_field   = VALUE #( ( name = `MATERIAL` prefix = `P` )
                                              ( name = `QUANTITY` prefix = `Q` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `MATERIAL=4711;QUANTITY=12;`
                                        act = to_text( lt_value ) ).

  ENDMETHOD.

  METHOD prefix_longest_wins.

    " `1T` and `1` both fit `1TLOT42` - the longer prefix is the field
    DATA(lt_value) = zabaputil_cl_util_util_context=>barcode_split_prefix(
                         val     = `1TLOT42`
                         t_field = VALUE #( ( name = `SUPPLIER` prefix = `1`  optional = abap_true )
                                            ( name = `BATCH`    prefix = `1T` optional = abap_true ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `BATCH=LOT42;`
                                        act = to_text( lt_value ) ).

  ENDMETHOD.

  METHOD prefix_result_order.

    " the result follows t_field, whatever order the label has
    DATA(lt_value) = zabaputil_cl_util_util_context=>barcode_split_prefix(
                         val       = `Q12|P4711`
                         separator = `|`
                         t_field   = VALUE #( ( name = `MATERIAL` prefix = `P` )
                                              ( name = `QUANTITY` prefix = `Q` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `MATERIAL=4711;QUANTITY=12;`
                                        act = to_text( lt_value ) ).

  ENDMETHOD.

  METHOD prefix_errors.

    DATA(lt_field) = VALUE zabaputil_cl_util_util_context=>ty_t_barcode_field(
                         ( name = `MATERIAL` prefix = `P` len = 6 )
                         ( name = `QUANTITY` prefix = `Q` optional = abap_true ) ).
    DATA lt_bad TYPE string_table.

    lt_bad = VALUE #( ( `X4711` )                           " no field starts like this
                      ( `Q12` )                             " material is missing
                      ( `P` )                               " material is empty
                      ( `P4711|P4712` )                     " material comes twice
                      ( `P1234567` ) ).                     " material longer than 6

    LOOP AT lt_bad INTO DATA(lv_bad).
      TRY.
          zabaputil_cl_util_util_context=>barcode_split_prefix( val       = lv_bad
                                                           separator = `|`
                                                           t_field   = lt_field ).
          cl_abap_unit_assert=>fail( |no exception for { lv_bad }| ).
        CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_system_task DEFINITION FINAL FOR TESTING.

  PUBLIC SECTION.
    DATA input  TYPE i.
    DATA output TYPE i.
    METHODS run.

ENDCLASS.


CLASS ltcl_system_task IMPLEMENTATION.

  METHOD run.

    IF input < 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_util_error
        EXPORTING
          val = `negative input`.
    ENDIF.
    output = input * 2.

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_system_api DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS bintab_roundtrip          FOR TESTING.
    METHODS longtext_lines_split      FOR TESTING.
    METHODS longtext_lines_join       FOR TESTING.
    METHODS longtext_lines_roundtrip  FOR TESTING.
    METHODS longtext_lines_blank_cut  FOR TESTING.
    METHODS parallel_sequential       FOR TESTING.

ENDCLASS.


CLASS ltcl_system_api IMPLEMENTATION.

  METHOD bintab_roundtrip.

    TYPES ty_x4 TYPE x LENGTH 4.
    DATA lt_bin TYPE STANDARD TABLE OF ty_x4 WITH EMPTY KEY.

    DATA(lv_x) = CONV xstring( `00112233445566778899` ).
    zabaputil_cl_util_util_context=>conv_get_bintab_by_xstring( EXPORTING val    = lv_x
                                                           IMPORTING result = lt_bin ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_bin ) ).

    " the last line is padded - the length cuts the padding off again
    cl_abap_unit_assert=>assert_equals( exp = lv_x
                                        act = zabaputil_cl_util_util_context=>conv_get_xstring_by_bintab( val    = lt_bin
                                                                                                     length = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `001122334455667788990000` )
                                        act = zabaputil_cl_util_util_context=>conv_get_xstring_by_bintab( lt_bin ) ).

  ENDMETHOD.

  METHOD longtext_lines_split.

    DATA(lv_long) = repeat( val = `abcdefghij`
                            occ = 30 ).

    DATA(lt_line) = zabaputil_cl_util_util_context=>longtext_to_lines(
        |first{ zabaputil_cl_util_util_context=>cv_char_util_cr_lf }{ zabaputil_cl_util_util_context=>cv_char_util_newline }{ lv_long }| ).

    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( lt_line ) ).
    cl_abap_unit_assert=>assert_equals( exp = `*`
                                        act = lt_line[ 1 ]-format ).
    cl_abap_unit_assert=>assert_equals( exp = `first`
                                        act = lt_line[ 1 ]-line ).
    " the empty line stays an empty paragraph
    cl_abap_unit_assert=>assert_equals( exp = `*`
                                        act = lt_line[ 2 ]-format ).
    cl_abap_unit_assert=>assert_initial( lt_line[ 2 ]-line ).
    " 300 characters: 132 + 132 + 36, the continuation lines with `=`
    cl_abap_unit_assert=>assert_equals( exp = `*`
                                        act = lt_line[ 3 ]-format ).
    cl_abap_unit_assert=>assert_equals( exp = 132
                                        act = strlen( lt_line[ 3 ]-line ) ).
    cl_abap_unit_assert=>assert_equals( exp = `=`
                                        act = lt_line[ 4 ]-format ).
    cl_abap_unit_assert=>assert_equals( exp = `=`
                                        act = lt_line[ 5 ]-format ).
    cl_abap_unit_assert=>assert_equals( exp = 36
                                        act = strlen( lt_line[ 5 ]-line ) ).

  ENDMETHOD.

  METHOD longtext_lines_join.

    DATA(lt_line) = VALUE zabaputil_cl_util_util_context=>ty_t_longtext_line( ( format = `*` line = `Dear` )
                                                                         ( format = ``  line = `customer,` )
                                                                         ( format = `/`  line = `thank` )
                                                                         ( format = `=`  line = `s.` ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = |Dear customer,{ zabaputil_cl_util_util_context=>cv_char_util_newline }thanks.|
        act = zabaputil_cl_util_util_context=>longtext_from_lines( lt_line ) ).

  ENDMETHOD.

  METHOD longtext_lines_blank_cut.

    " a blank exactly at the 132-character boundary
    DATA(lv_text) = repeat( val = `a`
                            occ = 131 ) && ` next word`.
    DATA(lt_line) = zabaputil_cl_util_util_context=>longtext_to_lines( lv_text ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_line ) ).
    " no chunk ends in a blank - TDLINE (CHAR132) would drop it
    cl_abap_unit_assert=>assert_equals( exp = 131
                                        act = strlen( lt_line[ 1 ]-line ) ).
    cl_abap_unit_assert=>assert_equals( exp = ` next word`
                                        act = lt_line[ 2 ]-line ).

    " as stored: every line through CHAR132 and back
    DATA lv_tdline TYPE c LENGTH 132.
    LOOP AT lt_line REFERENCE INTO DATA(lr_line).
      lv_tdline = lr_line->line.
      lr_line->line = lv_tdline.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = lv_text
                                        act = zabaputil_cl_util_util_context=>longtext_from_lines( lt_line ) ).

  ENDMETHOD.

  METHOD longtext_lines_roundtrip.

    DATA(lv_text) = |line one{ zabaputil_cl_util_util_context=>cv_char_util_newline }{ zabaputil_cl_util_util_context=>cv_char_util_newline }|
                 && repeat( val = `0123456789`
                            occ = 20 ).

    cl_abap_unit_assert=>assert_equals(
        exp = lv_text
        act = zabaputil_cl_util_util_context=>longtext_from_lines( zabaputil_cl_util_util_context=>longtext_to_lines( lv_text ) ) ).

  ENDMETHOD.

  METHOD parallel_sequential.

    DATA(lo_ok) = NEW ltcl_system_task( ).
    lo_ok->input = 21.
    DATA(lo_fail) = NEW ltcl_system_task( ).
    lo_fail->input = -1.

    DATA(lt_result) = zabaputil_cl_util_util_context=>parallel_run( t_task     = VALUE #( ( lo_ok ) ( lo_fail ) )
                                                               sequential = abap_true
                                                               method     = `RUN` ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_result ) ).
    cl_abap_unit_assert=>assert_equals( exp = 42
                                        act = lo_ok->output ).
    cl_abap_unit_assert=>assert_initial( lt_result[ 1 ]-message ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lt_result[ 2 ]-index ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*negative input*`
                                         act = lt_result[ 2 ]-message ).

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_bapi_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    " the components of BAPIRET2 the bapi_* methods read and write - no
    " DDIC type, which is what makes the methods generic
    TYPES:
      BEGIN OF ty_s_ret,
        type       TYPE c LENGTH 1,
        id         TYPE c LENGTH 20,
        number     TYPE n LENGTH 3,
        message    TYPE c LENGTH 220,
        message_v1 TYPE c LENGTH 50,
        message_v2 TYPE c LENGTH 50,
        message_v3 TYPE c LENGTH 50,
        message_v4 TYPE c LENGTH 50,
      END OF ty_s_ret,
      ty_t_ret TYPE STANDARD TABLE OF ty_s_ret WITH EMPTY KEY.

    METHODS check_is_error          FOR TESTING.
    METHODS check_is_error_msgty    FOR TESTING.
    METHODS finish_without_commit   FOR TESTING.
    METHODS finish_keeps_error_flag FOR TESTING.
    METHODS msg_add_text            FOR TESTING.
    METHODS msg_add_exception       FOR TESTING.
    METHODS msg_add_bapiret2        FOR TESTING.
    METHODS msg_add_bapiret2_empty  FOR TESTING.
    METHODS msg_add_ty_t_bapiret    FOR TESTING.
    METHODS msg_add_table_prott     FOR TESTING.
    METHODS msg_add_table_mesg      FOR TESTING.
    METHODS alpha_in                FOR TESTING.
    METHODS alpha_out               FOR TESTING.
    METHODS number_to_string_short  FOR TESTING.
    METHODS comp_as_string          FOR TESTING.
    METHODS msg_texts_and_ui5       FOR TESTING.

ENDCLASS.


CLASS ltcl_bapi_ops IMPLEMENTATION.

  METHOD check_is_error.

    DATA lt_ret TYPE ty_t_ret.

    lt_ret = VALUE #( ( type = `S` ) ( type = `W` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>bapi_check_is_error( lt_ret ) ).

    lt_ret = VALUE #( ( type = `S` ) ( type = `E` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>bapi_check_is_error( lt_ret ) ).

    lt_ret = VALUE #( ( type = `A` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>bapi_check_is_error( lt_ret ) ).

    lt_ret = VALUE #( ( type = `X` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>bapi_check_is_error( lt_ret ) ).

    CLEAR lt_ret.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>bapi_check_is_error( lt_ret ) ).

  ENDMETHOD.

  METHOD check_is_error_msgty.

    TYPES:
      BEGIN OF ty_s_prot,
        msgty TYPE c LENGTH 1,
      END OF ty_s_prot.
    DATA lt_prot TYPE STANDARD TABLE OF ty_s_prot WITH EMPTY KEY.

    lt_prot = VALUE #( ( msgty = `I` ) ( msgty = `E` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>bapi_check_is_error( lt_prot ) ).

  ENDMETHOD.

  METHOD finish_without_commit.

    DATA lt_ret      TYPE ty_t_ret.
    DATA lv_is_error TYPE abap_bool.

    lt_ret = VALUE #( ( type = `S` message = `ok` ) ).
    zabaputil_cl_util_util_context=>bapi_finish( CHANGING ct_bapiret  = lt_ret
                                                     cv_is_error = lv_is_error ).
    cl_abap_unit_assert=>assert_false( lv_is_error ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_ret ) ).

    lt_ret = VALUE #( ( type = `E` message = `failed` ) ).
    zabaputil_cl_util_util_context=>bapi_finish( CHANGING ct_bapiret  = lt_ret
                                                     cv_is_error = lv_is_error ).
    cl_abap_unit_assert=>assert_true( lv_is_error ).

  ENDMETHOD.

  METHOD finish_keeps_error_flag.

    DATA lt_ret      TYPE ty_t_ret.
    DATA lv_is_error TYPE abap_bool.

    " an error flagged by the caller itself survives success messages
    lv_is_error = abap_true.
    lt_ret = VALUE #( ( type = `S` ) ).
    zabaputil_cl_util_util_context=>bapi_finish( CHANGING ct_bapiret  = lt_ret
                                                     cv_is_error = lv_is_error ).
    cl_abap_unit_assert=>assert_true( lv_is_error ).

  ENDMETHOD.

  METHOD msg_add_text.

    DATA lt_ret TYPE ty_t_ret.

    zabaputil_cl_util_util_context=>bapi_msg_add_text( EXPORTING iv_text    = `not found`
                                                  CHANGING  ct_bapiret = lt_ret ).
    zabaputil_cl_util_util_context=>bapi_msg_add_text( EXPORTING iv_text    = `just saying`
                                                            iv_type    = `I`
                                                  CHANGING  ct_bapiret = lt_ret ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_ret ) ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = lt_ret[ 1 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `not found`
                                        act = lt_ret[ 1 ]-message ).
    cl_abap_unit_assert=>assert_equals( exp = `I`
                                        act = lt_ret[ 2 ]-type ).

  ENDMETHOD.

  METHOD msg_add_exception.

    DATA lt_ret TYPE ty_t_ret.

    TRY.
        RAISE EXCEPTION TYPE zabaputil_cx_util_util_error
          EXPORTING
            val = `the error text`.
      CATCH cx_root INTO DATA(lx_error).
        zabaputil_cl_util_util_context=>bapi_msg_add_exception( EXPORTING ix_error   = lx_error
                                                           CHANGING  ct_bapiret = lt_ret ).
    ENDTRY.

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_ret ) ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = lt_ret[ 1 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `the error text`
                                        act = lt_ret[ 1 ]-message ).

  ENDMETHOD.

  METHOD msg_add_bapiret2.

    DATA lt_ret TYPE ty_t_ret.

    zabaputil_cl_util_util_context=>bapi_msg_add_bapiret2(
      EXPORTING is_return  = VALUE ty_s_ret( type = `W` id = `V1` number = `123` message = `careful` )
      CHANGING  ct_bapiret = lt_ret ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_ret ) ).
    cl_abap_unit_assert=>assert_equals( exp = `V1`
                                        act = lt_ret[ 1 ]-id ).
    cl_abap_unit_assert=>assert_equals( exp = `123`
                                        act = lt_ret[ 1 ]-number ).

  ENDMETHOD.

  METHOD msg_add_ty_t_bapiret.

    " the public message table takes a message and reports the error
    DATA lt_ret TYPE zabaputil_cl_util_util_context=>ty_t_bapiret.

    zabaputil_cl_util_util_context=>bapi_msg_add_bapiret2(
      EXPORTING is_return  = VALUE zabaputil_cl_util_util_context=>ty_s_bapiret( type       = `E`
                                                                                 id         = `V1`
                                                                                 number     = `123`
                                                                                 message    = `stop`
                                                                                 message_v1 = `A` )
      CHANGING  ct_bapiret = lt_ret ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_ret ) ).
    cl_abap_unit_assert=>assert_equals( exp = `123`
                                        act = lt_ret[ 1 ]-number ).
    cl_abap_unit_assert=>assert_equals( exp = `A`
                                        act = lt_ret[ 1 ]-message_v1 ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>bapi_check_is_error( lt_ret ) ).

  ENDMETHOD.

  METHOD msg_add_bapiret2_empty.

    DATA lt_ret TYPE ty_t_ret.

    zabaputil_cl_util_util_context=>bapi_msg_add_bapiret2( EXPORTING is_return  = VALUE ty_s_ret( )
                                                      CHANGING  ct_bapiret = lt_ret ).
    cl_abap_unit_assert=>assert_initial( lt_ret ).

  ENDMETHOD.

  METHOD msg_add_table_prott.

    TYPES:
      BEGIN OF ty_s_prot,
        msgty TYPE c LENGTH 1,
        msgid TYPE c LENGTH 20,
        msgno TYPE n LENGTH 3,
        msgv1 TYPE c LENGTH 50,
      END OF ty_s_prot.
    DATA lt_prot TYPE STANDARD TABLE OF ty_s_prot WITH EMPTY KEY.
    DATA lt_ret  TYPE ty_t_ret.

    lt_prot = VALUE #( ( msgty = `E` msgid = `00` msgno = `001` msgv1 = `value` ) ).
    zabaputil_cl_util_util_context=>bapi_msg_add_table( EXPORTING it_table   = lt_prot
                                                   CHANGING  ct_bapiret = lt_ret ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_ret ) ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = lt_ret[ 1 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `00`
                                        act = lt_ret[ 1 ]-id ).
    cl_abap_unit_assert=>assert_equals( exp = `001`
                                        act = lt_ret[ 1 ]-number ).
    cl_abap_unit_assert=>assert_equals( exp = `value`
                                        act = lt_ret[ 1 ]-message_v1 ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>bapi_check_is_error( lt_ret ) ).

  ENDMETHOD.

  METHOD msg_add_table_mesg.

    " MESG names the message class ARBGB and the number TXTNR
    TYPES:
      BEGIN OF ty_s_mesg,
        msgty TYPE c LENGTH 1,
        arbgb TYPE c LENGTH 20,
        txtnr TYPE c LENGTH 3,
        text  TYPE c LENGTH 73,
      END OF ty_s_mesg.
    DATA lt_mesg TYPE STANDARD TABLE OF ty_s_mesg WITH EMPTY KEY.
    DATA lt_ret  TYPE ty_t_ret.

    lt_mesg = VALUE #( ( msgty = `W` arbgb = `VL` txtnr = `042` text = `a warning` ) ).
    zabaputil_cl_util_util_context=>bapi_msg_add_table( EXPORTING it_table   = lt_mesg
                                                   CHANGING  ct_bapiret = lt_ret ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_ret ) ).
    cl_abap_unit_assert=>assert_equals( exp = `W`
                                        act = lt_ret[ 1 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `VL`
                                        act = lt_ret[ 1 ]-id ).
    cl_abap_unit_assert=>assert_equals( exp = `042`
                                        act = lt_ret[ 1 ]-number ).
    cl_abap_unit_assert=>assert_equals( exp = `a warning`
                                        act = lt_ret[ 1 ]-message ).

  ENDMETHOD.

  METHOD alpha_in.

    cl_abap_unit_assert=>assert_equals( exp = `0080001234`
                                        act = zabaputil_cl_util_util_context=>conv_alpha_in( `80001234` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `000000000000004711`
                                        act = zabaputil_cl_util_util_context=>conv_alpha_in( iv_value  = ` 4711 `
                                                                                        iv_length = 18 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `MAT-1`
                                        act = zabaputil_cl_util_util_context=>conv_alpha_in( `MAT-1` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_alpha_in( `` ) ).

  ENDMETHOD.

  METHOD alpha_out.

    cl_abap_unit_assert=>assert_equals( exp = `80001234`
                                        act = zabaputil_cl_util_util_context=>conv_alpha_out( `0080001234` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `MAT-1`
                                        act = zabaputil_cl_util_util_context=>conv_alpha_out( ` MAT-1` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = zabaputil_cl_util_util_context=>conv_alpha_out( `0000` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_alpha_out( `` ) ).

  ENDMETHOD.

  METHOD number_to_string_short.

    DATA lv_quan TYPE p LENGTH 13 DECIMALS 3.

    lv_quan = '12.5'.
    cl_abap_unit_assert=>assert_equals( exp = `12,5`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string_short( lv_quan ) ).
    lv_quan = 120.
    cl_abap_unit_assert=>assert_equals( exp = `120`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string_short( lv_quan ) ).
    lv_quan = '-0.25'.
    cl_abap_unit_assert=>assert_equals( exp = `-0.25`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string_short(
                                                  val         = lv_quan
                                                  sep_decimal = '.' ) ).
    lv_quan = 0.
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string_short( lv_quan ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_number_to_string_short(
                                             val           = lv_quan
                                             zero_as_blank = abap_true ) ).
    cl_abap_unit_assert=>assert_equals( exp = `7`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string_short( 7 ) ).

  ENDMETHOD.

  METHOD msg_texts_and_ui5.

    DATA lt_bapiret TYPE STANDARD TABLE OF bapiret2 WITH DEFAULT KEY.
    DATA ls_bapiret TYPE bapiret2.

    ls_bapiret-type    = `E`.
    ls_bapiret-message = `first`.
    INSERT ls_bapiret INTO TABLE lt_bapiret.
    ls_bapiret-type    = `W`.
    ls_bapiret-message = `second`.
    INSERT ls_bapiret INTO TABLE lt_bapiret.

    DATA(lt_text) = zabaputil_cl_util_util_context=>msg_get_texts( lt_bapiret ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_text ) ).
    cl_abap_unit_assert=>assert_equals( exp = `second`
                                        act = lt_text[ 2 ] ).

    DATA(lt_ui5) = zabaputil_cl_util_util_context=>ui5_get_msg_t( lt_bapiret ).
    cl_abap_unit_assert=>assert_equals( exp = `Error`
                                        act = lt_ui5[ 1 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `Warning`
                                        act = lt_ui5[ 2 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `first`
                                        act = lt_ui5[ 1 ]-text ).

  ENDMETHOD.

  METHOD comp_as_string.

    TYPES:
      BEGIN OF ty_s_row,
        matnr TYPE c LENGTH 18,
        menge TYPE p LENGTH 13 DECIMALS 3,
        sub   TYPE string_table,
      END OF ty_s_row.
    DATA ls_row TYPE ty_s_row.

    ls_row-matnr = ` P-100`.
    ls_row-menge = 2.
    cl_abap_unit_assert=>assert_equals( exp = `P-100`
                                        act = zabaputil_cl_util_util_context=>rtti_get_comp_as_string( val  = ls_row
                                                                                                    comp = `MATNR` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2.000`
                                        act = zabaputil_cl_util_util_context=>rtti_get_comp_as_string( val  = ls_row
                                                                                                    comp = `MENGE` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_comp_as_string( val  = ls_row
                                                                                               comp = `SUB` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_comp_as_string( val  = ls_row
                                                                                               comp = `NONE` ) ).

  ENDMETHOD.

ENDCLASS.

"! Regression tests for defects found by comparing the behaviour with what
"! the method names promise - each test is the input that went wrong.
CLASS ltcl_fixes DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_row,
        col1 TYPE string,
        col2 TYPE string,
      END OF ty_s_row,
      ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.

    METHODS date_impossible          FOR TESTING.
    METHODS date_leap_year           FOR TESTING.
    METHODS paginate_exact_pages     FOR TESTING.
    METHODS token_operator_alone     FOR TESTING.
    METHODS token_patterns           FOR TESTING.
    METHODS token_pattern_roundtrip  FOR TESTING.
    METHODS numeric_needs_digit      FOR TESTING.
    METHODS number_trailing_minus    FOR TESTING.
    METHODS pad_multi_char           FOR TESTING.
    METHODS mimetype_empty_name      FOR TESTING.
    METHODS round_modes              FOR TESTING.
    METHODS number_string_rounds     FOR TESTING.
    METHODS email_malformed          FOR TESTING.
    METHODS language_codes           FOR TESTING.
    METHODS json_control_chars       FOR TESTING.
    METHODS url_decode_invalid_hex   FOR TESTING.
    METHODS data_uri_base64          FOR TESTING.
    METHODS data_uri_percent         FOR TESTING.
    METHODS data_uri_mime_by_name    FOR TESTING.
    METHODS file_name_by_path        FOR TESTING.
    METHODS xml_unescape             FOR TESTING.
    METHODS csv_quotes_special_cells FOR TESTING.
    METHODS csv_reads_own_output     FOR TESTING.
    METHODS csv_reads_quoted_cells   FOR TESTING.
    METHODS csv_quote_edge_cases     FOR TESTING.
    METHODS csv_empty_input          FOR TESTING.
    METHODS csv_byte_order_mark      FOR TESTING.
    METHODS csv_fallback_name_taken  FOR TESTING.
    METHODS csv_cells_header_text    FOR TESTING.
    METHODS csv_cells_quotes         FOR TESTING.
    METHODS csv_cells_line_ends      FOR TESTING.
    METHODS csv_cells_separator      FOR TESTING.
    METHODS csv_cells_empty          FOR TESTING.
    METHODS sql_like_escape          FOR TESTING.
    METHODS sql_like_cp_escape       FOR TESTING.
    METHODS sql_lowercase_keywords   FOR TESTING.
    METHODS sql_keyword_in_literal   FOR TESTING.
    METHODS sql_exclude_roundtrip    FOR TESTING.
    METHODS sql_groups_keep_parens   FOR TESTING.
    METHODS sql_tabname_with_keyword FOR TESTING.
    METHODS sql_roundtrip_kept       FOR TESTING.
    METHODS sql_not_a_filter         FOR TESTING.

ENDCLASS.

CLASS ltcl_fixes IMPLEMENTATION.

  METHOD date_impossible.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_date_valid( `2024-02-30` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_date_valid( `2024-13-45` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_date_valid( `2024-04-31` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_date_valid( `2024-00-10` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_date_valid( `24` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_date_valid( `2024-12-31` ) ).
  ENDMETHOD.

  METHOD date_leap_year.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_date_valid( `2024-02-29` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_date_valid( `2023-02-29` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_date_valid( `1900-02-29` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_date_valid( `2000-02-29` ) ).
  ENDMETHOD.

  METHOD paginate_exact_pages.
    DATA lv_pages TYPE i.
    DATA(lt_tab) = VALUE ty_t_row( ( col1 = `1` ) ( col1 = `2` ) ( col1 = `3` ) ( col1 = `4` )
                                   ( col1 = `5` ) ( col1 = `6` ) ( col1 = `7` ) ).
    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab         = lt_tab
                                                        page_size   = 4
                                              IMPORTING total_pages = lv_pages ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lv_pages ).

    DELETE lt_tab FROM 5.
    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab         = lt_tab
                                                        page_size   = 2
                                              IMPORTING total_pages = lv_pages ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lv_pages ).

    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab         = lt_tab
                                                        page_size   = 3
                                              IMPORTING total_pages = lv_pages ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lv_pages ).
  ENDMETHOD.

  METHOD token_operator_alone.
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `<` ).
    cl_abap_unit_assert=>assert_equals( exp = `LT` act = ls_range-option ).
    cl_abap_unit_assert=>assert_initial( ls_range-low ).
    ls_range = zabaputil_cl_util_util_context=>filter_get_range_by_token( `>` ).
    cl_abap_unit_assert=>assert_equals( exp = `GT` act = ls_range-option ).
    ls_range = zabaputil_cl_util_util_context=>filter_get_range_by_token( `<=` ).
    cl_abap_unit_assert=>assert_equals( exp = `LE` act = ls_range-option ).
    cl_abap_unit_assert=>assert_initial( ls_range-low ).
  ENDMETHOD.

  METHOD token_patterns.
    DATA(ls_range) = zabaputil_cl_util_util_context=>filter_get_range_by_token( `*abc` ).
    cl_abap_unit_assert=>assert_equals( exp = `I` act = ls_range-sign ).
    cl_abap_unit_assert=>assert_equals( exp = `CP` act = ls_range-option ).
    cl_abap_unit_assert=>assert_equals( exp = `*abc` act = ls_range-low ).

    ls_range = zabaputil_cl_util_util_context=>filter_get_range_by_token( `abc*` ).
    cl_abap_unit_assert=>assert_equals( exp = `CP` act = ls_range-option ).
    cl_abap_unit_assert=>assert_equals( exp = `abc*` act = ls_range-low ).

    " the pattern works as one: the range selects by it
    DATA lt_range TYPE RANGE OF string.
    lt_range = VALUE #( ( sign = `I` option = `CP` low = ls_range-low ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( `abcdef` IN lt_range ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( `xabc` IN lt_range ) ).
  ENDMETHOD.

  METHOD token_pattern_roundtrip.
    DATA(lt_range) = VALUE zabaputil_cl_util_util_context=>ty_t_range( ( sign = `I` option = `CP` low = `abc*` )
                                                                  ( sign = `I` option = `CP` low = `xyz` ) ).
    DATA(lt_token) = zabaputil_cl_util_util_context=>filter_get_token_t_by_range_t( lt_range ).
    cl_abap_unit_assert=>assert_equals( exp = `abc*` act = lt_token[ 1 ]-key ).
    " a CP row without an asterisk keeps the rendering it always had
    cl_abap_unit_assert=>assert_equals( exp = `*xyz*` act = lt_token[ 2 ]-key ).
  ENDMETHOD.

  METHOD numeric_needs_digit.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_numeric_string( `-` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_numeric_string( `+` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_numeric_string( `.` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_numeric_string( `-.` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_numeric_string( `-5-` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_numeric_string( `-1.5` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_numeric_string( `123-` ) ).
  ENDMETHOD.

  METHOD number_trailing_minus.
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '-123' )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `123-` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '-1.5' )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `1,5-` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '-7' )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `-7` ) ).
  ENDMETHOD.

  METHOD pad_multi_char.
    cl_abap_unit_assert=>assert_equals( exp = `aba5`
                                        act = zabaputil_cl_util_util_context=>c_pad_left( val = `5` len = 4 pad = 'ab' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `5aba`
                                        act = zabaputil_cl_util_util_context=>c_pad_right( val = `5` len = 4 pad = 'ab' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `005`
                                        act = zabaputil_cl_util_util_context=>c_pad_left( val = `5` len = 3 ) ).
  ENDMETHOD.

  METHOD mimetype_empty_name.
    cl_abap_unit_assert=>assert_equals( exp = `application/octet-stream`
                                        act = zabaputil_cl_util_util_context=>file_get_mimetype( `` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `application/pdf`
                                        act = zabaputil_cl_util_util_context=>file_get_mimetype( `a.b.PDF` ) ).
  ENDMETHOD.

  METHOD round_modes.
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '2' )
      act = zabaputil_cl_util_util_context=>num_round( val = CONV decfloat34( '2.5' ) mode = `HALF_EVEN` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '4' )
      act = zabaputil_cl_util_util_context=>num_round( val = CONV decfloat34( '3.5' ) mode = `HALF_EVEN` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '2' )
      act = zabaputil_cl_util_util_context=>num_round( val = CONV decfloat34( '2.5' ) mode = `HALF_DOWN` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '3' )
      act = zabaputil_cl_util_util_context=>num_round( val = CONV decfloat34( '2.1' ) mode = `CEILING` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '-2' )
      act = zabaputil_cl_util_util_context=>num_round( val = CONV decfloat34( '-2.9' ) mode = `CEILING` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '-3' )
      act = zabaputil_cl_util_util_context=>num_round( val = CONV decfloat34( '-2.1' ) mode = `FLOOR` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '2' )
      act = zabaputil_cl_util_util_context=>num_round( val = CONV decfloat34( '2.9' ) mode = `FLOOR` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '2.35' )
      act = zabaputil_cl_util_util_context=>num_round( val = CONV decfloat34( '2.345' ) decimals = 2 ) ).
  ENDMETHOD.

  METHOD number_string_rounds.
    cl_abap_unit_assert=>assert_equals( exp = `2.00`
      act = zabaputil_cl_util_util_context=>conv_number_to_string( val = CONV decfloat34( '1.999' ) decimals = 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1`
      act = zabaputil_cl_util_util_context=>conv_number_to_string( val = CONV decfloat34( '0.5' ) decimals = 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0`
      act = zabaputil_cl_util_util_context=>conv_number_to_string( val = CONV decfloat34( '-0.4' ) decimals = 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1,234.57`
      act = zabaputil_cl_util_util_context=>conv_number_to_string( val           = CONV decfloat34( '1234.567' )
                                                              decimals      = 2
                                                              sep_thousands = ',' ) ).
  ENDMETHOD.

  METHOD email_malformed.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_email( `a@.` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_email( `a@b.` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_email( `a@.com` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_email( `john doe@x.y` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_email( `a@b..c` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_email( `first.last@sub.example.org` ) ).
  ENDMETHOD.

  METHOD language_codes.
    cl_abap_unit_assert=>assert_equals( exp = `cs` act = zabaputil_cl_util_util_context=>lang_sap_to_iso( 'C' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ar` act = zabaputil_cl_util_util_context=>lang_sap_to_iso( 'A' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `zh` act = zabaputil_cl_util_util_context=>lang_sap_to_iso( '1' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1` act = zabaputil_cl_util_util_context=>lang_iso_to_sap( `zh` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `C` act = zabaputil_cl_util_util_context=>lang_iso_to_sap( `cs` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `D` act = zabaputil_cl_util_util_context=>lang_iso_to_sap( `de` ) ).
  ENDMETHOD.

  METHOD json_control_chars.
    DATA(lv_text) = |a{ cl_abap_char_utilities=>form_feed }b{ cl_abap_char_utilities=>backspace }c|.
    cl_abap_unit_assert=>assert_equals( exp = `a\fb\bc`
                                        act = zabaputil_cl_util_util_context=>c_escape_json( lv_text ) ).
    DATA(lv_ctrl) = zabaputil_cl_util_util_context=>conv_get_string_by_xstring( CONV xstring( `411F42` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `A\u001FB`
                                        act = zabaputil_cl_util_util_context=>c_escape_json( lv_ctrl ) ).
    DATA(lv_nul) = zabaputil_cl_util_util_context=>conv_get_string_by_xstring( CONV xstring( `410042` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `A\u0000B`
                                        act = zabaputil_cl_util_util_context=>c_escape_json( lv_nul ) ).
    cl_abap_unit_assert=>assert_equals( exp = `say \"hi\"\n`
                                        act = zabaputil_cl_util_util_context=>c_escape_json( |say "hi"\n| ) ).
    cl_abap_unit_assert=>assert_equals( exp = `plain`
                                        act = zabaputil_cl_util_util_context=>c_escape_json( `plain` ) ).
  ENDMETHOD.

  METHOD data_uri_base64.
    " `;base64` in the header, or no header at all: base64
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `414243` )
        act = zabaputil_cl_util_util_context=>conv_get_xstring_by_data_uri( `data:text/plain;charset=utf-8;base64,QUJD` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `414243` )
        act = zabaputil_cl_util_util_context=>conv_get_xstring_by_data_uri( `QUJD` ) ).
    DATA(ls_file) = zabaputil_cl_util_util_context=>conv_get_file_by_data_uri( `data:Image/PNG;base64,QUJD` ).
    cl_abap_unit_assert=>assert_equals( exp = `image/png`
                                        act = ls_file-mime_type ).
  ENDMETHOD.

  METHOD data_uri_percent.
    " no `;base64`: the payload is percent-encoded - it was base64-decoded
    " all the same and came out as garbage. `+` stays a plus
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `4120422B43FF` )
        act = zabaputil_cl_util_util_context=>conv_get_xstring_by_data_uri( `data:text/plain,A%20B+C%ff` ) ).
    DATA(ls_file) = zabaputil_cl_util_util_context=>conv_get_file_by_data_uri( `data:,x` ).
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `78` )
                                        act = ls_file-content ).
    cl_abap_unit_assert=>assert_initial( ls_file-mime_type ).
  ENDMETHOD.

  METHOD data_uri_mime_by_name.
    " no MIME type, or only octet-stream, in the URI: the file name decides
    DATA(ls_file) = zabaputil_cl_util_util_context=>conv_get_file_by_data_uri(
                        val       = `data:application/octet-stream;base64,QUJD`
                        file_name = `notes.txt` ).
    cl_abap_unit_assert=>assert_equals( exp = `text/plain`
                                        act = ls_file-mime_type ).
    ls_file = zabaputil_cl_util_util_context=>conv_get_file_by_data_uri( val       = `data:image/png;base64,QUJD`
                                                                    file_name = `notes.txt` ).
    cl_abap_unit_assert=>assert_equals( exp = `image/png`
                                        act = ls_file-mime_type ).
  ENDMETHOD.

  METHOD xml_unescape.
    cl_abap_unit_assert=>assert_equals(
        exp = `<a href="x">'&'</a>`
        act = zabaputil_cl_util_util_context=>c_unescape_xml( `&lt;a href=&quot;x&quot;&gt;&apos;&amp;&apos;&lt;/a&gt;` ) ).
    " an escaped reference stays a reference
    cl_abap_unit_assert=>assert_equals( exp = `&lt;`
                                        act = zabaputil_cl_util_util_context=>c_unescape_xml( `&amp;lt;` ) ).
    " character references, decimal and hex, as c_escape_xml writes them
    cl_abap_unit_assert=>assert_equals( exp = |a\nb\tc\rd A|
                                        act = zabaputil_cl_util_util_context=>c_unescape_xml( `a&#xA;b&#9;c&#xD;d&#32;&#x41;` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = zabaputil_cl_util_util_context=>conv_get_string_by_xstring( CONV xstring( `C3A9E282AC` ) )
        act = zabaputil_cl_util_util_context=>c_unescape_xml( `&#xE9;&#8364;` ) ).
    " what is no reference, or names no character XML allows, stays
    cl_abap_unit_assert=>assert_equals( exp = `a & b &unknown; &lt &#0; &#xZZ; &#;`
                                        act = zabaputil_cl_util_util_context=>c_unescape_xml( `a & b &unknown; &lt &#0; &#xZZ; &#;` ) ).
    " the round trip of c_escape_xml
    cl_abap_unit_assert=>assert_equals(
        exp = |x < "y" & z\nnext|
        act = zabaputil_cl_util_util_context=>c_unescape_xml( zabaputil_cl_util_util_context=>c_escape_xml( |x < "y" & z\nnext| ) ) ).
  ENDMETHOD.

  METHOD file_name_by_path.
    cl_abap_unit_assert=>assert_equals(
        exp = `report.xlsx`
        act = zabaputil_cl_util_util_context=>file_get_name_by_path( `C:\fakepath\report.xlsx` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `b.txt`
        act = zabaputil_cl_util_util_context=>file_get_name_by_path( `/home/a\b.txt` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `plain.csv`
        act = zabaputil_cl_util_util_context=>file_get_name_by_path( `plain.csv` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>file_get_name_by_path( `dir/` ) ).
  ENDMETHOD.

  METHOD url_decode_invalid_hex.
    cl_abap_unit_assert=>assert_equals( exp = `a%ZZb`
                                        act = zabaputil_cl_util_util_context=>url_decode( `a%ZZb` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a b`
                                        act = zabaputil_cl_util_util_context=>url_decode( `a%20b` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `100%`
                                        act = zabaputil_cl_util_util_context=>url_decode( `100%` ) ).
    " escapes that are no UTF-8 stay as they were written
    cl_abap_unit_assert=>assert_equals( exp = `a%FFb`
                                        act = zabaputil_cl_util_util_context=>url_decode( `a%FFb` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a%C3`
                                        act = zabaputil_cl_util_util_context=>url_decode( `a%C3` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a b%e9`
                                        act = zabaputil_cl_util_util_context=>url_decode( `a%20b%e9` ) ).
  ENDMETHOD.

  METHOD csv_quotes_special_cells.
    DATA(lt_tab) = VALUE ty_t_row( ( col1 = `a;b` col2 = `say "hi"` )
                                   ( col1 = |line1\nline2| col2 = `plain` ) ).
    DATA(lv_csv) = zabaputil_cl_util_util_context=>itab_get_csv_by_itab( lt_tab ).
    DATA(lv_exp) = |COL1;COL2\r\n"a;b";"say ""hi"""\r\n"line1\nline2";plain|.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp act = lv_csv ).
  ENDMETHOD.

  METHOD csv_reads_own_output.
    FIELD-SYMBOLS <lt_back> TYPE STANDARD TABLE.
    DATA(lt_tab) = VALUE ty_t_row( ( col1 = `a;b` col2 = `say "hi"` )
                                   ( col1 = |line1\nline2| col2 = `` )
                                   ( col1 = `a value that is longer than forty characters in total` col2 = `x` ) ).
    DATA(lr_back) = zabaputil_cl_util_util_context=>itab_get_itab_by_csv(
                      zabaputil_cl_util_util_context=>itab_get_csv_by_itab( lt_tab ) ).
    ASSIGN lr_back->* TO <lt_back>.
    DATA lt_back TYPE ty_t_row.
    lt_back = CORRESPONDING #( <lt_back> ).
    cl_abap_unit_assert=>assert_equals( exp = lt_tab act = lt_back ).
  ENDMETHOD.

  METHOD csv_reads_quoted_cells.
    FIELD-SYMBOLS <lt_back> TYPE STANDARD TABLE.
    " LF only, a separator behind the last column, a blank and a digit in the header
    DATA(lr_back) = zabaputil_cl_util_util_context=>itab_get_itab_by_csv( |First Name;2nd;\nx;"p;q";\n\ny;z;\n| ).
    ASSIGN lr_back->* TO <lt_back>.
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( <lt_back> ) ).
    cl_abap_unit_assert=>assert_equals(
      exp = `[{"c_2nd":"p;q","first_name":"x"},{"c_2nd":"z","first_name":"y"}]`
      act = zabaputil_cl_util_util_context=>json_stringify( <lt_back> ) ).
  ENDMETHOD.

  METHOD csv_quote_edge_cases.
    FIELD-SYMBOLS <lt_back> TYPE STANDARD TABLE.
    " CR alone ends a row; text behind a closing quote belongs to the cell;
    " a quote inside a cell is text; an empty quoted cell; a quote that is
    " never closed runs to the end of the text
    DATA(lr_back) = zabaputil_cl_util_util_context=>itab_get_itab_by_csv( |H1;H2\r"a""b"x;c"d\r"";\n"open;end| ).
    ASSIGN lr_back->* TO <lt_back>.
    cl_abap_unit_assert=>assert_equals(
      exp = `[{"h1":"a\"bx","h2":"c\"d"},{"h1":"","h2":""},{"h1":"open;end","h2":""}]`
      act = zabaputil_cl_util_util_context=>json_stringify( <lt_back> ) ).
  ENDMETHOD.

  METHOD csv_fallback_name_taken.
    " the name a repeated column falls back to is in the header already
    FIELD-SYMBOLS <back> TYPE STANDARD TABLE.
    DATA(lr_back) = zabaputil_cl_util_util_context=>itab_get_itab_by_csv( |A;COL3;A\nx;y;z| ).
    ASSIGN lr_back->* TO <back>.
    ASSIGN <back>[ 1 ] TO FIELD-SYMBOL(<row>).
    ASSIGN COMPONENT `COL3_2` OF STRUCTURE <row> TO FIELD-SYMBOL(<field>).
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    cl_abap_unit_assert=>assert_equals( exp = `z`
                                        act = <field> ).
  ENDMETHOD.

  METHOD csv_cells_header_text.
    " the header as the file writes it - blanks, case, a leading digit, a
    " name twice - and a byte order mark in front of it dropped
    DATA(lv_bom) = zabaputil_cl_util_util_context=>conv_get_string_by_xstring( CONV xstring( `EFBBBF` ) ).
    DATA(lt_cells) = zabaputil_cl_util_util_context=>csv_get_cells( |{ lv_bom }Order date;2nd value;Order date\r\nx;y;z\r\n| ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_cells ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `Order date` ) ( `2nd value` ) ( `Order date` ) )
                                        act = lt_cells[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `x` ) ( `y` ) ( `z` ) )
                                        act = lt_cells[ 2 ] ).
  ENDMETHOD.

  METHOD csv_cells_quotes.
    " a separator and a line break inside quotes, a doubled quote, an empty
    " quoted cell, a quoted header, a quote inside a cell that is not quoted
    DATA(lt_cells) = zabaputil_cl_util_util_context=>csv_get_cells(
                       |"Name; first";"Say ""hi"""\n"a;b";"line1\r\nline2"\n"";c"d\n"""";""""""| ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( lt_cells ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `Name; first` ) ( `Say "hi"` ) )
                                        act = lt_cells[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `a;b` ) ( |line1\r\nline2| ) )
                                        act = lt_cells[ 2 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `` ) ( `c"d` ) )
                                        act = lt_cells[ 3 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `"` ) ( `""` ) )
                                        act = lt_cells[ 4 ] ).
  ENDMETHOD.

  METHOD csv_cells_line_ends.
    " CRLF, LF and CR end a row; an empty row and the empty last line are
    " left out; a row keeps the cells it was written with
    DATA(lt_exp) = VALUE zabaputil_cl_util_util_context=>ty_t_csv_cells( ( VALUE #( ( `A` ) ( `B` ) ) )
                                                                         ( VALUE #( ( `1` ) ( `2` ) ) )
                                                                         ( VALUE #( ( `3` ) ) )
                                                                         ( VALUE #( ( `4` ) ( `5` ) ( `` ) ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = lt_exp
        act = zabaputil_cl_util_util_context=>csv_get_cells( |A;B\r\n1;2\n\n3\r4;5;\r\n| ) ).
    " the same without a line end behind the last row
    cl_abap_unit_assert=>assert_equals(
        exp = lt_exp
        act = zabaputil_cl_util_util_context=>csv_get_cells( |A;B\r\n1;2\n3\r4;5;| ) ).
    " and with several empty lines at the end
    cl_abap_unit_assert=>assert_equals(
        exp = lt_exp
        act = zabaputil_cl_util_util_context=>csv_get_cells( |A;B\r\n1;2\n3\r4;5;\r\n\r\n\n| ) ).
  ENDMETHOD.

  METHOD csv_cells_separator.
    " another separator: the default one is text then
    DATA(lt_cells) = zabaputil_cl_util_util_context=>csv_get_cells( val       = |Name,Note\n"Doe, Jane",a;b\n|
                                                                    separator = `,` ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `Name` ) ( `Note` ) )
                                        act = lt_cells[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `Doe, Jane` ) ( `a;b` ) )
                                        act = lt_cells[ 2 ] ).
    " a tab
    lt_cells = zabaputil_cl_util_util_context=>csv_get_cells( val       = |a\tb c\n|
                                                              separator = |\t| ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `a` ) ( `b c` ) )
                                        act = lt_cells[ 1 ] ).
  ENDMETHOD.

  METHOD csv_cells_empty.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>csv_get_cells( `` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>csv_get_cells( |\r\n\n| ) ).
    " no separator, nothing to split by
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>csv_get_cells( val       = `a;b`
                                                                                        separator = `` ) ).
  ENDMETHOD.

  METHOD csv_byte_order_mark.
    FIELD-SYMBOLS <lt_back> TYPE STANDARD TABLE.
    DATA(lv_bom) = zabaputil_cl_util_util_context=>conv_get_string_by_xstring( CONV xstring( `EFBBBF` ) ).
    DATA(lr_back) = zabaputil_cl_util_util_context=>itab_get_itab_by_csv( |{ lv_bom }NAME;CITY\r\nx;y\r\n| ).
    ASSIGN lr_back->* TO <lt_back>.
    cl_abap_unit_assert=>assert_equals( exp = `[{"city":"y","name":"x"}]`
                                        act = zabaputil_cl_util_util_context=>json_stringify( <lt_back> ) ).
  ENDMETHOD.

  METHOD csv_empty_input.
    DATA(lr_back) = zabaputil_cl_util_util_context=>itab_get_itab_by_csv( `` ).
    cl_abap_unit_assert=>assert_not_bound( lr_back ).
  ENDMETHOD.

  METHOD sql_like_escape.
    DATA(lt_filter) = VALUE zabaputil_cl_util_util_context=>ty_t_filter_multi(
      ( name = `F` t_range = VALUE #( ( sign = `I` option = `CP` low = `A_50%*` ) ) ) ).
    DATA(lv_where) = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ).
    DATA(lt_back) = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( lv_where ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_back ) ).
    cl_abap_unit_assert=>assert_equals( exp = `F` act = lt_back[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = lt_filter[ 1 ]-t_range act = lt_back[ 1 ]-t_range ).
  ENDMETHOD.

  METHOD sql_like_cp_escape.
    " # makes the next CP character plain: #* is a star, ## a hash
    DATA(lv_cond) = zabaputil_cl_util_util_context=>filter_get_sql_where( VALUE #(
      ( name = `F` t_range = VALUE #( ( sign = `I` option = `CP` low = `A#*B##C*` ) ) ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_cond CS `LIKE 'A*B##C%' ESCAPE '#'` ) ).
    DATA(lt_filter) = VALUE zabaputil_cl_util_util_context=>ty_t_filter_multi(
      ( name = `F` t_range = VALUE #( ( sign = `I` option = `CP` low = `A#*B##C+D*` ) ) ) ).
    DATA(lt_back) = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where(
                      zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ) ).
    cl_abap_unit_assert=>assert_equals( exp = lt_filter[ 1 ]-t_range act = lt_back[ 1 ]-t_range ).
  ENDMETHOD.

  METHOD sql_lowercase_keywords.
    DATA(lt_filter) = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where(
                        `a = '1' and b like 'X%' and c between '1' and '5'` ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lt_filter ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a` act = lt_filter[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `1` act = lt_filter[ 1 ]-t_range[ 1 ]-low ).
    cl_abap_unit_assert=>assert_equals( exp = `b` act = lt_filter[ 2 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `CP` act = lt_filter[ 2 ]-t_range[ 1 ]-option ).
    cl_abap_unit_assert=>assert_equals( exp = `X*` act = lt_filter[ 2 ]-t_range[ 1 ]-low ).
    cl_abap_unit_assert=>assert_equals( exp = `BT` act = lt_filter[ 3 ]-t_range[ 1 ]-option ).
    cl_abap_unit_assert=>assert_equals( exp = `5` act = lt_filter[ 3 ]-t_range[ 1 ]-high ).
  ENDMETHOD.

  METHOD sql_keyword_in_literal.
    DATA(lt_filter) = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `TEXT = 'A LIKE B <> C'` ).
    cl_abap_unit_assert=>assert_equals( exp = `TEXT` act = lt_filter[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ` act = lt_filter[ 1 ]-t_range[ 1 ]-option ).
    cl_abap_unit_assert=>assert_equals( exp = `A LIKE B <> C` act = lt_filter[ 1 ]-t_range[ 1 ]-low ).
  ENDMETHOD.

  METHOD sql_exclude_roundtrip.
    DATA(lt_filter) = VALUE zabaputil_cl_util_util_context=>ty_t_filter_multi(
      ( name    = `F`
        t_range = VALUE #( ( sign = `I` option = `CP` low = `A*` )
                           ( sign = `I` option = `EQ` low = `B` )
                           ( sign = `E` option = `EQ` low = `AB` )
                           ( sign = `E` option = `BT` low = `AC` high = `AD` ) ) )
      ( name    = `G`
        t_range = VALUE #( ( sign = `E` option = `EQ` low = `1` )
                           ( sign = `E` option = `EQ` low = `2` ) ) ) ).
    DATA(lv_where) = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ).
    DATA(lt_back) = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( lv_where ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_back ) ).
    cl_abap_unit_assert=>assert_equals( exp = lt_filter[ 1 ]-t_range act = lt_back[ 1 ]-t_range ).
    cl_abap_unit_assert=>assert_equals( exp = lt_filter[ 2 ]-t_range act = lt_back[ 2 ]-t_range ).
  ENDMETHOD.

  METHOD sql_groups_keep_parens.
    DATA(lt_filter) = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `( A = '1' ) OR ( A = '2' )` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_filter ) ).
    cl_abap_unit_assert=>assert_equals( exp = `A` act = lt_filter[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_filter[ 1 ]-t_range ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2` act = lt_filter[ 1 ]-t_range[ 2 ]-low ).
  ENDMETHOD.

  METHOD sql_roundtrip_kept.
    " each WHERE comes back from its filters as a WHERE of the same rows
    DATA(lt_filter) = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `A IN ('1','2') AND B = '3'` ).
    cl_abap_unit_assert=>assert_equals( exp = `( A = '1' OR A = '2' ) AND ( B = '3' )`
                                        act = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ) ).

    lt_filter = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `A='1' AND B >= '3'` ).
    cl_abap_unit_assert=>assert_equals( exp = `( A = '1' ) AND ( B >= '3' )`
                                        act = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ) ).

    lt_filter = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `ZBETWEEN = 'X' AND F = 'Y'` ).
    cl_abap_unit_assert=>assert_equals( exp = `( ZBETWEEN = 'X' ) AND ( F = 'Y' )`
                                        act = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ) ).

    lt_filter = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `A NOT IN ( '1', '2' )` ).
    cl_abap_unit_assert=>assert_equals( exp = `( A <> '1' AND A <> '2' )`
                                        act = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ) ).

    lt_filter = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `( A = '1' OR A = '2' ) AND ( A = '3' OR A = '4' )` ).
    cl_abap_unit_assert=>assert_equals( exp = `( A = '1' OR A = '2' ) AND ( A = '3' OR A = '4' )`
                                        act = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ) ).

    lt_filter = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `( A = '1' AND A <> '2' )` ).
    cl_abap_unit_assert=>assert_equals( exp = `( A = '1' AND A <> '2' )`
                                        act = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ) ).

    DATA(ls_sql) = zabaputil_cl_util_util_context=>filter_get_sql_by_sql_string( `SELECT * FROM ztab WHERE a = '1' ORDER BY b` ).
    cl_abap_unit_assert=>assert_equals( exp = `a = '1'` act = ls_sql-where ).
    cl_abap_unit_assert=>assert_equals( exp = `1` act = ls_sql-t_filter[ 1 ]-t_range[ 1 ]-low ).
  ENDMETHOD.

  METHOD sql_not_a_filter.
    " a condition a filter cannot say raises - it was dropped or rewritten
    DATA(lt_where) = VALUE string_table( ( `A = '1' OR B = '2'` )
                                         ( `NOT A = '1' AND B = '2'` )
                                         ( `( A = '1' OR A IS NULL ) AND B = '1'` )
                                         ( `( A = '1' AND B = '2' ) OR C = '3'` )
                                         ( `A = '1' OR A = '2' AND A = '3'` )
                                         ( `A = '1' ORDER BY b` )
                                         ( `A IN ( SELECT b FROM c )` )
                                         ( `A NOT IN ('1') OR A = '2'` )
                                         ( `A = 'open` ) ).
    LOOP AT lt_where INTO DATA(lv_where).
      TRY.
          zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( lv_where ).
          cl_abap_unit_assert=>fail( |no exception for { lv_where }| ).
        CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

  METHOD sql_tabname_with_keyword.
    DATA(ls_sql) = zabaputil_cl_util_util_context=>filter_get_sql_by_sql_string( `SELECT FROM zmy_fields WHERE a = '1'` ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMY_FIELDS` act = ls_sql-tabname ).
    ls_sql = zabaputil_cl_util_util_context=>filter_get_sql_by_sql_string( `select from zwhereused` ).
    cl_abap_unit_assert=>assert_equals( exp = `ZWHEREUSED` act = ls_sql-tabname ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_file_encoding DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS file_utf8         FOR TESTING.
    METHODS file_windows_1252 FOR TESTING.
    METHODS rap_cause_text    FOR TESTING.

ENDCLASS.

CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_file_encoding.

CLASS ltcl_file_encoding IMPLEMENTATION.

  METHOD file_utf8.
    " H + a-umlaut in UTF-8 - hex, as a literal umlaut breaks the 7-bit rule
    DATA(lv_text) = zabaputil_cl_util_util_context=>conv_get_string_by_file( CONV xstring( `48C3A4` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `48C3A4` )
        act = zabaputil_cl_util_util_context=>conv_get_xstring_by_string( lv_text ) ).
  ENDMETHOD.

  METHOD file_windows_1252.
    " H + a-umlaut as Excel's plain "CSV" writes it on Windows: E4 alone is not UTF-8
    DATA(lv_text) = zabaputil_cl_util_util_context=>conv_get_string_by_file( CONV xstring( `48E4` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `48C3A4` )
        act = zabaputil_cl_util_util_context=>conv_get_xstring_by_string( lv_text ) ).
  ENDMETHOD.

  METHOD rap_cause_text.
    " the base values of IF_ABAP_BEHV=>T_FAIL_CAUSE, not a running number
    cl_abap_unit_assert=>assert_equals( exp = 404
                                        act = zabaputil_cl_util_util_context=>msg_get_rap_cause_value( `not_found` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 4221
                                        act = zabaputil_cl_util_util_context=>msg_get_rap_cause_value( `DISABLED` ) ).
    cl_abap_unit_assert=>assert_equals( exp = -1
                                        act = zabaputil_cl_util_util_context=>msg_get_rap_cause_value( `SOMETHING_NEW` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Entity not found`
                                        act = zabaputil_cl_util_util_context=>msg_get_rap_fail_text( 404 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Entity is locked`
                                        act = zabaputil_cl_util_util_context=>msg_get_rap_fail_text( 423 ) ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_text_by_user DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " what the expectations are built of: the formatting of the user is
    " whatever the system says, the decimals are what is tested
    TYPES ty_p0 TYPE p LENGTH 16 DECIMALS 0.
    TYPES ty_p1 TYPE p LENGTH 16 DECIMALS 1.
    TYPES ty_p2 TYPE p LENGTH 16 DECIMALS 2.
    TYPES ty_p3 TYPE p LENGTH 16 DECIMALS 3.

    METHODS date_and_time      FOR TESTING.
    METHODS initial_date_empty FOR TESTING.
    METHODS number_decimals    FOR TESTING.
    METHODS amount_currency    FOR TESTING.
    METHODS quantity_unknown   FOR TESTING.
    METHODS text_stays         FOR TESTING.

ENDCLASS.

CLASS ltcl_text_by_user IMPLEMENTATION.

  METHOD date_and_time.
    DATA lv_date TYPE d VALUE '20261128'.
    DATA lv_time TYPE t VALUE '134501'.
    cl_abap_unit_assert=>assert_equals( exp = |{ lv_date DATE = USER }|
                                        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( lv_date ) ).
    cl_abap_unit_assert=>assert_equals( exp = |{ lv_time TIME = USER }|
                                        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( lv_time ) ).
  ENDMETHOD.

  METHOD initial_date_empty.
    DATA lv_date TYPE d.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_get_text_by_user( lv_date ) ).
  ENDMETHOD.

  METHOD number_decimals.
    DATA lv_value TYPE p LENGTH 8 DECIMALS 3 VALUE '1234.500'.
    " as many decimals as the value has, without the zeros at its end
    cl_abap_unit_assert=>assert_equals( exp = |{ CONV ty_p1( '1234.5' ) NUMBER = USER }|
                                        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( lv_value ) ).
    cl_abap_unit_assert=>assert_equals( exp = |{ CONV ty_p0( 42 ) NUMBER = USER }|
                                        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( 42 ) ).
    " the decimals asked for, rounded
    cl_abap_unit_assert=>assert_equals( exp = |{ CONV ty_p2( '1234.50' ) NUMBER = USER }|
                                        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( val      = lv_value
                                                                                                decimals = 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = |{ CONV ty_p0( 1235 ) NUMBER = USER }|
                                        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( val      = lv_value
                                                                                                decimals = 0 ) ).
  ENDMETHOD.

  METHOD amount_currency.
    " EUR has two decimals everywhere: the amount keeps both, even zeros
    DATA lv_amount TYPE p LENGTH 8 DECIMALS 2 VALUE '-1234.50'.
    cl_abap_unit_assert=>assert_equals( exp = |{ CONV ty_p2( '-1234.50' ) NUMBER = USER }|
                                        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( val      = lv_amount
                                                                                                currency = `EUR` ) ).
  ENDMETHOD.

  METHOD quantity_unknown.
    " a unit no system knows: the quantity without the zeros at its end
    DATA lv_quantity TYPE p LENGTH 8 DECIMALS 3 VALUE '12.500'.
    cl_abap_unit_assert=>assert_equals( exp = -1
                                        act = zabaputil_cl_util_util_context=>unit_get_decimals( `Q#9` ) ).
    cl_abap_unit_assert=>assert_equals( exp = |{ CONV ty_p1( '12.5' ) NUMBER = USER }|
                                        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( val  = lv_quantity
                                                                                                unit = `Q#9` ) ).
    cl_abap_unit_assert=>assert_equals( exp = |{ CONV ty_p3( '12.5' ) NUMBER = USER }|
                                        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( val      = lv_quantity
                                                                                                unit     = `Q#9`
                                                                                                decimals = 3 ) ).
  ENDMETHOD.

  METHOD text_stays.
    cl_abap_unit_assert=>assert_equals( exp = `ABC`
                                        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( `ABC` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_get_text_by_user( `` ) ).
  ENDMETHOD.

ENDCLASS.


CLASS ltcl_sys_auth_docu DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS table_name_not_plain   FOR TESTING RAISING cx_static_check.
    METHODS select_check_auth_name FOR TESTING RAISING cx_static_check.
    METHODS count_check_auth_name  FOR TESTING RAISING cx_static_check.
    METHODS tcode_empty            FOR TESTING RAISING cx_static_check.
    METHODS job_log_unknown        FOR TESTING RAISING cx_static_check.
    METHODS profile_param_unknown  FOR TESTING RAISING cx_static_check.
    METHODS docu_empty             FOR TESTING RAISING cx_static_check.
    METHODS docu_unknown           FOR TESTING RAISING cx_static_check.
    METHODS docu_msg_object        FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_sys_auth_docu IMPLEMENTATION.

  METHOD table_name_not_plain.
    " refused before any check, on every system - FROM ( ... ) takes the name as it is
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>auth_check_table_display( `` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>auth_check_table_display( `T100 AS A` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>auth_check_table_display( `T100 JOIN USR02` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>auth_check_table_display( `T100,USR02` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>auth_check_table_display( `( SELECT * FROM USR02 )` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>auth_check_table_display(
        `A234567890123456789012345678901` ) ).
  ENDMETHOD.

  METHOD select_check_auth_name.
    TRY.
        zabaputil_cl_util_util_context=>db_select_by_name( tabname    = `T100 AS A`
                                                      check_auth = abap_true ).
        cl_abap_unit_assert=>fail( `no exception for a name that is not plain` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `*DB_NO_AUTHORIZATION*` ).
    ENDTRY.
  ENDMETHOD.

  METHOD count_check_auth_name.
    TRY.
        zabaputil_cl_util_util_context=>db_count_by_name( tabname    = `T100 JOIN USR02`
                                                     check_auth = abap_true ).
        cl_abap_unit_assert=>fail( `no exception for a name that is not plain` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `*DB_NO_AUTHORIZATION*` ).
    ENDTRY.
  ENDMETHOD.

  METHOD tcode_empty.
    TRY.
        cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>auth_check_tcode( `` ) ).
        cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
      CATCH zabaputil_cx_util_util_error.
        " ABAP Cloud has no transaction codes
        cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD job_log_unknown.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>job_get_log( jobname  = ``
                                                                                     jobcount = `` ) ).
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>job_get_log(
                                                 jobname  = `ZABAPUTIL_NO_SUCH_JOB`
                                                 jobcount = `99999999` ) ).
      CATCH zabaputil_cx_util_util_error.
        cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD profile_param_unknown.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>param_get_profile( `` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>param_get_profile( `zabaputil/no_such_parameter` ) ).
  ENDMETHOD.

  METHOD docu_empty.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>docu_read( id     = ``
                                                                                   object = `` ) ).
      CATCH zabaputil_cx_util_util_error.
        cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD docu_unknown.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>docu_read(
                                                 id     = `DE`
                                                 object = `ZABAPUTIL_NO_SUCH_ELEMENT` ) ).
      CATCH zabaputil_cx_util_util_error.
        cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD docu_msg_object.
    " DOCU_GET object of a message long text: class padded to 20, number of 3 digits
    cl_abap_unit_assert=>assert_equals( exp = `ZTEST               001`
                                        act = zabaputil_cl_util_util_context=>docu_get_msg_object( msgid = `ztest`
                                                                                              msgno = `1` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `00                  123`
                                        act = zabaputil_cl_util_util_context=>docu_get_msg_object( msgid = `00`
                                                                                              msgno = `123` ) ).
  ENDMETHOD.

ENDCLASS.


CLASS ltcl_calendar_ext DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS week_iso              FOR TESTING RAISING cx_static_check.
    METHODS quarter_and_day       FOR TESTING RAISING cx_static_check.
    METHODS month_and_week_bounds FOR TESTING RAISING cx_static_check.
    METHODS add_months            FOR TESTING RAISING cx_static_check.
    METHODS years_between         FOR TESTING RAISING cx_static_check.
    METHODS user_and_utc_now      FOR TESTING RAISING cx_static_check.
    METHODS csv_separator         FOR TESTING RAISING cx_static_check.
    METHODS csv_elementary_lines  FOR TESTING RAISING cx_static_check.
    METHODS mimetype_without_dot  FOR TESTING RAISING cx_static_check.
    METHODS describe_unknown_type FOR TESTING RAISING cx_static_check.
    METHODS mail_without_recipient FOR TESTING RAISING cx_static_check.
    METHODS numrange_quantity      FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_calendar_ext IMPLEMENTATION.

  METHOD week_iso.
    " Monday 30.12.2024 to Sunday 05.01.2025 is week 1 of 2025
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabaputil_cl_util_util_context=>cal_get_week( '20241231' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2025
                                        act = zabaputil_cl_util_util_context=>cal_get_week_year( '20241231' ) ).
    " Friday 01.01.2027 belongs to week 53 of 2026
    cl_abap_unit_assert=>assert_equals( exp = 53
                                        act = zabaputil_cl_util_util_context=>cal_get_week( '20270101' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2026
                                        act = zabaputil_cl_util_util_context=>cal_get_week_year( '20270101' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 11
                                        act = zabaputil_cl_util_util_context=>cal_get_week( '20240315' ) ).
  ENDMETHOD.

  METHOD quarter_and_day.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabaputil_cl_util_util_context=>cal_get_quarter( '20240331' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = zabaputil_cl_util_util_context=>cal_get_quarter( '20240401' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = zabaputil_cl_util_util_context=>cal_get_quarter( '20241231' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabaputil_cl_util_util_context=>cal_get_day_of_year( '20240101' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 366
                                        act = zabaputil_cl_util_util_context=>cal_get_day_of_year( '20241231' ) ).
  ENDMETHOD.

  METHOD month_and_week_bounds.
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20240201' )
                                        act = zabaputil_cl_util_util_context=>cal_get_first_day_of_month( '20240215' ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20240229' )
                                        act = zabaputil_cl_util_util_context=>cal_get_last_day_of_month( '20240215' ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20231231' )
                                        act = zabaputil_cl_util_util_context=>cal_get_last_day_of_month( '20231201' ) ).
    " Friday 15.03.2024: Monday 11th, Sunday 17th
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20240311' )
                                        act = zabaputil_cl_util_util_context=>cal_get_first_day_of_week( '20240315' ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20240317' )
                                        act = zabaputil_cl_util_util_context=>cal_get_last_day_of_week( '20240315' ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20240311' )
                                        act = zabaputil_cl_util_util_context=>cal_get_first_day_of_week( '20240311' ) ).
  ENDMETHOD.

  METHOD add_months.
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20240229' )
                                        act = zabaputil_cl_util_util_context=>cal_add_months( date   = '20240131'
                                                                                         months = 1 ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20250115' )
                                        act = zabaputil_cl_util_util_context=>cal_add_months( date   = '20241115'
                                                                                         months = 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20231130' )
                                        act = zabaputil_cl_util_util_context=>cal_add_months( date   = '20240331'
                                                                                         months = -4 ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20240315' )
                                        act = zabaputil_cl_util_util_context=>cal_add_months( date   = '20240315'
                                                                                         months = 0 ) ).
  ENDMETHOD.

  METHOD years_between.
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabaputil_cl_util_util_context=>cal_get_years_between( date_from = '20200229'
                                                                                                date_to   = '20210228' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabaputil_cl_util_util_context=>cal_get_years_between( date_from = '20200229'
                                                                                                date_to   = '20210301' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 34
                                        act = zabaputil_cl_util_util_context=>cal_get_years_between( date_from = '19900615'
                                                                                                date_to   = '20240615' ) ).
    cl_abap_unit_assert=>assert_equals( exp = -1
                                        act = zabaputil_cl_util_util_context=>cal_get_years_between( date_from = '20240615'
                                                                                                date_to   = '20230101' ) ).
  ENDMETHOD.

  METHOD user_and_utc_now.
    DATA(ls_utc) = zabaputil_cl_util_util_context=>time_get_utc_now( ).
    cl_abap_unit_assert=>assert_equals( exp = `UTC`
                                        act = ls_utc-time_zone ).
    cl_abap_unit_assert=>assert_not_initial( ls_utc-date ).
    " the date and time of the UTC result are its time stamp
    DATA(lv_stamp) = zabaputil_cl_util_util_context=>time_stampl_from_tz( date = ls_utc-date
                                                                     time = ls_utc-time
                                                                     tz   = `UTC` ).
    " whole seconds - cut on a system, rounded by the transpiled runtime
    DATA lv_diff TYPE timestampl.
    lv_diff = abs( ls_utc-timestampl - lv_stamp ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_diff < 1 ) ).
    DATA(ls_user) = zabaputil_cl_util_util_context=>time_get_user_now( ).
    cl_abap_unit_assert=>assert_not_initial( ls_user-date ).
  ENDMETHOD.

  METHOD csv_separator.
    TYPES:
      BEGIN OF ty_s_row,
        name  TYPE string,
        value TYPE string,
      END OF ty_s_row.
    DATA lt_tab TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.
    FIELD-SYMBOLS <back> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>  TYPE any.
    FIELD-SYMBOLS <cell> TYPE any.

    lt_tab = VALUE #( ( name = `a` value = `1,5` )
                      ( name = `b;c` value = `2` ) ).
    DATA(lv_csv) = zabaputil_cl_util_util_context=>itab_get_csv_by_itab( val       = lt_tab
                                                                    separator = `,` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |NAME,VALUE{ cl_abap_char_utilities=>cr_lf }a,"1,5"{ cl_abap_char_utilities=>cr_lf }b;c,2|
        act = lv_csv ).
    DATA(lr_back) = zabaputil_cl_util_util_context=>itab_get_itab_by_csv( val       = lv_csv
                                                                     separator = `,` ).
    ASSIGN lr_back->* TO <back>.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( <back> ) ).
    " not ASSIGN COMPONENT ... OF STRUCTURE <back>[ 1 ]: the 7.02 downport
    " drops the component of that form
    LOOP AT <back> ASSIGNING <row>.
      EXIT.
    ENDLOOP.
    ASSIGN COMPONENT `VALUE` OF STRUCTURE <row> TO <cell>.
    cl_abap_unit_assert=>assert_equals( exp = `1,5`
                                        act = <cell> ).
  ENDMETHOD.

  METHOD csv_elementary_lines.
    DATA(lt_lines) = VALUE string_table( ( `x` ) ( `y;z` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = |TABLE_LINE{ cl_abap_char_utilities=>cr_lf }x{ cl_abap_char_utilities=>cr_lf }"y;z"|
        act = zabaputil_cl_util_util_context=>itab_get_csv_by_itab( lt_lines ) ).
  ENDMETHOD.

  METHOD mimetype_without_dot.
    cl_abap_unit_assert=>assert_equals( exp = `application/octet-stream`
                                        act = zabaputil_cl_util_util_context=>file_get_mimetype( `pdf` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `application/pdf`
                                        act = zabaputil_cl_util_util_context=>file_get_mimetype( `x.pdf` ) ).
  ENDMETHOD.

  METHOD numrange_quantity.
    " no number range is asked for no number
    TRY.
        zabaputil_cl_util_util_context=>numrange_get( object   = `ZNONE`
                                                 quantity = 0 ).
        cl_abap_unit_assert=>fail( `quantity 0 must raise` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( exp = `*quantity*`
                                             act = lx->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD mail_without_recipient.
    " a list of only separators is no recipient - refused before anything
    " is built or sent
    TRY.
        zabaputil_cl_util_util_context=>mail_send( to      = ` ; , `
                                              subject = `x`
                                              body    = `y` ).
        cl_abap_unit_assert=>fail( `no recipient must raise` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( exp = `*no recipient*`
                                             act = lx->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD describe_unknown_type.
    TRY.
        zabaputil_cl_util_util_context=>rtti_describe_by_name( `ZABAPUTIL_NO_SUCH_TYPE_X1` ).
        cl_abap_unit_assert=>fail( `an unknown type must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( zabaputil_cl_util_util_context=>rtti_describe_by_name( `STRING` ) ).
  ENDMETHOD.


ENDCLASS.


"! ================================================================
"! ATTACHMENTS, TRANSPORTS OF COPIES, LOCK OBJECTS, USERS, JOBS
"! What runs without a system: the checks of the input, the forms of the
"! names, and that every method answers or raises on both platforms.
"! ================================================================
CLASS ltcl_sys_admin DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS gos_delete_not_attached  FOR TESTING RAISING cx_static_check.
    METHODS target_single_system     FOR TESTING RAISING cx_static_check.
    METHODS target_empty             FOR TESTING RAISING cx_static_check.
    METHODS target_group             FOR TESTING RAISING cx_static_check.
    METHODS requests_answer          FOR TESTING RAISING cx_static_check.
    METHODS import_on_cloud          FOR TESTING RAISING cx_static_check.
    METHODS lock_function_names      FOR TESTING RAISING cx_static_check.
    METHODS lock_objects_answer      FOR TESTING RAISING cx_static_check.
    METHODS lock_call_message        FOR TESTING RAISING cx_static_check.
    METHODS clients_answer           FOR TESTING RAISING cx_static_check.
    METHODS users_answer             FOR TESTING RAISING cx_static_check.
    METHODS event_empty              FOR TESTING RAISING cx_static_check.
    METHODS auth_without_activity    FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_sys_admin IMPLEMENTATION.

  METHOD gos_delete_not_attached.
    " a document id from a user that is not attached to the object is
    " refused before anything is deleted - on ABAP Cloud GOS is not there
    TRY.
        zabaputil_cl_util_util_context=>gos_delete( object_type = `BUS2012`
                                               object_key  = `ZABAPUTIL_NONE`
                                               doc_id      = `FOL00000000000000000000000000000000000000000001` ).
        cl_abap_unit_assert=>fail( `no exception for a document that is not attached` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_not_initial( lx->get_text( ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>gos_delete( object_type = `BUS2012`
                                               object_key  = `ZABAPUTIL_NONE`
                                               doc_id      = `` ).
        cl_abap_unit_assert=>fail( `no exception for an empty document id` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD target_single_system.
    " no transport group: the target is the one system, as it was given
    DATA(lt_systems) = zabaputil_cl_util_util_context=>tr_get_target_systems( `qas.100` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_systems ) ).
    cl_abap_unit_assert=>assert_equals( exp = `QAS.100`
                                        act = lt_systems[ 1 ] ).
    lt_systems = zabaputil_cl_util_util_context=>tr_get_target_systems( ` PRD ` ).
    cl_abap_unit_assert=>assert_equals( exp = `PRD`
                                        act = lt_systems[ 1 ] ).
  ENDMETHOD.

  METHOD target_empty.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>tr_get_target_systems( `` ) ).
  ENDMETHOD.

  METHOD target_group.
    " a group that does not exist has no systems
    TRY.
        cl_abap_unit_assert=>assert_initial(
            zabaputil_cl_util_util_context=>tr_get_target_systems( `/ZABAPUTIL_NONE/` ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the table
    ENDTRY.
  ENDMETHOD.

  METHOD requests_answer.
    " a request number nobody has: no row
    TRY.
        DATA(lt_result) = zabaputil_cl_util_util_context=>tr_get_requests(
                              t_trkorr      = VALUE #( ( sign = `I` option = `EQ` low = `ZZZK999999` ) )
                              with_released = abap_true
                              with_tasks    = abap_true
                              with_copies   = abap_true ).
        cl_abap_unit_assert=>assert_initial( lt_result ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the table
    ENDTRY.
  ENDMETHOD.

  METHOD import_on_cloud.
    " TMS is not on ABAP Cloud: an exception, never a dump and never a 0
    IF zabaputil_cl_util_util_context=>check_abap_cloud( ) = abap_false.
      RETURN.
    ENDIF.
    TRY.
        zabaputil_cl_util_util_context=>tr_import( trkorr           = `ZZZK999999`
                                              target_system    = `ZZZ.100`
                                              max_wait_seconds = 1 ).
        cl_abap_unit_assert=>fail( `no exception on ABAP Cloud` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD lock_function_names.
    " what is no lock module by its name is refused before any lookup
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>lock_check_function( `` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>lock_check_function( `RFC_PING` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>lock_check_function( `ENQUEUE_` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>lock_check_function( `ENQUEUE_EZ OR 1=1` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>lock_check_function(
                                           `ENQUEUE_EZABAPUTILNAMETOOLONG` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>lock_check_function( `/ABC/` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>lock_check_function( `/ENQUEUE_EZOBJ` ) ).
    " a well-formed name of a lock object no system has
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>lock_check_function( `ENQUEUE_EZABAPUTIL0` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>lock_check_function( `/ABC/DEQUEUE_EZOBJ` ) ).
  ENDMETHOD.

  METHOD lock_objects_answer.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>lock_get_objects(
                                                 t_name = VALUE #( ( sign = `I` option = `EQ` low = `EZABAPUTIL0` ) ) ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the table
    ENDTRY.
  ENDMETHOD.

  METHOD lock_call_message.
    " a module that does not exist: no lock, and a text that names it
    zabaputil_cl_util_util_context=>lock_call_function( EXPORTING val     = `ENQUEUE_EZABAPUTIL0`
                                                   IMPORTING subrc   = DATA(lv_subrc)
                                                             result  = DATA(lv_result)
                                                             message = DATA(lv_message) ).
    cl_abap_unit_assert=>assert_false( lv_result ).
    cl_abap_unit_assert=>assert_differs( exp = 0
                                         act = lv_subrc ).
    cl_abap_unit_assert=>assert_char_cp( act = lv_message
                                         exp = `*ENQUEUE_EZABAPUTIL0*` ).
  ENDMETHOD.

  METHOD clients_answer.
    " ABAP Cloud: the one client of the tenant; elsewhere T000, which the
    " runtime of the tests may not have
    TRY.
        DATA(lt_clients) = zabaputil_cl_util_util_context=>sys_get_clients( ).
        IF zabaputil_cl_util_util_context=>check_abap_cloud( ) = abap_true.
          cl_abap_unit_assert=>assert_equals( exp = 1
                                              act = lines( lt_clients ) ).
          cl_abap_unit_assert=>assert_equals( exp = CONV string( sy-mandt )
                                              act = lt_clients[ 1 ]-client ).
        ENDIF.
      CATCH zabaputil_cx_util_util_error.
        cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD users_answer.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>user_get_list(
                                                 t_name = VALUE #( ( sign = `I` option = `EQ` low = `ZABAPUTIL_NONE` ) ) ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the table
    ENDTRY.
  ENDMETHOD.

  METHOD event_empty.
    TRY.
        zabaputil_cl_util_util_context=>job_event_raise( `` ).
        cl_abap_unit_assert=>fail( `no exception for an empty event` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD auth_without_activity.
    " both forms run - with ACTVT and, for an object without it, the field
    " alone. What they answer is the system's: the transpiled runtime of
    " these tests grants every check, a system refuses an unknown object
    DATA(lv_with) = zabaputil_cl_util_util_context=>auth_check( object = `ZABAPUTIL0`
                                                           field  = `ZFIELD`
                                                           value  = `X` ).
    DATA(lv_without) = zabaputil_cl_util_util_context=>auth_check( object   = `ZABAPUTIL0`
                                                              field    = `ZFIELD`
                                                              value    = `X`
                                                              activity = `` ).
    cl_abap_unit_assert=>assert_equals( exp = lv_with
                                        act = lv_without ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! JOB LIST, NUMBER RANGE INTERVALS
"! ================================================================
CLASS ltcl_sys_lists DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS jobs_answer      FOR TESTING RAISING cx_static_check.
    METHODS intervals_answer FOR TESTING RAISING cx_static_check.
    METHODS printers_answer  FOR TESTING RAISING cx_static_check.
    METHODS default_printer  FOR TESTING RAISING cx_static_check.
    METHODS spool_no_device  FOR TESTING RAISING cx_static_check.
    METHODS spool_no_content FOR TESTING RAISING cx_static_check.
    METHODS roles_answer     FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_sys_lists IMPLEMENTATION.

  METHOD jobs_answer.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>job_steps( VALUE #( ) ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>job_steps(
                                            VALUE #( ( jobname = `INCOMPLETE` ) ) ) ).
    " a job name nobody has: no row
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>job_search(
                                                 t_name    = VALUE #( ( sign = `I` option = `EQ` low = `ZABAPUTIL_NONE` ) )
                                                 date_from = '20260101'
                                                 date_to   = '20261231' ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the table
    ENDTRY.
  ENDMETHOD.

  METHOD intervals_answer.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>numrange_get_intervals(
                                                 t_object = VALUE #( ( sign = `I` option = `EQ` low = `ZABAPUTIL0` ) ) ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the table
    ENDTRY.
  ENDMETHOD.

  METHOD printers_answer.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>print_get_printers(
                                                 t_name = VALUE #( ( sign = `I` option = `EQ` low = `ZABAPUTIL_NONE` ) ) ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the table
    ENDTRY.
  ENDMETHOD.

  METHOD default_printer.
    " a user nobody has: no printer
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>print_get_default_printer( `ZABAPUTIL_NONE` ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the table
    ENDTRY.
  ENDMETHOD.

  METHOD spool_no_device.
    " a device nobody defined: no request is opened, on any target
    TRY.
        zabaputil_cl_util_util_context=>spool_create( printer = `ZABAPUTIL_NO_SUCH_PRINTER`
                                                      content = zabaputil_cl_util_util_context=>conv_get_xstring_by_string( `^XA^XZ` ) ).
        cl_abap_unit_assert=>fail( `a spool request for a device that does not exist` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD spool_no_content.
    TRY.
        zabaputil_cl_util_util_context=>spool_create( printer = `LP01`
                                                      content = VALUE #( ) ).
        cl_abap_unit_assert=>fail( `a spool request without content` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD roles_answer.
    " a user nobody has: no roles
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>user_get_roles( user = `ZABAPUTIL_NO` ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the table
    ENDTRY.
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! LOCK MODULE WITH A NAMESPACE
"! ================================================================
CLASS ltcl_lock_namespace DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS unknown_module_named FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_lock_namespace IMPLEMENTATION.

  METHOD unknown_module_named.
    " a namespaced module no system has: no lock, no dump, a text with its name
    zabaputil_cl_util_util_context=>lock_call_function( EXPORTING val     = `/ZABAPUT/ENQUEUE_EZNONE`
                                                   IMPORTING result  = DATA(lv_result)
                                                             message = DATA(lv_message) ).
    cl_abap_unit_assert=>assert_false( lv_result ).
    cl_abap_unit_assert=>assert_char_cp( act = lv_message
                                         exp = `*/ZABAPUT/ENQUEUE_EZNONE*` ).
  ENDMETHOD.

ENDCLASS.


" the friendship is declared before the definition: the signature of
" interface( ) names the private type ty_t_fm_param, and a friendship
" declared after the definition does not reach the definition itself
CLASS ltcl_fm_wrappers DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_fm_wrappers.

"! ================================================================
"! TERMINAL INFO, qRFC INBOUND QUEUES, USER PARAMETER (Standard ABAP)
"! ================================================================
CLASS ltcl_fm_wrappers DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS terminal_info_answers  FOR TESTING.
    METHODS ipv4_format            FOR TESTING.
    METHODS queue_overview_answers FOR TESTING.
    METHODS queue_restart_empty    FOR TESTING.
    METHODS queue_name_empty       FOR TESTING.
    METHODS queue_name_pattern     FOR TESTING.
    METHODS user_param_empty       FOR TESTING.
    METHODS param_ref_by_name      FOR TESTING.
    METHODS param_set_binds        FOR TESTING.
    METHODS param_set_unknown      FOR TESTING.
    METHODS param_set_too_long     FOR TESTING.
    METHODS subrc_zero             FOR TESTING.
    METHODS subrc_named            FOR TESTING.
    METHODS return_error_raises    FOR TESTING.
    METHODS return_success_passes  FOR TESTING.

    METHODS interface
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_util_context=>ty_t_fm_param.

ENDCLASS.


CLASS ltcl_fm_wrappers IMPLEMENTATION.

  METHOD interface.
    " one importing parameter of four characters
    result = VALUE #( ( paramclass = `I`
                        parameter  = `QNAME`
                        exid       = `C`
                        intlength  = 4 * zabaputil_cl_util_util_context=>cv_char_util_charsize ) ).
  ENDMETHOD.

  METHOD terminal_info_answers.
    TRY.
        zabaputil_cl_util_util_context=>context_get_terminal_info( ).
        cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the module
    ENDTRY.
  ENDMETHOD.

  METHOD ipv4_format.
    cl_abap_unit_assert=>assert_equals( exp = `10.0.255.1`
                                        act = zabaputil_cl_util_util_context=>context_format_ipv4( CONV xstring( `0A00FF01` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `192.168.0.17`
                                        act = zabaputil_cl_util_util_context=>context_format_ipv4( CONV xstring( `C0A80011` ) ) ).
    " no address: nothing, all zero, not four bytes
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>context_format_ipv4( CONV xstring( `` ) ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>context_format_ipv4( CONV xstring( `00000000` ) ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>context_format_ipv4( CONV xstring( `0A00FF` ) ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>context_format_ipv4( CONV xstring( `0A00FF0102` ) ) ).
  ENDMETHOD.

  METHOD queue_overview_answers.
    " a queue nobody has: no row
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>qrfc_in_get_overview(
                                                 qname = `ZABAPUTIL_NO_SUCH_QUEUE` ) ).
        cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the module
    ENDTRY.
  ENDMETHOD.

  METHOD queue_restart_empty.
    TRY.
        zabaputil_cl_util_util_context=>qrfc_in_restart( `` ).
        cl_abap_unit_assert=>fail( `no exception for an empty queue name` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `qrfc_in_restart:*` ).
    ENDTRY.
  ENDMETHOD.

  METHOD queue_name_empty.
    TRY.
        zabaputil_cl_util_util_context=>qrfc_in_set_name( `  ` ).
        cl_abap_unit_assert=>fail( `no exception for an empty queue name` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `qrfc_in_set_name:*` ).
    ENDTRY.
  ENDMETHOD.

  METHOD queue_name_pattern.
    TRY.
        zabaputil_cl_util_util_context=>qrfc_in_set_name( `ZABAPUTIL*` ).
        cl_abap_unit_assert=>fail( `no exception for a pattern` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `qrfc_in_set_name:*` ).
    ENDTRY.
  ENDMETHOD.

  METHOD user_param_empty.
    " refused before any module is called - with and without a commit
    TRY.
        zabaputil_cl_util_util_context=>param_set_user_default( val   = ``
                                                           value = `X` ).
        cl_abap_unit_assert=>fail( `no exception for an empty parameter id` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `param_set_user_default:*` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>param_set_user_default( val         = ` `
                                                           value       = `X`
                                                           uname       = `ZABAPUTIL_NONE`
                                                           with_commit = abap_false ).
        cl_abap_unit_assert=>fail( `no exception for an empty parameter id` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD param_ref_by_name.
    cl_abap_unit_assert=>assert_bound( zabaputil_cl_util_util_context=>sys_fm_param_ref( t_interface = interface( )
                                                                                    name        = `qname` ) ).
    cl_abap_unit_assert=>assert_not_bound( zabaputil_cl_util_util_context=>sys_fm_param_ref( t_interface = interface( )
                                                                                        name        = `CLIENT` ) ).
  ENDMETHOD.

  METHOD param_set_binds.
    DATA lt_param TYPE abap_func_parmbind_tab.
    FIELD-SYMBOLS <value> TYPE any.

    zabaputil_cl_util_util_context=>sys_fm_param_set( EXPORTING function    = `ZABAPUTIL_FM`
                                                           t_interface = interface( )
                                                           name        = `qname`
                                                           value       = `AB*`
                                                 CHANGING  t_param     = lt_param ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_param ) ).
    LOOP AT lt_param INTO DATA(ls_param).
      cl_abap_unit_assert=>assert_equals( exp = `QNAME`
                                          act = ls_param-name ).
      cl_abap_unit_assert=>assert_equals( exp = abap_func_exporting
                                          act = ls_param-kind ).
      ASSIGN ls_param-value->* TO <value>.
      cl_abap_unit_assert=>assert_equals( exp = `AB*`
                                          act = CONV string( <value> ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD param_set_unknown.
    DATA lt_param TYPE abap_func_parmbind_tab.

    TRY.
        zabaputil_cl_util_util_context=>sys_fm_param_set( EXPORTING function    = `ZABAPUTIL_FM`
                                                               t_interface = interface( )
                                                               name        = `CLIENT`
                                                               value       = `000`
                                                     CHANGING  t_param     = lt_param ).
        cl_abap_unit_assert=>fail( `no exception for a parameter the module does not have` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `ZABAPUTIL_FM*CLIENT*` ).
    ENDTRY.
    cl_abap_unit_assert=>assert_initial( lt_param ).
  ENDMETHOD.

  METHOD param_set_too_long.
    DATA lt_param TYPE abap_func_parmbind_tab.

    " a value that does not fit is refused, not cut
    TRY.
        zabaputil_cl_util_util_context=>sys_fm_param_set( EXPORTING function    = `ZABAPUTIL_FM`
                                                               t_interface = interface( )
                                                               name        = `QNAME`
                                                               value       = `ABCDE`
                                                     CHANGING  t_param     = lt_param ).
        cl_abap_unit_assert=>fail( `no exception for a value longer than the parameter` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `ZABAPUTIL_FM*ABCDE*QNAME*` ).
    ENDTRY.
    cl_abap_unit_assert=>assert_initial( lt_param ).
  ENDMETHOD.

  METHOD subrc_zero.
    zabaputil_cl_util_util_context=>sys_fm_raise_subrc(
        function    = `ZABAPUTIL_FM`
        subrc       = 0
        t_exception = VALUE #( ( name = `OTHERS` value = 1 ) ) ).
  ENDMETHOD.

  METHOD subrc_named.
    DATA(lt_exception) = VALUE abap_func_excpbind_tab( ( name = `INVALID_PARAMETER` value = 1 )
                                                        ( name = `SYSTEM_FAILED`     value = 2 ) ).
    TRY.
        zabaputil_cl_util_util_context=>sys_fm_raise_subrc( function    = `ZABAPUTIL_FM`
                                                       subrc       = 2
                                                       t_exception = lt_exception ).
        cl_abap_unit_assert=>fail( `no exception for sy-subrc 2` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `ZABAPUTIL_FM raised SYSTEM_FAILED*` ).
    ENDTRY.
    " a value no exception has
    TRY.
        zabaputil_cl_util_util_context=>sys_fm_raise_subrc( function    = `ZABAPUTIL_FM`
                                                       subrc       = 9
                                                       t_exception = lt_exception ).
        cl_abap_unit_assert=>fail( `no exception for sy-subrc 9` ).
      CATCH zabaputil_cx_util_util_error INTO lx.
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `ZABAPUTIL_FM raised OTHERS*` ).
    ENDTRY.
  ENDMETHOD.

  METHOD return_error_raises.
    DATA(lt_return) = VALUE zabaputil_cl_util_util_context=>ty_t_msg( ( type = `S` text = `saved` )
                                                                 ( type = `E` text = `user is locked` ) ).
    TRY.
        zabaputil_cl_util_util_context=>sys_fm_raise_return( function = `ZABAPUTIL_FM`
                                                        t_return = lt_return ).
        cl_abap_unit_assert=>fail( `no exception for a message of type E` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `ZABAPUTIL_FM:*user is locked*` ).
    ENDTRY.
  ENDMETHOD.

  METHOD return_success_passes.
    DATA(lt_return) = VALUE zabaputil_cl_util_util_context=>ty_t_msg( ( type = `S` text = `saved` )
                                                                 ( type = `W` text = `check the value` ) ).
    zabaputil_cl_util_util_context=>sys_fm_raise_return( function = `ZABAPUTIL_FM`
                                                    t_return = lt_return ).
    zabaputil_cl_util_util_context=>sys_fm_raise_return( function = `ZABAPUTIL_FM`
                                                    t_return = VALUE zabaputil_cl_util_util_context=>ty_t_msg( ) ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! BUSINESS DOCUMENT SERVICE (BDS)
"! Without a system: how a signature and its components become the
"! document list, how one document is cut out of them, and that every
"! public method answers a missing BDS (ABAP Cloud, the runtime here)
"! with zabaputil_cx_util_util_error.
"! ================================================================
CLASS ltcl_bds DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    " the lines of SBDST_SIGNATURE (BAPISIGNAT) and SBDST_COMPONENTS
    " (BAPICOMPON) as far as the methods read them
    TYPES:
      BEGIN OF ty_s_signature,
        doc_count  TYPE i,
        doc_id     TYPE c LENGTH 42,
        comp_count TYPE i,
        prop_name  TYPE c LENGTH 32,
        prop_value TYPE c LENGTH 255,
      END OF ty_s_signature.
    TYPES ty_t_signature TYPE STANDARD TABLE OF ty_s_signature WITH EMPTY KEY.
    TYPES:
      BEGIN OF ty_s_component,
        doc_count  TYPE i,
        comp_count TYPE i,
        comp_id    TYPE c LENGTH 255,
        mimetype   TYPE c LENGTH 128,
        comp_size  TYPE i,
      END OF ty_s_component.
    TYPES ty_t_component TYPE STANDARD TABLE OF ty_s_component WITH EMPTY KEY.

    METHODS sample
      EXPORTING
        signature  TYPE ty_t_signature
        components TYPE ty_t_component.

    METHODS docs_from_signature  FOR TESTING RAISING cx_static_check.
    METHODS docs_empty           FOR TESTING RAISING cx_static_check.
    METHODS doc_rows_one         FOR TESTING RAISING cx_static_check.
    METHODS doc_rows_unknown     FOR TESTING RAISING cx_static_check.
    METHODS comp_missing         FOR TESTING RAISING cx_static_check.
    METHODS without_bds_raises   FOR TESTING RAISING cx_static_check.
    METHODS save_without_file    FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_bds.


CLASS ltcl_bds IMPLEMENTATION.

  METHOD sample.
    " two documents: a signature image and a PDF without a MIME type
    signature = VALUE #(
        ( doc_count = 1 doc_id = `DOC_A` comp_count = 1 prop_name = `DESCRIPTION`       prop_value = `Signature` )
        ( doc_count = 1 doc_id = `DOC_A` comp_count = 1 prop_name = `BDS_DOCUMENTCLASS` prop_value = `PNG` )
        ( doc_count = 1 doc_id = `DOC_A` comp_count = 1 prop_name = `BDS_DOCUMENTTYPE`  prop_value = `BDS_IMAGE` )
        ( doc_count = 1 doc_id = `DOC_A` comp_count = 1 prop_name = `CREATED_BY`        prop_value = `DEVELOPER` )
        ( doc_count = 1 doc_id = `DOC_A` comp_count = 1 prop_name = `CREATED_AT`        prop_value = `20261130101500` )
        ( doc_count = 2 doc_id = `DOC_B` comp_count = 1 prop_name = `DESCRIPTION`       prop_value = `Offer` )
        ( doc_count = 2 doc_id = `DOC_B` comp_count = 1 prop_name = `LAST_CHANGED_BY`   prop_value = `OTHER` ) ).
    components = VALUE #(
        ( doc_count = 1 comp_count = 1 comp_id = `SIGNATURE_4711.png` mimetype = `image/png` comp_size = 1234 )
        ( doc_count = 2 comp_count = 1 comp_id = `offer.pdf`          comp_size = 50 )
        ( doc_count = 2 comp_count = 2 comp_id = `offer_part2.pdf`    comp_size = 25 ) ).
  ENDMETHOD.

  METHOD docs_from_signature.
    sample( IMPORTING signature  = DATA(lt_signature)
                      components = DATA(lt_components) ).

    DATA(lt_doc) = zabaputil_cl_util_util_context=>bds_docs( signature  = lt_signature
                                                        components = lt_components ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_doc ) ).
    DATA(ls_a) = lt_doc[ 1 ].
    cl_abap_unit_assert=>assert_equals( exp = `DOC_A`
                                        act = ls_a-doc_id ).
    cl_abap_unit_assert=>assert_equals( exp = `SIGNATURE_4711.png`
                                        act = ls_a-file_name ).
    cl_abap_unit_assert=>assert_equals( exp = `PNG`
                                        act = ls_a-file_ext ).
    cl_abap_unit_assert=>assert_equals( exp = `image/png`
                                        act = ls_a-mime_type ).
    cl_abap_unit_assert=>assert_equals( exp = `Signature`
                                        act = ls_a-description ).
    cl_abap_unit_assert=>assert_equals( exp = `PNG`
                                        act = ls_a-doc_class ).
    cl_abap_unit_assert=>assert_equals( exp = `BDS_IMAGE`
                                        act = ls_a-doc_type ).
    cl_abap_unit_assert=>assert_equals( exp = 1234
                                        act = ls_a-size ).
    cl_abap_unit_assert=>assert_equals( exp = `DEVELOPER`
                                        act = ls_a-created_by ).
    cl_abap_unit_assert=>assert_equals( exp = `20261130101500`
                                        act = ls_a-created_at ).

    " two components: the first one names the document, the sizes add up,
    " the MIME type comes from the extension
    DATA(ls_b) = lt_doc[ 2 ].
    cl_abap_unit_assert=>assert_equals( exp = `offer.pdf`
                                        act = ls_b-file_name ).
    cl_abap_unit_assert=>assert_equals( exp = 75
                                        act = ls_b-size ).
    cl_abap_unit_assert=>assert_equals( exp = `application/pdf`
                                        act = ls_b-mime_type ).
    cl_abap_unit_assert=>assert_equals( exp = `OTHER`
                                        act = ls_b-changed_by ).
  ENDMETHOD.

  METHOD docs_empty.
    DATA lt_signature  TYPE ty_t_signature.
    DATA lt_components TYPE ty_t_component.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>bds_docs( signature  = lt_signature
                                                                              components = lt_components ) ).
  ENDMETHOD.

  METHOD doc_rows_one.
    DATA lv_found TYPE abap_bool.
    sample( IMPORTING signature  = DATA(lt_signature)
                      components = DATA(lt_components) ).

    " the second document, numbered as the only one
    zabaputil_cl_util_util_context=>bds_doc_rows( EXPORTING doc_id     = ` DOC_B `
                                             IMPORTING found      = lv_found
                                             CHANGING  signature  = lt_signature
                                                       components = lt_components ).

    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = lv_found ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_signature ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_components ) ).
    LOOP AT lt_signature INTO DATA(ls_signature).
      cl_abap_unit_assert=>assert_equals( exp = 1
                                          act = ls_signature-doc_count ).
      cl_abap_unit_assert=>assert_equals( exp = `DOC_B`
                                          act = CONV string( ls_signature-doc_id ) ).
    ENDLOOP.
    LOOP AT lt_components INTO DATA(ls_component).
      cl_abap_unit_assert=>assert_equals( exp = 1
                                          act = ls_component-doc_count ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = `offer.pdf`
                                        act = CONV string( lt_components[ 1 ]-comp_id ) ).
  ENDMETHOD.

  METHOD doc_rows_unknown.
    DATA lv_found TYPE abap_bool.
    sample( IMPORTING signature  = DATA(lt_signature)
                      components = DATA(lt_components) ).

    " a doc_id of another object, or none: nothing found, nothing cut
    zabaputil_cl_util_util_context=>bds_doc_rows( EXPORTING doc_id     = `DOC_OF_SOMEBODY_ELSE`
                                             IMPORTING found      = lv_found
                                             CHANGING  signature  = lt_signature
                                                       components = lt_components ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = lv_found ).
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = lines( lt_signature ) ).

    zabaputil_cl_util_util_context=>bds_doc_rows( EXPORTING doc_id     = ``
                                             IMPORTING found      = lv_found
                                             CHANGING  signature  = lt_signature
                                                       components = lt_components ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = lv_found ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_components ) ).
  ENDMETHOD.

  METHOD comp_missing.
    DATA(ls_component) = VALUE ty_s_component( comp_id = ` a.png ` comp_size = 7 ).
    cl_abap_unit_assert=>assert_equals( exp = `a.png`
                                        act = zabaputil_cl_util_util_context=>bds_comp( line = ls_component
                                                                                   name = `COMP_ID` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `7`
                                        act = zabaputil_cl_util_util_context=>bds_comp( line = ls_component
                                                                                   name = `COMP_SIZE` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>bds_comp( line = ls_component
                                                                              name = `NO_SUCH_FIELD` ) ).
  ENDMETHOD.

  METHOD without_bds_raises.
    " no CL_BDS_DOCUMENT_SET here (ABAP Cloud or this runtime): every method
    " raises the one exception - never a dump, never an empty answer that
    " reads as "no documents"
    IF zabaputil_cl_util_util_context=>check_abap_cloud( ) = abap_false
        AND zabaputil_cl_util_util_context=>rtti_check_class_exists( `CL_BDS_DOCUMENT_SET` ) = abap_true.
      " a system with BDS: an unknown object has no documents, nothing raises
      RETURN.
    ENDIF.
    TRY.
        zabaputil_cl_util_util_context=>bds_list( classname  = `ZMY_SIGNATURES`
                                             object_key = `4711` ).
        cl_abap_unit_assert=>fail( `bds_list without BDS must raise` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_not_initial( lx->get_text( ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>bds_read( classname  = `ZMY_SIGNATURES`
                                             object_key = `4711`
                                             doc_id     = `DOC_A` ).
        cl_abap_unit_assert=>fail( `bds_read without BDS must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>bds_delete( classname  = `ZMY_SIGNATURES`
                                               object_key = `4711`
                                               doc_id     = `DOC_A` ).
        cl_abap_unit_assert=>fail( `bds_delete without BDS must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>bds_list_classes( ).
        cl_abap_unit_assert=>fail( `bds_list_classes without BDS must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>bds_list_keys( `ZMY_SIGNATURES` ).
        cl_abap_unit_assert=>fail( `bds_list_keys without BDS must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD save_without_file.
    TRY.
        zabaputil_cl_util_util_context=>bds_save( classname  = `ZMY_SIGNATURES`
                                             object_key = `4711`
                                             file_name  = `  `
                                             content    = CONV xstring( `00` ) ).
        cl_abap_unit_assert=>fail( `bds_save without a file name must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>bds_save( classname  = `ZMY_SIGNATURES`
                                             object_key = `4711`
                                             file_name  = `signature.png`
                                             content    = CONV xstring( `00` ) ).
        cl_abap_unit_assert=>fail( `bds_save without BDS must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.

" the report runtime helpers, synced back from abap-cloud-gui (2026-11) with their tests
CLASS ltcl_report_attri DEFINITION FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    DATA mv_text  TYPE string.
    DATA mt_range TYPE RANGE OF i.

ENDCLASS.


CLASS ltcl_report_ops DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    TYPES ty_t_range_i TYPE RANGE OF i.

    METHODS range_alpha_in FOR TESTING.

    METHODS range_empty_selects_all FOR TESTING.
    METHODS range_include_eq FOR TESTING.
    METHODS range_include_bt FOR TESTING.
    METHODS range_exclude FOR TESTING.
    METHODS range_only_exclude FOR TESTING.
    METHODS range_pattern FOR TESTING.
    METHODS range_to_text FOR TESTING.
    METHODS range_to_text_more_lines FOR TESTING.
    METHODS conv_to_text FOR TESTING.
    METHODS base64_round_trip FOR TESTING.
    METHODS escape_xml FOR TESTING.
    METHODS url_unescape_x FOR TESTING.
    METHODS mimetype_by_name FOR TESTING.
    METHODS check_boolean FOR TESTING.
    METHODS t_comp FOR TESTING.
    METHODS attri_name_by_ref FOR TESTING.
    METHODS fixed_values FOR TESTING.
    METHODS fixed_values_of_range FOR TESTING.
    METHODS no_value_help FOR TESTING.
    METHODS value_check_fixed_values FOR TESTING.
    METHODS dtel_name_and_docu FOR TESTING.
    METHODS binding_date_time FOR TESTING.
    METHODS binding_numbers FOR TESTING.
    METHODS binding_currency_unit FOR TESTING.
    METHODS binding_plain FOR TESTING.
    METHODS binding_comp FOR TESTING.
    METHODS like_of_a_pattern FOR TESTING.

ENDCLASS.


CLASS ltcl_report_attri IMPLEMENTATION.
ENDCLASS.


CLASS ltcl_report_ops IMPLEMENTATION.

  METHOD like_of_a_pattern.

    " the wildcards of SAP GUI as those of LIKE, LIKE's own escaped
    cl_abap_unit_assert=>assert_equals(
        exp = `KUNNR LIKE '47%' ESCAPE '#'`
        act = zabaputil_cl_util_util_context=>sql_like( column  = `kunnr`
                                                pattern = `47*` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `NAME LIKE 'A#_B_#%''%' ESCAPE '#'`
        act = zabaputil_cl_util_util_context=>sql_like( column  = `NAME`
                                                pattern = `A_B+%'*` ) ).
    " no wildcard - no restriction
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>sql_like( column  = `KUNNR`
                                                                           pattern = `4711` ) ).

  ENDMETHOD.

  METHOD range_alpha_in.

    DATA(lt_range) = zabaputil_cl_util_util_context=>range_alpha_in(
        VALUE #( ( sign = `I` option = `EQ` low = `4711` )
                 ( sign = `I` option = `BT` low = `1` high = `99` )
                 ( sign = `I` option = `CP` low = `47*` )
                 ( sign = `E` option = `EQ` low = `MAT-1` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `0000004711`
                                        act = lt_range[ 1 ]-low ).
    cl_abap_unit_assert=>assert_equals( exp = `0000000099`
                                        act = lt_range[ 2 ]-high ).
    cl_abap_unit_assert=>assert_equals( exp = `47*`
                                        act = lt_range[ 3 ]-low ).
    cl_abap_unit_assert=>assert_equals( exp = `MAT-1`
                                        act = lt_range[ 4 ]-low ).
    cl_abap_unit_assert=>assert_initial( lt_range[ 1 ]-high ).

  ENDMETHOD.

  METHOD range_empty_selects_all.

    DATA lt_range TYPE ty_t_range_i.

    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>range_check( val   = 5
                                                                                  range = lt_range ) ).

  ENDMETHOD.

  METHOD range_include_eq.

    DATA(lt_range) = VALUE ty_t_range_i( ( sign = `I` option = `EQ` low = 5 ) ).

    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>range_check( val   = 5
                                                                                  range = lt_range ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>range_check( val   = 6
                                                                                  range = lt_range ) ).

  ENDMETHOD.

  METHOD range_include_bt.

    DATA(lt_range) = VALUE ty_t_range_i( ( sign = `I` option = `BT` low = 10 high = 20 ) ).

    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>range_check( val   = 10
                                                                                  range = lt_range ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>range_check( val   = 20
                                                                                  range = lt_range ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>range_check( val   = 21
                                                                                  range = lt_range ) ).

  ENDMETHOD.

  METHOD range_exclude.

    DATA(lt_range) = VALUE ty_t_range_i( ( sign = `I` option = `BT` low = 10 high = 20 )
                                         ( sign = `E` option = `EQ` low = 15 ) ).

    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>range_check( val   = 14
                                                                                  range = lt_range ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>range_check( val   = 15
                                                                                  range = lt_range ) ).

  ENDMETHOD.

  METHOD range_only_exclude.

    DATA(lt_range) = VALUE ty_t_range_i( ( sign = `E` option = `GT` low = 100 ) ).

    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>range_check( val   = 50
                                                                                  range = lt_range ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>range_check( val   = 150
                                                                                  range = lt_range ) ).

  ENDMETHOD.

  METHOD range_pattern.

    TYPES ty_t_range_c TYPE RANGE OF string.
    DATA(lt_range) = VALUE ty_t_range_c( ( sign = `I` option = `CP` low = `L*` ) ).

    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>range_check( val   = `LH`
                                                                                  range = lt_range ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>range_check( val   = `AA`
                                                                                  range = lt_range ) ).

  ENDMETHOD.

  METHOD range_to_text.

    DATA(lt_range) = VALUE ty_t_range_i( ( sign = `I` option = `EQ` low = 5 )
                                         ( sign = `I` option = `BT` low = 10 high = 20 )
                                         ( sign = `E` option = `EQ` low = 15 ) ).

    cl_abap_unit_assert=>assert_equals( exp = `5; 10...20; !15`
                                        act = zabaputil_cl_util_util_context=>range_to_text( lt_range ) ).

    " sign and option in lower case read as in range_check( ) - the rows
    " lower-cased after they were built, a literal row must be upper case
    lt_range = VALUE #( ( sign = `I` option = `BT` low = 10 high = 20 )
                        ( sign = `E` option = `EQ` low = 15 )
                        ( sign = `I` option = `GT` low = 30 ) ).
    LOOP AT lt_range ASSIGNING FIELD-SYMBOL(<ls_range>).
      <ls_range>-sign   = to_lower( <ls_range>-sign ).
      <ls_range>-option = to_lower( <ls_range>-option ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = `10...20; !15; GT 30`
                                        act = zabaputil_cl_util_util_context=>range_to_text( lt_range ) ).

  ENDMETHOD.

  METHOD range_to_text_more_lines.

    DATA(lt_range) = VALUE ty_t_range_i( ( sign = `I` option = `EQ` low = 1 )
                                         ( sign = `I` option = `EQ` low = 2 )
                                         ( sign = `I` option = `EQ` low = 3 )
                                         ( sign = `I` option = `EQ` low = 4 )
                                         ( sign = `I` option = `EQ` low = 5 ) ).

    cl_abap_unit_assert=>assert_equals( exp = `1; 2; 3 (+2)`
                                        act = zabaputil_cl_util_util_context=>range_to_text( lt_range ) ).

  ENDMETHOD.

  METHOD conv_to_text.

    DATA lv_date TYPE d.

    cl_abap_unit_assert=>assert_equals( exp = `text`
                                        act = zabaputil_cl_util_util_context=>conv_to_text( `text` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `42`
                                        act = zabaputil_cl_util_util_context=>conv_to_text( 42 ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_to_text( lv_date ) ).

  ENDMETHOD.

  METHOD base64_round_trip.

    " one, two and three bytes of the last group - the padding of each
    DATA(lv_x) = CONV xstring( `48656C6C6F2C20E282AC21` ).
    DO 3 TIMES.
      DATA(lv_part) = lv_x(sy-index).
      DATA(lv_b64) = zabaputil_cl_util_util_context=>conv_encode_x_base64( lv_part ).
      cl_abap_unit_assert=>assert_equals( exp = lv_part
                                          act = zabaputil_cl_util_util_context=>conv_decode_x_base64( lv_b64 ) ).
    ENDDO.
    cl_abap_unit_assert=>assert_equals( exp = `SGVsbG8sIOKCrCE=`
                                        act = zabaputil_cl_util_util_context=>conv_encode_x_base64( lv_x ) ).
    cl_abap_unit_assert=>assert_equals( exp = lv_x
                                        act = zabaputil_cl_util_util_context=>conv_decode_x_base64( `SGVsbG8sIOKCrCE=` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Hello, €!`
                                        act = zabaputil_cl_util_util_context=>conv_get_string_by_xstring(
                                                  zabaputil_cl_util_util_context=>conv_decode_x_base64( `SGVsbG8s` && |\n| && `IOKCrCE=` ) ) ).

  ENDMETHOD.

  METHOD escape_xml.

    cl_abap_unit_assert=>assert_equals( exp = `plain text`
                                        act = zabaputil_cl_util_util_context=>c_escape_xml( `plain text` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a &amp; b &lt;c&gt; &quot;d&quot;`
                                        act = zabaputil_cl_util_util_context=>c_escape_xml( `a & b <c> "d"` ) ).
    " A, form feed, B, tab, C, line feed: the form feed is no character of
    " XML 1.0 and goes, tab and line feed are character references
    cl_abap_unit_assert=>assert_equals( exp = `AB&#x9;C&#xA;`
                                        act = zabaputil_cl_util_util_context=>c_escape_xml(
                                                  zabaputil_cl_util_util_context=>conv_get_string_by_xstring( CONV xstring( `410C4209430A` ) ) ) ).

  ENDMETHOD.

  METHOD url_unescape_x.

    " %XX a byte, a + stays, the rest UTF-8
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `6120622B63E282AC` )
                                        act = zabaputil_cl_util_util_context=>url_unescape_x( `a%20b+c%e2%82%AC` ) ).
    " no escape without two hex digits
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `255A5A2534` )
                                        act = zabaputil_cl_util_util_context=>url_unescape_x( `%ZZ%4` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>url_unescape_x( `` ) ).

  ENDMETHOD.

  METHOD mimetype_by_name.

    cl_abap_unit_assert=>assert_equals( exp = `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`
                                        act = zabaputil_cl_util_util_context=>file_get_mimetype( `Report.XLSX` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `text/plain`
                                        act = zabaputil_cl_util_util_context=>file_get_mimetype( ` notes.txt ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `application/octet-stream`
                                        act = zabaputil_cl_util_util_context=>file_get_mimetype( `archive.tar.gz` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `application/octet-stream`
                                        act = zabaputil_cl_util_util_context=>file_get_mimetype( `` ) ).

  ENDMETHOD.

  METHOD check_boolean.

    DATA lv_flag TYPE abap_bool.
    DATA lv_text TYPE string.

    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>rtti_check_boolean( lv_flag ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>rtti_check_boolean( lv_text ) ).

  ENDMETHOD.

  METHOD t_comp.

    TYPES:
      BEGIN OF ty_s_row,
        id   TYPE i,
        name TYPE string,
      END OF ty_s_row.
    DATA lt_row TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.

    DATA(lt_comp) = zabaputil_cl_util_util_context=>rtti_get_t_comp( lt_row ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_comp ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ID`
                                        act = lt_comp[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `NAME`
                                        act = lt_comp[ 2 ]-label ).

  ENDMETHOD.

  METHOD attri_name_by_ref.

    DATA(lo_app) = NEW ltcl_report_attri( ).
    DATA(lv_copy) = lo_app->mv_text.

    cl_abap_unit_assert=>assert_equals( exp = `MV_TEXT`
                                        act = zabaputil_cl_util_util_context=>attri_name_by_ref( app = lo_app
                                                                                        val = lo_app->mv_text ) ).
    cl_abap_unit_assert=>assert_equals( exp = `MT_RANGE`
                                        act = zabaputil_cl_util_util_context=>attri_name_by_ref( app = lo_app
                                                                                        val = lo_app->mt_range ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>attri_name_by_ref( app = lo_app
                                                                                   val = lv_copy ) ).

  ENDMETHOD.

  METHOD fixed_values.

    DATA lv_flag TYPE xsdboolean.

    DATA(lt_fix) = zabaputil_cl_util_util_context=>rtti_get_fixed_values( cl_abap_typedescr=>describe_by_data( lv_flag ) ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_fix ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_fix[ low = `X` ] ) ) ).

  ENDMETHOD.

  METHOD fixed_values_of_range.

    DATA lt_range TYPE RANGE OF xsdboolean.

    DATA(lo_descr) = zabaputil_cl_util_util_context=>rtti_get_value_descr( lt_range ).

    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>kind_elem
                                        act = lo_descr->kind ).
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>rtti_check_value_help( lo_descr ) ).

  ENDMETHOD.

  METHOD no_value_help.

    DATA lv_text TYPE string.
    DATA lv_char TYPE c LENGTH 10.

    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>rtti_check_value_help( cl_abap_typedescr=>describe_by_data( lv_text ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>rtti_check_value_help( cl_abap_typedescr=>describe_by_data( lv_char ) ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_value_table( cl_abap_typedescr=>describe_by_data( lv_char ) ) ).

  ENDMETHOD.

  METHOD value_check_fixed_values.

    DATA lv_flag  TYPE xsdboolean.
    DATA lv_plain TYPE c LENGTH 1.

    lv_flag = `Q`.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>value_check( lv_flag ) ).
    lv_flag = `X`.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>value_check( lv_flag ) ).
    " nothing to check against - and an initial value is no error
    lv_plain = `Q`.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>value_check( lv_plain ) ).
    CLEAR lv_flag.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>value_check( lv_flag ) ).

  ENDMETHOD.

  METHOD dtel_name_and_docu.

    DATA lv_carrid TYPE land1.
    DATA lt_range  TYPE RANGE OF land1.
    DATA lv_local  TYPE c LENGTH 3.

    cl_abap_unit_assert=>assert_equals( act = zabaputil_cl_util_util_context=>rtti_get_dtel_name( lv_carrid )
                                        exp = `LAND1` ).
    cl_abap_unit_assert=>assert_equals( act = zabaputil_cl_util_util_context=>rtti_get_dtel_name( lt_range )
                                        exp = `LAND1` ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_dtel_name( lv_local ) ).
    " a data element with documentation has paragraphs, one without none
    IF zabaputil_cl_util_util_context=>dtel_docu_check( `LAND1` ) = abap_true.
      cl_abap_unit_assert=>assert_not_initial( zabaputil_cl_util_util_context=>dtel_docu_read( `LAND1` ) ).
    ENDIF.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>dtel_docu_check( `ZZ_NO_SUCH_DTEL_42` ) ).

  ENDMETHOD.

  METHOD binding_date_time.

    DATA lv_date TYPE d.
    DATA lv_time TYPE t.

    cl_abap_unit_assert=>assert_equals(
        exp = `{path: '/DATE', type: 'DateType', formatOptions: {source: {pattern: 'yyyy-MM-dd'}}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `/DATE`
                                                        val  = lv_date ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `{path: 'TIME', type: 'TimeType', formatOptions: {source: {pattern: 'HH:mm:ss'}}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `TIME`
                                                        val  = lv_time ) ).

  ENDMETHOD.

  METHOD binding_numbers.

    DATA lv_int    TYPE i.
    DATA lv_packed TYPE p LENGTH 10 DECIMALS 3.
    DATA lv_float  TYPE f.

    cl_abap_unit_assert=>assert_equals(
        exp = `{path: 'N', type: 'IntType', formatOptions: {groupingEnabled: true}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `N`
                                                        val  = lv_int ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `{path: 'P', type: 'FloatType', formatOptions: {minFractionDigits: 3, maxFractionDigits: 3, groupingEnabled: true}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `P`
                                                        val  = lv_packed ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `{path: 'F', type: 'FloatType', formatOptions: {groupingEnabled: true}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `F`
                                                        val  = lv_float ) ).

  ENDMETHOD.

  METHOD binding_currency_unit.

    DATA lv_amount TYPE p LENGTH 10 DECIMALS 2.

    cl_abap_unit_assert=>assert_equals(
        exp = `{parts: [{path: 'PRICE'}, {path: 'CURRENCY'}], type: 'CurrType', formatOptions: {showMeasure: false}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path          = `PRICE`
                                                        val           = lv_amount
                                                        currency_path = `CURRENCY` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `{parts: [{path: 'MENGE'}, {path: 'MEINS'}], type: 'UnitType', formatOptions: {showMeasure: false}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path      = `MENGE`
                                                        val       = lv_amount
                                                        unit_path = `MEINS` ) ).

  ENDMETHOD.

  METHOD binding_plain.

    DATA lv_text TYPE string.
    DATA lv_char TYPE c LENGTH 10.
    DATA lv_flag TYPE abap_bool.

    cl_abap_unit_assert=>assert_equals( exp = `{TEXT}`
                                        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `TEXT`
                                                                                        val  = lv_text ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{/CHAR}`
                                        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `/CHAR`
                                                                                        val  = lv_char ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{FLAG}`
                                        act = zabaputil_cl_util_util_context=>ui5_binding_typed( path = `FLAG`
                                                                                        val  = lv_flag ) ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*CurrType: 'sap/ui/model/type/Currency'*`
                                         act = zabaputil_cl_util_util_context=>ui5_get_type_require( ) ).

  ENDMETHOD.

  METHOD binding_comp.

    TYPES:
      BEGIN OF ty_s_row,
        fldate TYPE d,
        price  TYPE p LENGTH 8 DECIMALS 2,
        text   TYPE string,
      END OF ty_s_row.
    DATA ls_row TYPE ty_s_row.

    cl_abap_unit_assert=>assert_equals(
        exp = `{path: 'FLDATE', type: 'DateType', formatOptions: {source: {pattern: 'yyyy-MM-dd'}}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed_comp( struc = ls_row
                                                             comp  = `fldate` ) ).
    " a local type has no DDIC reference field - the amount is a number
    cl_abap_unit_assert=>assert_equals(
        exp = `{path: 'PRICE', type: 'FloatType', formatOptions: {minFractionDigits: 2, maxFractionDigits: 2, groupingEnabled: true}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_typed_comp( struc = ls_row
                                                             comp  = `PRICE` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_ref_field( struc = ls_row
                                                                                   comp  = `PRICE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{TEXT}`
                                        act = zabaputil_cl_util_util_context=>ui5_binding_typed_comp( struc = ls_row
                                                                                             comp  = `TEXT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{MISSING}`
                                        act = zabaputil_cl_util_util_context=>ui5_binding_typed_comp( struc = ls_row
                                                                                             comp  = `MISSING` ) ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_input_checks DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS number_text_plain        FOR TESTING.
    METHODS number_text_separators   FOR TESTING.
    METHODS number_text_no_number    FOR TESTING.
    METHODS number_text_as_converted FOR TESTING.
    METHODS user_date_pattern        FOR TESTING.

ENDCLASS.


CLASS ltcl_input_checks IMPLEMENTATION.

  METHOD number_text_plain.

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_number_text( `42` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_number_text( `-7` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_number_text( `123-` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_number_text( `  3,14  ` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_number_text( `3.14` ) ).

  ENDMETHOD.

  METHOD number_text_separators.

    " what conv_string_to_number reads, check_is_numeric_string refuses
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_number_text( `1.234,56` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_number_text( `1,234,567.89` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_number_text( `1.234.567` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_number_text( `1 234,5` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_number_text( `1'234.5` ) ).

  ENDMETHOD.

  METHOD number_text_no_number.

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_number_text( `` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_number_text( `abc` ) ).
    " conv_string_to_number skips the letters and answers 12
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_number_text( `12abc` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_number_text( `-` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_number_text( `.` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_number_text( `1-2` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_number_text( `-1-` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_number_text( `1,234.5.6` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_number_text( `1e3` ) ).

  ENDMETHOD.

  METHOD number_text_as_converted.

    " a text the check lets through is the number conv_string_to_number reads
    DATA lv_number TYPE decfloat34.

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_number_text( `1.234,56-` ) ).
    lv_number = `-1234.56`.
    cl_abap_unit_assert=>assert_equals( exp = lv_number
                                        act = zabaputil_cl_util_util_context=>conv_string_to_number( `1.234,56-` ) ).

  ENDMETHOD.

  METHOD user_date_pattern.

    DATA lv_date TYPE d VALUE '20240305'.

    DATA(lv_pattern) = zabaputil_cl_util_util_context=>user_format_date_pattern( ).

    " one of the six patterns, whatever the user of the test has
    cl_abap_unit_assert=>assert_true( xsdbool( lv_pattern = `DD.MM.YYYY` OR lv_pattern = `MM/DD/YYYY` OR lv_pattern = `MM-DD-YYYY`
                                               OR lv_pattern = `YYYY.MM.DD` OR lv_pattern = `YYYY/MM/DD` OR lv_pattern = `YYYY-MM-DD` ) ).
    " and a date written with it is read back with it
    DATA(lv_text) = zabaputil_cl_util_util_context=>conv_date_to_string( val    = lv_date
                                                                    format = lv_pattern ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_date_valid( val    = lv_text
                                                                                     format = lv_pattern ) ).
    cl_abap_unit_assert=>assert_equals( exp = lv_date
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val    = lv_text
                                                                                              format = lv_pattern ) ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_bal_map DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_bal_map.

CLASS ltcl_bal_map DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      " the fields of BAL_S_MSG the mapping reads
      BEGIN OF ty_s_bal_msg,
        msgty     TYPE c LENGTH 1,
        msgid     TYPE c LENGTH 20,
        msgno     TYPE n LENGTH 3,
        msgv1     TYPE c LENGTH 50,
        probclass TYPE c LENGTH 1,
      END OF ty_s_bal_msg.

    METHODS problem_class_in_meta    FOR TESTING.
    METHODS no_problem_class_field   FOR TESTING.

ENDCLASS.


CLASS ltcl_bal_map IMPLEMENTATION.

  METHOD problem_class_in_meta.

    DATA ls_bal TYPE ty_s_bal_msg.

    " a free text: no message class, the text is the first variable
    ls_bal-msgty     = `E`.
    ls_bal-msgv1     = `Something failed`.
    ls_bal-probclass = `2`.
    DATA(ls_msg) = zabaputil_cl_util_util_context=>bal_std_map_msg( ls_bal ).

    cl_abap_unit_assert=>assert_equals( exp = `Something failed`
                                        act = ls_msg-text ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_msg-t_meta ) ).
    cl_abap_unit_assert=>assert_equals( exp = `PROBCLASS`
                                        act = ls_msg-t_meta[ 1 ]-n ).
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = ls_msg-t_meta[ 1 ]-v ).

    " a message without a class given still says so: the entry is there, empty
    CLEAR ls_bal-probclass.
    ls_msg = zabaputil_cl_util_util_context=>bal_std_map_msg( ls_bal ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_msg-t_meta ) ).
    cl_abap_unit_assert=>assert_initial( ls_msg-t_meta[ 1 ]-v ).

  ENDMETHOD.

  METHOD no_problem_class_field.

    TYPES:
      BEGIN OF ty_s_plain,
        msgty TYPE c LENGTH 1,
        msgv1 TYPE c LENGTH 50,
      END OF ty_s_plain.
    DATA ls_plain TYPE ty_s_plain.

    ls_plain-msgty = `I`.
    ls_plain-msgv1 = `Done`.
    DATA(ls_msg) = zabaputil_cl_util_util_context=>bal_std_map_msg( ls_plain ).

    cl_abap_unit_assert=>assert_initial( ls_msg-t_meta ).

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_report_helpers DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_row,
        name   TYPE string,
        amount TYPE i,
        day    TYPE d,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.

    METHODS rows
      RETURNING
        VALUE(result) TYPE ty_t_row.

    METHODS sort_by_order_two_fields FOR TESTING.
    METHODS sort_by_order_stable     FOR TESTING.
    METHODS sort_by_order_typed      FOR TESTING.
    METHODS sort_by_order_unknown    FOR TESTING.
    METHODS sort_index_subset        FOR TESTING.
    METHODS sort_index_nothing       FOR TESTING.
    METHODS csv_escape_cell          FOR TESTING.
    METHODS string_to_time           FOR TESTING.
    METHODS string_to_time_12h       FOR TESTING.
    METHODS string_to_time_invalid   FOR TESTING.
    METHODS edit_mask_left           FOR TESTING.
    METHODS edit_mask_right          FOR TESTING.
    METHODS edit_mask_exit           FOR TESTING.
    METHODS html_to_text             FOR TESTING.
    METHODS html_to_text_open_tag    FOR TESTING.
    METHODS currency_iso_fallback    FOR TESTING.

ENDCLASS.


CLASS ltcl_report_helpers IMPLEMENTATION.

  METHOD rows.

    result = VALUE #( ( name = `B` amount = 10 day = '20240105' )
                      ( name = `A` amount = 2  day = '20240103' )
                      ( name = `B` amount = 2  day = '20240101' )
                      ( name = `A` amount = 10 day = '20240102' ) ).

  ENDMETHOD.

  METHOD sort_by_order_two_fields.

    DATA(lt_row) = rows( ).
    zabaputil_cl_util_util_context=>itab_sort_by_order(
      EXPORTING order = VALUE #( ( name = `NAME` )
                                 ( name = `AMOUNT` descending = abap_true ) )
      CHANGING  tab   = lt_row ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_t_row( ( name = `A` amount = 10 day = '20240102' )
                                                              ( name = `A` amount = 2  day = '20240103' )
                                                              ( name = `B` amount = 10 day = '20240105' )
                                                              ( name = `B` amount = 2  day = '20240101' ) )
                                        act = lt_row ).

  ENDMETHOD.

  METHOD sort_by_order_stable.

    " rows that are equal in the sort field keep their order, both ways
    DATA(lt_row) = rows( ).
    zabaputil_cl_util_util_context=>itab_sort_by_order(
      EXPORTING order = VALUE #( ( name = `name` ) )
      CHANGING  tab   = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = '20240103'
                                        act = lt_row[ 1 ]-day ).
    cl_abap_unit_assert=>assert_equals( exp = '20240102'
                                        act = lt_row[ 2 ]-day ).

    lt_row = rows( ).
    zabaputil_cl_util_util_context=>itab_sort_by_order(
      EXPORTING order = VALUE #( ( name = `NAME` descending = abap_true ) )
      CHANGING  tab   = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = '20240105'
                                        act = lt_row[ 1 ]-day ).
    cl_abap_unit_assert=>assert_equals( exp = '20240101'
                                        act = lt_row[ 2 ]-day ).

  ENDMETHOD.

  METHOD sort_by_order_typed.

    " a number is compared as a number (2 before 10), a date as a date
    DATA(lt_row) = rows( ).
    zabaputil_cl_util_util_context=>itab_sort_by_order(
      EXPORTING order = VALUE #( ( name = `AMOUNT` )
                                 ( name = `DAY` descending = abap_true ) )
      CHANGING  tab   = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = '20240103'
                                        act = lt_row[ 1 ]-day ).
    cl_abap_unit_assert=>assert_equals( exp = '20240101'
                                        act = lt_row[ 2 ]-day ).
    cl_abap_unit_assert=>assert_equals( exp = '20240105'
                                        act = lt_row[ 3 ]-day ).
    cl_abap_unit_assert=>assert_equals( exp = '20240102'
                                        act = lt_row[ 4 ]-day ).

  ENDMETHOD.

  METHOD sort_by_order_unknown.

    " a field the rows do not have is skipped, no order leaves the table
    DATA(lt_row) = rows( ).
    zabaputil_cl_util_util_context=>itab_sort_by_order(
      EXPORTING order = VALUE #( ( name = `NO_SUCH_FIELD` )
                                 ( name = `DAY` ) )
      CHANGING  tab   = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = '20240101'
                                        act = lt_row[ 1 ]-day ).
    cl_abap_unit_assert=>assert_equals( exp = '20240105'
                                        act = lt_row[ 4 ]-day ).

    lt_row = rows( ).
    zabaputil_cl_util_util_context=>itab_sort_by_order(
      EXPORTING order = VALUE #( )
      CHANGING  tab   = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = rows( )
                                        act = lt_row ).

  ENDMETHOD.

  METHOD sort_index_subset.

    " only the numbers handed in are sorted - the table stays as it is
    DATA(lt_row) = rows( ).
    DATA(lt_index) = VALUE zabaputil_cl_util_util_context=>ty_t_index( ( 1 ) ( 3 ) ( 4 ) ).
    zabaputil_cl_util_util_context=>itab_sort_index(
      EXPORTING tab   = lt_row
                order = VALUE #( ( name = `DAY` ) )
      CHANGING  index = lt_index ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE zabaputil_cl_util_util_context=>ty_t_index( ( 3 ) ( 4 ) ( 1 ) )
                                        act = lt_index ).
    cl_abap_unit_assert=>assert_equals( exp = rows( )
                                        act = lt_row ).

  ENDMETHOD.

  METHOD sort_index_nothing.

    DATA(lt_row) = rows( ).
    DATA(lt_index) = VALUE zabaputil_cl_util_util_context=>ty_t_index( ( 2 ) ).
    zabaputil_cl_util_util_context=>itab_sort_index(
      EXPORTING tab   = lt_row
                order = VALUE #( ( name = `DAY` ) )
      CHANGING  index = lt_index ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabaputil_cl_util_util_context=>ty_t_index( ( 2 ) )
                                        act = lt_index ).

    " a number that points at no row stays where it is
    lt_index = VALUE #( ( 9 ) ( 1 ) ).
    zabaputil_cl_util_util_context=>itab_sort_index(
      EXPORTING tab   = lt_row
                order = VALUE #( ( name = `DAY` ) )
      CHANGING  index = lt_index ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_index ) ).

  ENDMETHOD.

  METHOD csv_escape_cell.

    cl_abap_unit_assert=>assert_equals( exp = `plain`
                                        act = zabaputil_cl_util_util_context=>csv_escape_cell( `plain` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `"a;b"`
                                        act = zabaputil_cl_util_util_context=>csv_escape_cell( `a;b` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a;b`
                                        act = zabaputil_cl_util_util_context=>csv_escape_cell( val       = `a;b`
                                                                                               separator = `,` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `"say ""hi"""`
                                        act = zabaputil_cl_util_util_context=>csv_escape_cell( `say "hi"` ) ).
    cl_abap_unit_assert=>assert_equals( exp = |"a\nb"|
                                        act = zabaputil_cl_util_util_context=>csv_escape_cell( |a\nb| ) ).

  ENDMETHOD.

  METHOD string_to_time.

    DATA lv_exp TYPE t.

    lv_exp = '143005'.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = zabaputil_cl_util_util_context=>conv_string_to_time( `14:30:05` ) ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = zabaputil_cl_util_util_context=>conv_string_to_time( `143005` ) ).
    lv_exp = '090700'.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = zabaputil_cl_util_util_context=>conv_string_to_time( `9:07` ) ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = zabaputil_cl_util_util_context=>conv_string_to_time( ` 09.07.00 ` ) ).

  ENDMETHOD.

  METHOD string_to_time_12h.

    DATA lv_exp TYPE t.

    lv_exp = '143000'.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = zabaputil_cl_util_util_context=>conv_string_to_time( `2:30 PM` ) ).
    lv_exp = '001500'.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = zabaputil_cl_util_util_context=>conv_string_to_time( `12:15:00 am` ) ).
    lv_exp = '121500'.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = zabaputil_cl_util_util_context=>conv_string_to_time( `12:15 PM` ) ).

  ENDMETHOD.

  METHOD string_to_time_invalid.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_string_to_time( `` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_string_to_time( `noon` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_string_to_time( `25:00` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_string_to_time( `12:60` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_string_to_time( `1430` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_string_to_time( `123:00` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_string_to_time( `1:2:3:4` ) ).

  ENDMETHOD.

  METHOD edit_mask_left.

    cl_abap_unit_assert=>assert_equals( exp = `12-34-56`
                                        act = zabaputil_cl_util_util_context=>text_edit_mask( val  = `123456`
                                                                                              mask = `__-__-__` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `12-34-56`
                                        act = zabaputil_cl_util_util_context=>text_edit_mask( val  = `123456`
                                                                                              mask = `LL__-__-__` ) ).
    " a value shorter than the mask leaves blanks, cut at the end
    cl_abap_unit_assert=>assert_equals( exp = `12-3 -`
                                        act = zabaputil_cl_util_util_context=>text_edit_mask( val  = `123`
                                                                                              mask = `__-__-__` ) ).
    " a longer one is cut
    cl_abap_unit_assert=>assert_equals( exp = `AB/C`
                                        act = zabaputil_cl_util_util_context=>text_edit_mask( val  = `ABCDEF`
                                                                                              mask = `__/_` ) ).

  ENDMETHOD.

  METHOD edit_mask_right.

    cl_abap_unit_assert=>assert_equals( exp = `1-23-45`
                                        act = zabaputil_cl_util_util_context=>text_edit_mask( val  = `12345`
                                                                                              mask = `RR__-__-__` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-  -12`
                                        act = zabaputil_cl_util_util_context=>text_edit_mask( val  = `12`
                                                                                              mask = `rr_-__-__` ) ).

  ENDMETHOD.

  METHOD edit_mask_exit.

    cl_abap_unit_assert=>assert_equals( exp = `4711`
                                        act = zabaputil_cl_util_util_context=>text_edit_mask( val  = `0000004711`
                                                                                              mask = `==ALPHA` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0000004711`
                                        act = zabaputil_cl_util_util_context=>text_edit_mask( val  = `0000004711`
                                                                                              mask = `==MATN1` ) ).

  ENDMETHOD.

  METHOD html_to_text.

    cl_abap_unit_assert=>assert_equals( exp = `plain`
                                        act = zabaputil_cl_util_util_context=>c_html_to_text( `plain` ) ).
    cl_abap_unit_assert=>assert_equals( exp = | one\n two\n|
                                        act = zabaputil_cl_util_util_context=>c_html_to_text( `<p>one</p><p class="x">two</P>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = |a\nb c|
                                        act = zabaputil_cl_util_util_context=>c_html_to_text( `a<br>b&nbsp;c` ) ).
    cl_abap_unit_assert=>assert_equals( exp = |  Head\n  x\n \n|
                                        act = zabaputil_cl_util_util_context=>c_html_to_text( `<div><h1>Head</h1><ul><li>x</li></ul></div>` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>c_html_to_text( `` ) ).

  ENDMETHOD.

  METHOD html_to_text_open_tag.

    " a tag that never closes ends the text
    cl_abap_unit_assert=>assert_equals( exp = `before `
                                        act = zabaputil_cl_util_util_context=>c_html_to_text( `before <b unfinished` ) ).

  ENDMETHOD.

  METHOD currency_iso_fallback.

    " where the currency table cannot be read (the transpiled runtime) ISO
    " 4217 answers; a system answers the same from its table
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabaputil_cl_util_util_context=>currency_get_decimals( `JPY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = zabaputil_cl_util_util_context=>currency_get_decimals( `kwd` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = zabaputil_cl_util_util_context=>currency_get_decimals( `EUR` ) ).

  ENDMETHOD.

ENDCLASS.


" ================================================================
" APPLICATION JOBS, INTERFACE MONITORING, WORKFLOW INBOX
" the parts that need no system: the request of an application job,
" the status helpers, the row mappings and the text helpers
" ================================================================
CLASS ltcl_job_monitor_wf DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_job_monitor_wf.

CLASS ltcl_job_monitor_wf DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS request
      IMPORTING
        template        TYPE string DEFAULT `ZMY_TEMPLATE`
        start_immediate TYPE abap_bool DEFAULT abap_true
        start_date      TYPE d OPTIONAL
        start_time      TYPE t OPTIONAL
        period_minutes  TYPE i DEFAULT 0
        period_days     TYPE i DEFAULT 0
        period_weeks    TYPE i DEFAULT 0
        period_months   TYPE i DEFAULT 0
      RETURNING
        VALUE(result)   TYPE zabaputil_cl_util_util_context=>ty_s_apj_request.

    METHODS cloud_no_template      FOR TESTING RAISING cx_static_check.
    METHODS cloud_immediate        FOR TESTING RAISING cx_static_check.
    METHODS cloud_start_timestamp  FOR TESTING RAISING cx_static_check.
    METHODS cloud_no_start         FOR TESTING RAISING cx_static_check.
    METHODS cloud_period_days      FOR TESTING RAISING cx_static_check.
    METHODS cloud_period_weeks     FOR TESTING RAISING cx_static_check.
    METHODS cloud_period_refused   FOR TESTING RAISING cx_static_check.
    METHODS cloud_params           FOR TESTING RAISING cx_static_check.
    METHODS cloud_params_refused   FOR TESTING RAISING cx_static_check.
    METHODS status_final           FOR TESTING RAISING cx_static_check.
    METHODS cancel_action          FOR TESTING RAISING cx_static_check.
    METHODS cancel_empty           FOR TESTING RAISING cx_static_check.
    METHODS status_and_runtime     FOR TESTING RAISING cx_static_check.
    METHODS sql_dates              FOR TESTING RAISING cx_static_check.
    METHODS row_text               FOR TESTING RAISING cx_static_check.
    METHODS queue_row              FOR TESTING RAISING cx_static_check.
    METHODS trfc_row               FOR TESTING RAISING cx_static_check.
    METHODS idoc_docnum            FOR TESTING RAISING cx_static_check.
    METHODS idoc_row               FOR TESTING RAISING cx_static_check.
    METHODS idoc_text              FOR TESTING RAISING cx_static_check.
    METHODS idoc_status_row        FOR TESTING RAISING cx_static_check.
    METHODS dump_flist             FOR TESTING RAISING cx_static_check.
    METHODS dump_row               FOR TESTING RAISING cx_static_check.
    METHODS searches_answer        FOR TESTING RAISING cx_static_check.
    METHODS wf_id                  FOR TESTING RAISING cx_static_check.
    METHODS wf_messages            FOR TESTING RAISING cx_static_check.
    METHODS wf_item_row            FOR TESTING RAISING cx_static_check.
    METHODS wf_commit              FOR TESTING RAISING cx_static_check.
    METHODS wf_calls_refuse        FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_job_monitor_wf IMPLEMENTATION.

  METHOD request.
    result = zabaputil_cl_util_util_context=>job_cloud_request(
                 template        = template
                 job_text        = ``
                 start_immediate = start_immediate
                 start_date      = start_date
                 start_time      = start_time
                 period_minutes  = period_minutes
                 period_hours    = 0
                 period_days     = period_days
                 period_weeks    = period_weeks
                 period_months   = period_months
                 t_param         = VALUE #( )
                 today           = '20270111'
                 tz              = `UTC` ).
  ENDMETHOD.

  METHOD cloud_no_template.
    TRY.
        request( template = `` ).
        cl_abap_unit_assert=>fail( `no exception without a template` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `job_submit:*template*` ).
    ENDTRY.
    TRY.
        request( template = `ZABAPUTIL_A_TEMPLATE_NAME_OF_MORE_THAN_40_CHARACTERS` ).
        cl_abap_unit_assert=>fail( `no exception for a name that is too long` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD cloud_immediate.
    DATA(ls_request) = request( template = ` zmy_template ` ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMY_TEMPLATE`
                                        act = ls_request-template ).
    " without a text the job is described by its template
    cl_abap_unit_assert=>assert_equals( exp = `ZMY_TEMPLATE`
                                        act = ls_request-job_text ).
    cl_abap_unit_assert=>assert_true( ls_request-start-start_immediately ).
    cl_abap_unit_assert=>assert_initial( ls_request-start-timestamp ).
    cl_abap_unit_assert=>assert_false( ls_request-periodic ).
    cl_abap_unit_assert=>assert_initial( ls_request-scheduling ).
  ENDMETHOD.

  METHOD cloud_start_timestamp.
    DATA lv_stamp TYPE p LENGTH 8 DECIMALS 0.

    " a start wins over start_immediate
    DATA(ls_request) = request( start_date = '20270115'
                                start_time = '220000' ).
    lv_stamp = '20270115220000'.
    cl_abap_unit_assert=>assert_false( ls_request-start-start_immediately ).
    cl_abap_unit_assert=>assert_equals( exp = lv_stamp
                                        act = ls_request-start-timestamp ).
    " a time alone is a time of today
    ls_request = request( start_time = '063000' ).
    lv_stamp = '20270111063000'.
    cl_abap_unit_assert=>assert_equals( exp = lv_stamp
                                        act = ls_request-start-timestamp ).
  ENDMETHOD.

  METHOD cloud_no_start.
    TRY.
        request( start_immediate = abap_false ).
        cl_abap_unit_assert=>fail( `no exception for a job without a start` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `job_submit:*start*` ).
    ENDTRY.
  ENDMETHOD.

  METHOD cloud_period_days.
    DATA(ls_request) = request( period_days = 2 ).
    cl_abap_unit_assert=>assert_true( ls_request-periodic ).
    cl_abap_unit_assert=>assert_equals( exp = `D`
                                        act = CONV string( ls_request-scheduling-periodic_granularity ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = CONV i( ls_request-scheduling-periodic_value ) ).
    cl_abap_unit_assert=>assert_equals( exp = `UTC`
                                        act = CONV string( ls_request-scheduling-timezone ) ).
    cl_abap_unit_assert=>assert_initial( ls_request-scheduling-weekday_info ).
  ENDMETHOD.

  METHOD cloud_period_weeks.
    " 2027-01-15 is a Friday
    DATA(ls_request) = request( start_date   = '20270115'
                                period_weeks = 1 ).
    cl_abap_unit_assert=>assert_equals( exp = `W`
                                        act = CONV string( ls_request-scheduling-periodic_granularity ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = CONV i( ls_request-scheduling-periodic_value ) ).
    cl_abap_unit_assert=>assert_true( ls_request-scheduling-weekday_info-on_friday ).
    cl_abap_unit_assert=>assert_false( ls_request-scheduling-weekday_info-on_monday ).
    cl_abap_unit_assert=>assert_false( ls_request-scheduling-weekday_info-on_saturday ).
    " started at once: the weekday of today, a Monday
    ls_request = request( period_weeks = 2 ).
    cl_abap_unit_assert=>assert_true( ls_request-scheduling-weekday_info-on_monday ).
    cl_abap_unit_assert=>assert_false( ls_request-scheduling-weekday_info-on_friday ).
  ENDMETHOD.

  METHOD cloud_period_refused.
    TRY.
        request( period_minutes = 30 ).
        cl_abap_unit_assert=>fail( `no exception for a period in minutes` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `job_submit:*days or weeks*` ).
    ENDTRY.
    TRY.
        request( period_months = 1 ).
        cl_abap_unit_assert=>fail( `no exception for a period in months` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        request( period_days  = 1
                 period_weeks = 1 ).
        cl_abap_unit_assert=>fail( `no exception for two units` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        request( period_days = 1000 ).
        cl_abap_unit_assert=>fail( `no exception for a period of four digits` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD cloud_params.
    " a row without sign and option is I EQ - blank through a variable: the
    " literal space is no permitted value for a selection row (SAP check)
    DATA lv_blank TYPE c LENGTH 1.
    DATA(lt_param) = zabaputil_cl_util_util_context=>job_cloud_params(
                         VALUE #( ( name    = ` p_bukrs `
                                    t_range = VALUE #( ( sign = lv_blank option = lv_blank low = `1000` ) ) )
                                  ( name    = `S_DATE`
                                    t_range = VALUE #( ( sign = `E` option = `BT` low = `20270101` high = `20270131` ) ) )
                                  ( name    = `P_TEST` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_param ) ).
    cl_abap_unit_assert=>assert_equals( exp = `P_BUKRS`
                                        act = lt_param[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `I`
                                        act = CONV string( lt_param[ 1 ]-t_range[ 1 ]-sign ) ).
    cl_abap_unit_assert=>assert_equals( exp = `EQ`
                                        act = CONV string( lt_param[ 1 ]-t_range[ 1 ]-option ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1000`
                                        act = lt_param[ 1 ]-t_range[ 1 ]-low ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = CONV string( lt_param[ 2 ]-t_range[ 1 ]-sign ) ).
    cl_abap_unit_assert=>assert_equals( exp = `BT`
                                        act = CONV string( lt_param[ 2 ]-t_range[ 1 ]-option ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20270131`
                                        act = lt_param[ 2 ]-t_range[ 1 ]-high ).
    cl_abap_unit_assert=>assert_initial( lt_param[ 3 ]-t_range ).
  ENDMETHOD.

  METHOD cloud_params_refused.
    DATA lv_blank TYPE c LENGTH 1.
    TRY.
        zabaputil_cl_util_util_context=>job_cloud_params( VALUE #( ( name = ` ` ) ) ).
        cl_abap_unit_assert=>fail( `no exception for a row without a name` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>job_cloud_params(
            VALUE #( ( name    = `P_TEXT`
                       t_range = VALUE #( ( sign   = lv_blank
                                            option = lv_blank
                                            low    = repeat( val = `x`
                                                             occ = 256 ) ) ) ) ) ).
        cl_abap_unit_assert=>fail( `no exception for a value of 256 characters` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `*P_TEXT*255*` ).
    ENDTRY.
  ENDMETHOD.

  METHOD status_final.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>job_status_is_final( `F` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>job_status_is_final( `A` ) ).
    " a letter that is none of a waiting or running job
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>job_status_is_final( `C` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>job_status_is_final( `R` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>job_status_is_final( `P` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>job_status_is_final( `S` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>job_status_is_final( `Y` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>job_status_is_final( `Z` ) ).
    " no such job
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>job_status_is_final( `` ) ).
  ENDMETHOD.

  METHOD cancel_action.
    cl_abap_unit_assert=>assert_equals( exp = `ABORT`
                                        act = zabaputil_cl_util_util_context=>job_cancel_action( `R` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `DELETE`
                                        act = zabaputil_cl_util_util_context=>job_cancel_action( `P` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `DELETE`
                                        act = zabaputil_cl_util_util_context=>job_cancel_action( `S` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `DELETE`
                                        act = zabaputil_cl_util_util_context=>job_cancel_action( `Y` ) ).
    " finished, cancelled: the job and its log stay
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>job_cancel_action( `F` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>job_cancel_action( `A` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>job_cancel_action( `` ) ).
  ENDMETHOD.

  METHOD cancel_empty.
    TRY.
        zabaputil_cl_util_util_context=>job_cancel( jobname  = ``
                                                    jobcount = `` ).
        cl_abap_unit_assert=>fail( `no exception for an empty job` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                             exp = `job_cancel:*` ).
    ENDTRY.
    " a job nobody has
    TRY.
        zabaputil_cl_util_util_context=>job_cancel( jobname  = `ZABAPUTIL_NO_SUCH_JOB`
                                                    jobcount = `99999999` ).
        cl_abap_unit_assert=>fail( `no exception for a job that does not exist` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD status_and_runtime.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>job_get_status( jobname  = ``
                                                                                         jobcount = `` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>job_get_status(
                                             jobname  = `ZABAPUTIL_NO_SUCH_JOB`
                                             jobcount = `99999999` ) ).
    " a unit test does not run in a background job
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>job_get_runtime_info( ) ).
  ENDMETHOD.

  METHOD sql_dates.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>filter_sql_add_dates(
                                             where     = ``
                                             column    = `CREDAT`
                                             date_from = '00000000'
                                             date_to   = '00000000' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `CREDAT >= '20270101'`
                                        act = zabaputil_cl_util_util_context=>filter_sql_add_dates(
                                                  where     = ``
                                                  column    = `CREDAT`
                                                  date_from = '20270101'
                                                  date_to   = '00000000' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `( ( STATUS = '51' ) AND CREDAT >= '20270101' ) AND CREDAT <= '20270131'`
                                        act = zabaputil_cl_util_util_context=>filter_sql_add_dates(
                                                  where     = `STATUS = '51'`
                                                  column    = `CREDAT`
                                                  date_from = '20270101'
                                                  date_to   = '20270131' ) ).
  ENDMETHOD.

  METHOD row_text.
    DATA:
      BEGIN OF ls_row,
        name  TYPE c LENGTH 10 VALUE ` ab `,
        count TYPE i VALUE 12,
      END OF ls_row.
    cl_abap_unit_assert=>assert_equals( exp = `ab`
                                        act = zabaputil_cl_util_util_context=>row_get_text( row  = ls_row
                                                                                            name = `name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `12`
                                        act = zabaputil_cl_util_util_context=>row_get_text( row  = ls_row
                                                                                            name = `COUNT` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>row_get_text( row  = ls_row
                                                                                       name = `NO_SUCH` ) ).
  ENDMETHOD.

  METHOD queue_row.
    DATA:
      BEGIN OF ls_row,
        mandt   TYPE c LENGTH 3 VALUE `100`,
        qname   TYPE c LENGTH 24 VALUE `ZQUEUE`,
        dest    TYPE c LENGTH 32 VALUE `ZDEST`,
        qstate  TYPE c LENGTH 8 VALUE `SYSFAIL`,
        qdeep   TYPE i VALUE 7,
        errmess TYPE c LENGTH 73 VALUE `no connection`,
      END OF ls_row.
    DATA(ls_queue) = zabaputil_cl_util_util_context=>qrfc_map_queue( ls_row ).
    cl_abap_unit_assert=>assert_equals( exp = `100`
                                        act = ls_queue-client ).
    cl_abap_unit_assert=>assert_equals( exp = `ZQUEUE`
                                        act = ls_queue-qname ).
    cl_abap_unit_assert=>assert_equals( exp = `ZDEST`
                                        act = ls_queue-dest ).
    cl_abap_unit_assert=>assert_equals( exp = `SYSFAIL`
                                        act = ls_queue-qstate ).
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = ls_queue-qdeep ).
    cl_abap_unit_assert=>assert_equals( exp = `no connection`
                                        act = ls_queue-errmess ).
  ENDMETHOD.

  METHOD trfc_row.
    DATA:
      BEGIN OF ls_row,
        arfcipid   TYPE c LENGTH 8 VALUE `0A0B0C0D`,
        arfcpid    TYPE c LENGTH 4 VALUE `1234`,
        arfctime   TYPE c LENGTH 8 VALUE `65A1B2C3`,
        arfctidcnt TYPE c LENGTH 4 VALUE `0001`,
        arfcdest   TYPE c LENGTH 32 VALUE `ZDEST`,
        arfcluwcnt TYPE c LENGTH 8 VALUE `00000002`,
        arfcstate  TYPE c LENGTH 8 VALUE `CPICERR`,
        arfcfnam   TYPE c LENGTH 30 VALUE `Z_MY_FUNCTION`,
        arfcuzeit  TYPE t VALUE '101112',
        arfcdatum  TYPE d VALUE '20270115',
        arfcuser   TYPE c LENGTH 12 VALUE `DEVELOPER`,
        arfcretrys TYPE n LENGTH 4 VALUE `0003`,
        arfctcode  TYPE c LENGTH 20 VALUE `VA01`,
        arfcrhost  TYPE c LENGTH 20 VALUE `host01`,
        arfcmsg    TYPE c LENGTH 50 VALUE `partner not reached`,
      END OF ls_row.
    DATA(ls_trfc) = zabaputil_cl_util_util_context=>trfc_map_row( ls_row ).
    cl_abap_unit_assert=>assert_equals( exp = `0A0B0C0D123465A1B2C30001`
                                        act = ls_trfc-tid ).
    cl_abap_unit_assert=>assert_equals( exp = `00000002`
                                        act = ls_trfc-luw_count ).
    cl_abap_unit_assert=>assert_equals( exp = `ZDEST`
                                        act = ls_trfc-dest ).
    cl_abap_unit_assert=>assert_equals( exp = `Z_MY_FUNCTION`
                                        act = ls_trfc-function ).
    cl_abap_unit_assert=>assert_equals( exp = `CPICERR`
                                        act = ls_trfc-status ).
    cl_abap_unit_assert=>assert_equals( exp = `partner not reached`
                                        act = ls_trfc-error_text ).
    cl_abap_unit_assert=>assert_equals( exp = `DEVELOPER`
                                        act = ls_trfc-user ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20270115' )
                                        act = ls_trfc-date ).
    cl_abap_unit_assert=>assert_equals( exp = CONV t( '101112' )
                                        act = ls_trfc-time ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = ls_trfc-retries ).
    cl_abap_unit_assert=>assert_equals( exp = `VA01`
                                        act = ls_trfc-tcode ).
    cl_abap_unit_assert=>assert_equals( exp = `host01`
                                        act = ls_trfc-host ).
  ENDMETHOD.

  METHOD idoc_docnum.
    cl_abap_unit_assert=>assert_equals( exp = `0000000000004711`
                                        act = zabaputil_cl_util_util_context=>idoc_docnum_in( ` 4711 ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0000000000004711`
                                        act = zabaputil_cl_util_util_context=>idoc_docnum_in( `0000000000004711` ) ).
    " a pattern stays what it is
    cl_abap_unit_assert=>assert_equals( exp = `*4711`
                                        act = zabaputil_cl_util_util_context=>idoc_docnum_in( `*4711` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>idoc_docnum_in( `` ) ).
  ENDMETHOD.

  METHOD idoc_row.
    DATA:
      BEGIN OF ls_row,
        docnum TYPE n LENGTH 16 VALUE `0000000000004711`,
        status TYPE c LENGTH 2 VALUE `51`,
        direct TYPE c LENGTH 1 VALUE `2`,
        mestyp TYPE c LENGTH 30 VALUE `ORDERS`,
        idoctp TYPE c LENGTH 30 VALUE `ORDERS05`,
        cimtyp TYPE c LENGTH 30 VALUE `ZORDERS05`,
        sndpor TYPE c LENGTH 10 VALUE `SAPABC`,
        sndprt TYPE c LENGTH 2 VALUE `LS`,
        sndprn TYPE c LENGTH 10 VALUE `ABCCLNT100`,
        rcvpor TYPE c LENGTH 10 VALUE `SAPXYZ`,
        rcvprt TYPE c LENGTH 2 VALUE `KU`,
        rcvprn TYPE c LENGTH 10 VALUE `0000001000`,
        credat TYPE d VALUE '20270115',
        cretim TYPE t VALUE '101112',
        upddat TYPE d VALUE '20270116',
        updtim TYPE t VALUE '111213',
      END OF ls_row.
    DATA(ls_idoc) = zabaputil_cl_util_util_context=>idoc_map_row( ls_row ).
    cl_abap_unit_assert=>assert_equals( exp = `0000000000004711`
                                        act = ls_idoc-docnum ).
    cl_abap_unit_assert=>assert_equals( exp = `51`
                                        act = ls_idoc-status ).
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = ls_idoc-direction ).
    cl_abap_unit_assert=>assert_equals( exp = `ORDERS`
                                        act = ls_idoc-message_type ).
    cl_abap_unit_assert=>assert_equals( exp = `ORDERS05`
                                        act = ls_idoc-basic_type ).
    cl_abap_unit_assert=>assert_equals( exp = `ZORDERS05`
                                        act = ls_idoc-extension ).
    cl_abap_unit_assert=>assert_equals( exp = `SAPABC`
                                        act = ls_idoc-sender_port ).
    cl_abap_unit_assert=>assert_equals( exp = `LS`
                                        act = ls_idoc-sender_type ).
    cl_abap_unit_assert=>assert_equals( exp = `ABCCLNT100`
                                        act = ls_idoc-sender_partner ).
    cl_abap_unit_assert=>assert_equals( exp = `SAPXYZ`
                                        act = ls_idoc-receiver_port ).
    cl_abap_unit_assert=>assert_equals( exp = `KU`
                                        act = ls_idoc-receiver_type ).
    cl_abap_unit_assert=>assert_equals( exp = `0000001000`
                                        act = ls_idoc-receiver_partner ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20270115' )
                                        act = ls_idoc-created_date ).
    cl_abap_unit_assert=>assert_equals( exp = CONV t( '101112' )
                                        act = ls_idoc-created_time ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20270116' )
                                        act = ls_idoc-changed_date ).
    cl_abap_unit_assert=>assert_equals( exp = CONV t( '111213' )
                                        act = ls_idoc-changed_time ).
  ENDMETHOD.

  METHOD idoc_text.
    cl_abap_unit_assert=>assert_equals( exp = `Partner 1000 of type KU not found`
                                        act = zabaputil_cl_util_util_context=>idoc_status_text(
                                                  text = `Partner & of type & not found`
                                                  v1   = `1000`
                                                  v2   = `KU` ) ).
    " by number, in any order
    cl_abap_unit_assert=>assert_equals( exp = `KU 1000`
                                        act = zabaputil_cl_util_util_context=>idoc_status_text(
                                                  text = `&2 &1`
                                                  v1   = `1000`
                                                  v2   = `KU` ) ).
    " a value that holds the placeholder is not read again
    cl_abap_unit_assert=>assert_equals( exp = `A&B and C`
                                        act = zabaputil_cl_util_util_context=>idoc_status_text(
                                                  text = `& and &`
                                                  v1   = `A&B`
                                                  v2   = `C` ) ).
    " more placeholders than values
    cl_abap_unit_assert=>assert_equals( exp = `a b c d`
                                        act = zabaputil_cl_util_util_context=>idoc_status_text(
                                                  text = `& & & & &`
                                                  v1   = `a`
                                                  v2   = `b`
                                                  v3   = `c`
                                                  v4   = `d` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `no placeholder`
                                        act = zabaputil_cl_util_util_context=>idoc_status_text( `no placeholder` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>idoc_status_text( `` ) ).
  ENDMETHOD.

  METHOD idoc_status_row.
    DATA:
      BEGIN OF ls_row,
        docnum TYPE n LENGTH 16 VALUE `0000000000004711`,
        logdat TYPE d VALUE '20270115',
        logtim TYPE t VALUE '101112',
        countr TYPE n LENGTH 16 VALUE `0000000000000002`,
        status TYPE c LENGTH 2 VALUE `51`,
        uname  TYPE c LENGTH 12 VALUE `DEVELOPER`,
        repid  TYPE c LENGTH 30 VALUE `SAPLZORDERS`,
        statxt TYPE c LENGTH 70 VALUE `Material & does not exist in plant &`,
        segnum TYPE n LENGTH 6 VALUE `000003`,
        segfld TYPE c LENGTH 30 VALUE `MATNR`,
        stapa1 TYPE c LENGTH 50 VALUE `M-01`,
        stapa2 TYPE c LENGTH 50 VALUE `1000`,
        stapa3 TYPE c LENGTH 50,
        stapa4 TYPE c LENGTH 50,
        statyp TYPE c LENGTH 1 VALUE `E`,
        stamid TYPE c LENGTH 20 VALUE `ZMSG`,
        stamno TYPE n LENGTH 3 VALUE `017`,
      END OF ls_row.
    DATA(ls_status) = zabaputil_cl_util_util_context=>idoc_map_status( ls_row ).
    cl_abap_unit_assert=>assert_equals( exp = `0000000000000002`
                                        act = ls_status-counter ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20270115' )
                                        act = ls_status-date ).
    cl_abap_unit_assert=>assert_equals( exp = CONV t( '101112' )
                                        act = ls_status-time ).
    cl_abap_unit_assert=>assert_equals( exp = `51`
                                        act = ls_status-status ).
    cl_abap_unit_assert=>assert_equals( exp = `Material M-01 does not exist in plant 1000`
                                        act = ls_status-text ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = ls_status-msgtype ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMSG`
                                        act = ls_status-msgid ).
    cl_abap_unit_assert=>assert_equals( exp = `017`
                                        act = ls_status-msgno ).
    cl_abap_unit_assert=>assert_equals( exp = `DEVELOPER`
                                        act = ls_status-user ).
    cl_abap_unit_assert=>assert_equals( exp = `SAPLZORDERS`
                                        act = ls_status-program ).
    cl_abap_unit_assert=>assert_equals( exp = `000003`
                                        act = ls_status-segment ).
    cl_abap_unit_assert=>assert_equals( exp = `MATNR`
                                        act = ls_status-field ).
  ENDMETHOD.

  METHOD dump_flist.
    DATA(lt_field) = zabaputil_cl_util_util_context=>dump_parse_flist( `FC014MESSAGE_TYPE_XAP008SAPLZFOOAI004ZINC` ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_field ) ).
    cl_abap_unit_assert=>assert_equals( exp = `FC`
                                        act = lt_field[ 1 ]-n ).
    cl_abap_unit_assert=>assert_equals( exp = `MESSAGE_TYPE_X`
                                        act = lt_field[ 1 ]-v ).
    cl_abap_unit_assert=>assert_equals( exp = `AP`
                                        act = lt_field[ 2 ]-n ).
    cl_abap_unit_assert=>assert_equals( exp = `SAPLZFOO`
                                        act = lt_field[ 2 ]-v ).
    cl_abap_unit_assert=>assert_equals( exp = `ZINC`
                                        act = lt_field[ 3 ]-v ).
    " a value cut off at the end of the row, and what is no field list
    lt_field = zabaputil_cl_util_util_context=>dump_parse_flist( `FC020TIME_OUT` ).
    cl_abap_unit_assert=>assert_equals( exp = `TIME_OUT`
                                        act = lt_field[ 1 ]-v ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>dump_parse_flist( `` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>dump_parse_flist( `no field list` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>dump_parse_flist( `FC` ) ).
  ENDMETHOD.

  METHOD dump_row.
    DATA:
      BEGIN OF ls_row,
        datum TYPE d VALUE '20270115',
        uzeit TYPE t VALUE '101112',
        ahost TYPE c LENGTH 32 VALUE `host01_ABC_00`,
        uname TYPE c LENGTH 12 VALUE `DEVELOPER`,
        mandt TYPE c LENGTH 3 VALUE `100`,
        modno TYPE c LENGTH 3 VALUE `007`,
        seqno TYPE c LENGTH 3 VALUE `000`,
        flist TYPE c LENGTH 200 VALUE `FC014MESSAGE_TYPE_XAP008SAPLZFOO`,
      END OF ls_row.
    DATA(ls_dump) = zabaputil_cl_util_util_context=>dump_map_row( ls_row ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20270115' )
                                        act = ls_dump-date ).
    cl_abap_unit_assert=>assert_equals( exp = CONV t( '101112' )
                                        act = ls_dump-time ).
    cl_abap_unit_assert=>assert_equals( exp = `host01_ABC_00`
                                        act = ls_dump-host ).
    cl_abap_unit_assert=>assert_equals( exp = `DEVELOPER`
                                        act = ls_dump-user ).
    cl_abap_unit_assert=>assert_equals( exp = `100`
                                        act = ls_dump-client ).
    cl_abap_unit_assert=>assert_equals( exp = `007`
                                        act = ls_dump-modno ).
    cl_abap_unit_assert=>assert_equals( exp = `MESSAGE_TYPE_X`
                                        act = ls_dump-runtime_error ).
    cl_abap_unit_assert=>assert_equals( exp = `SAPLZFOO`
                                        act = ls_dump-program ).
  ENDMETHOD.

  METHOD searches_answer.
    " nothing that matches: no row - or the method raises, on ABAP Cloud
    " and in a runtime without the tables and modules
    DATA(lt_none) = VALUE zabaputil_cl_util_util_context=>ty_t_range( ( sign = `I` option = `EQ` low = `ZABAPUTIL_NONE` ) ).
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>trfc_search( t_dest = lt_none ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>qrfc_out_get_overview(
                                                 qname = `ZABAPUTIL_NO_SUCH_QUEUE` ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>idoc_search(
                                                 t_message_type = lt_none
                                                 t_partner      = lt_none
                                                 date_from      = '20270101' ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>idoc_get_status( `` ) ).
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>idoc_get_status( `9999999999999999` ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>dump_search( t_user = lt_none ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD wf_id.
    cl_abap_unit_assert=>assert_equals( exp = `000000004711`
                                        act = zabaputil_cl_util_util_context=>wf_workitem_id( val    = ` 4711 `
                                                                                              method = `test` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `123456789012`
                                        act = zabaputil_cl_util_util_context=>wf_workitem_id( val    = `123456789012`
                                                                                              method = `test` ) ).
    DATA(lt_bad) = VALUE string_table( ( `` ) ( `0` ) ( `47a1` ) ( `1234567890123` ) ( `4711' OR '1` ) ).
    LOOP AT lt_bad INTO DATA(lv_bad).
      TRY.
          zabaputil_cl_util_util_context=>wf_workitem_id( val    = lv_bad
                                                          method = `test` ).
          cl_abap_unit_assert=>fail( |no exception for { lv_bad }| ).
        CATCH zabaputil_cx_util_util_error INTO DATA(lx).
          cl_abap_unit_assert=>assert_char_cp( act = lx->get_text( )
                                               exp = `test:*` ).
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

  METHOD wf_messages.
    TYPES:
      BEGIN OF ty_s_line,
        msg_type TYPE c LENGTH 1,
        line     TYPE c LENGTH 132,
      END OF ty_s_line.
    DATA lt_line TYPE STANDARD TABLE OF ty_s_line WITH EMPTY KEY.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>wf_message_text( lt_line ) ).
    lt_line = VALUE #( ( msg_type = `S` line = `Work item read` )
                       ( msg_type = `I` line = `` )
                       ( msg_type = `W` line = `Deadline missed` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Work item read; Deadline missed`
                                        act = zabaputil_cl_util_util_context=>wf_message_text( lt_line ) ).
    " the errors alone where there are any
    INSERT VALUE #( msg_type = `E` line = `Work item is locked` ) INTO TABLE lt_line.
    INSERT VALUE #( msg_type = `A` line = `No authorization` ) INTO TABLE lt_line.
    cl_abap_unit_assert=>assert_equals( exp = `Work item is locked; No authorization`
                                        act = zabaputil_cl_util_util_context=>wf_message_text( lt_line ) ).
  ENDMETHOD.

  METHOD wf_item_row.
    DATA:
      BEGIN OF ls_row,
        wi_id      TYPE n LENGTH 12 VALUE `000000004711`,
        wi_text    TYPE c LENGTH 120 VALUE `Release purchase order 4500000001`,
        wi_cd      TYPE d VALUE '20270115',
        wi_ct      TYPE t VALUE '101112',
        wi_stat    TYPE c LENGTH 12 VALUE `READY`,
        wi_prio    TYPE n LENGTH 1 VALUE `5`,
        wi_rh_task TYPE c LENGTH 14 VALUE `TS00008267`,
        wi_creator TYPE c LENGTH 14 VALUE `WF-BATCH`,
        wi_forw_by TYPE c LENGTH 12 VALUE `MANAGER`,
        wi_led     TYPE d VALUE '20270120',
        wi_let     TYPE t VALUE '180000',
      END OF ls_row.
    DATA(ls_item) = zabaputil_cl_util_util_context=>wf_map_item( ls_row ).
    cl_abap_unit_assert=>assert_equals( exp = `000000004711`
                                        act = ls_item-workitem_id ).
    cl_abap_unit_assert=>assert_equals( exp = `TS00008267`
                                        act = ls_item-task_id ).
    cl_abap_unit_assert=>assert_equals( exp = `Release purchase order 4500000001`
                                        act = ls_item-text ).
    cl_abap_unit_assert=>assert_equals( exp = `READY`
                                        act = ls_item-status ).
    cl_abap_unit_assert=>assert_equals( exp = `5`
                                        act = ls_item-priority ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20270115' )
                                        act = ls_item-created_date ).
    cl_abap_unit_assert=>assert_equals( exp = CONV t( '101112' )
                                        act = ls_item-created_time ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( '20270120' )
                                        act = ls_item-due_date ).
    cl_abap_unit_assert=>assert_equals( exp = CONV t( '180000' )
                                        act = ls_item-due_time ).
    cl_abap_unit_assert=>assert_equals( exp = `WF-BATCH`
                                        act = ls_item-creator ).
    cl_abap_unit_assert=>assert_equals( exp = `MANAGER`
                                        act = ls_item-forwarded_by ).
    cl_abap_unit_assert=>assert_true( ls_item-is_decision ).
    " another task is no user decision
    ls_row-wi_rh_task = `TS20000166`.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>wf_map_item( ls_row )-is_decision ).
  ENDMETHOD.

  METHOD wf_commit.
    DATA(lt_param) = zabaputil_cl_util_util_context=>wf_commit_param( abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_param ) ).
    cl_abap_unit_assert=>assert_equals( exp = `DO_COMMIT`
                                        act = lt_param[ 1 ]-n ).
    cl_abap_unit_assert=>assert_equals( exp = `X`
                                        act = lt_param[ 1 ]-v ).
    lt_param = zabaputil_cl_util_util_context=>wf_commit_param( abap_false ).
    cl_abap_unit_assert=>assert_equals( exp = `DO_COMMIT`
                                        act = lt_param[ 1 ]-n ).
    cl_abap_unit_assert=>assert_initial( condense( lt_param[ 1 ]-v ) ).
  ENDMETHOD.

  METHOD wf_calls_refuse.
    " an id that is no work item id, no decision, no user: refused before
    " any module is called (on ABAP Cloud the method itself is refused)
    TRY.
        zabaputil_cl_util_util_context=>wf_get_detail( `abc` ).
        cl_abap_unit_assert=>fail( `wf_get_detail: no exception` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>wf_decide( workitem_id  = `4711`
                                                   decision_key = `` ).
        cl_abap_unit_assert=>fail( `wf_decide: no exception` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>wf_complete( `` ).
        cl_abap_unit_assert=>fail( `wf_complete: no exception` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>wf_reserve( `x` ).
        cl_abap_unit_assert=>fail( `wf_reserve: no exception` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>wf_release( `x` ).
        cl_abap_unit_assert=>fail( `wf_release: no exception` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>wf_forward( workitem_id = `4711`
                                                    user        = `` ).
        cl_abap_unit_assert=>fail( `wf_forward: no exception` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>wf_get_worklist( user = `ZABAPUTIL_NO` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.


CLASS ltcl_text_struct_ops DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_key,
        plant TYPE c LENGTH 4,
        item  TYPE n LENGTH 3,
      END OF ty_s_key.
    TYPES:
      BEGIN OF ty_s_record,
        id   TYPE c LENGTH 5,
        key  TYPE ty_s_key,
        date TYPE d,
        text TYPE c LENGTH 6,
      END OF ty_s_record.
    TYPES:
      BEGIN OF ty_s_mixed,
        id     TYPE c LENGTH 5,
        amount TYPE i,
      END OF ty_s_mixed.
    TYPES:
      BEGIN OF ty_s_flight,
        carrid TYPE string,
        price  TYPE i,
      END OF ty_s_flight.
    TYPES ty_t_flight TYPE STANDARD TABLE OF ty_s_flight WITH EMPTY KEY.

    METHODS wrap_words                FOR TESTING RAISING cx_static_check.
    METHODS wrap_long_word            FOR TESTING RAISING cx_static_check.
    METHODS wrap_line_feeds           FOR TESTING RAISING cx_static_check.
    METHODS wrap_edge_cases           FOR TESTING RAISING cx_static_check.
    METHODS split_by_length           FOR TESTING RAISING cx_static_check.
    METHODS reverse                   FOR TESTING RAISING cx_static_check.
    METHODS contains_component        FOR TESTING RAISING cx_static_check.
    METHODS contains_table_line       FOR TESTING RAISING cx_static_check.
    METHODS struct_contains_value     FOR TESTING RAISING cx_static_check.
    METHODS struct_to_text            FOR TESTING RAISING cx_static_check.
    METHODS text_to_struct            FOR TESTING RAISING cx_static_check.
    METHODS text_to_struct_short      FOR TESTING RAISING cx_static_check.
    METHODS struct_text_not_charlike  FOR TESTING RAISING cx_static_check.
    METHODS class_inherits            FOR TESTING RAISING cx_static_check.
    METHODS fm_exists                 FOR TESTING RAISING cx_static_check.
    METHODS fm_text                   FOR TESTING RAISING cx_static_check.
    METHODS tvarvc_unknown            FOR TESTING RAISING cx_static_check.
    METHODS work_process              FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_text_struct_ops IMPLEMENTATION.

  METHOD wrap_words.
    DATA(lt_lines) = zabaputil_cl_util_util_context=>c_wrap( val   = `The quick brown fox jumps`
                                                             width = 10 ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `The quick` ) ( `brown fox` ) ( `jumps` ) )
                                        act = lt_lines ).
    " several blanks in a row count as one
    lt_lines = zabaputil_cl_util_util_context=>c_wrap( val   = `one   two`
                                                       width = 20 ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `one two` ) )
                                        act = lt_lines ).
  ENDMETHOD.

  METHOD wrap_long_word.
    DATA(lt_lines) = zabaputil_cl_util_util_context=>c_wrap( val   = `ab abcdefghij c`
                                                             width = 4 ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `ab` ) ( `abcd` ) ( `efgh` ) ( `ij c` ) )
                                        act = lt_lines ).
  ENDMETHOD.

  METHOD wrap_line_feeds.
    DATA(lv_text) = |first line{ cl_abap_char_utilities=>cr_lf }{ cl_abap_char_utilities=>newline }second|.
    DATA(lt_lines) = zabaputil_cl_util_util_context=>c_wrap( val   = lv_text
                                                             width = 6 ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `first` ) ( `line` ) ( `` ) ( `second` ) )
                                        act = lt_lines ).
  ENDMETHOD.

  METHOD wrap_edge_cases.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>c_wrap( val   = ``
                                                                                 width = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `a b c` ) )
                                        act = zabaputil_cl_util_util_context=>c_wrap( val   = `a b c`
                                                                                      width = 0 ) ).
  ENDMETHOD.

  METHOD split_by_length.
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `abc` ) ( `def` ) ( `g` ) )
                                        act = zabaputil_cl_util_util_context=>c_split_by_length( val = `abcdefg`
                                                                                                 len = 3 ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `abc` ) ( `def` ) )
                                        act = zabaputil_cl_util_util_context=>c_split_by_length( val = `abcdef`
                                                                                                 len = 3 ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `abc` ) )
                                        act = zabaputil_cl_util_util_context=>c_split_by_length( val = `abc`
                                                                                                 len = 0 ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>c_split_by_length( val = ``
                                                                                            len = 3 ) ).
  ENDMETHOD.

  METHOD reverse.
    DATA(lt_tab) = VALUE string_table( ( `a` ) ( `b` ) ( `c` ) ).
    zabaputil_cl_util_util_context=>itab_reverse( CHANGING tab = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `c` ) ( `b` ) ( `a` ) )
                                        act = lt_tab ).

    DATA lt_empty TYPE string_table.
    zabaputil_cl_util_util_context=>itab_reverse( CHANGING tab = lt_empty ).
    cl_abap_unit_assert=>assert_initial( lt_empty ).
  ENDMETHOD.

  METHOD contains_component.
    DATA(lt_flights) = VALUE ty_t_flight( ( carrid = `LH` price = 100 )
                                          ( carrid = `AA` price = 200 ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>itab_contains( tab       = lt_flights
                                                                                     fieldname = `carrid`
                                                                                     val       = `AA` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>itab_contains( tab       = lt_flights
                                                                                     fieldname = `PRICE`
                                                                                     val       = 200 ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>itab_contains( tab       = lt_flights
                                                                                      fieldname = `CARRID`
                                                                                      val       = `UA` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>itab_contains( tab       = lt_flights
                                                                                      fieldname = `NO_SUCH_FIELD`
                                                                                      val       = `AA` ) ).
  ENDMETHOD.

  METHOD contains_table_line.
    DATA(lt_tab) = VALUE string_table( ( `a` ) ( `b` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>itab_contains( tab = lt_tab
                                                                                     val = `b` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>itab_contains( tab       = lt_tab
                                                                                     fieldname = `table_line`
                                                                                     val       = `a` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>itab_contains( tab = lt_tab
                                                                                      val = `c` ) ).
  ENDMETHOD.

  METHOD struct_contains_value.
    DATA(ls_flight) = VALUE ty_s_flight( carrid = `LH` price = 100 ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>data_contains_value( struct = ls_flight
                                                                                           val    = `LH` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>data_contains_value( struct = ls_flight
                                                                                           val    = 100 ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_contains_value( struct = ls_flight
                                                                                            val    = `AA` ) ).
    " no structure - nothing to search
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>data_contains_value( struct = `LH`
                                                                                            val    = `LH` ) ).
  ENDMETHOD.

  METHOD struct_to_text.
    DATA ls_record TYPE ty_s_record.
    ls_record-id        = `AB`.
    ls_record-key-plant = `1000`.
    ls_record-key-item  = `7`.
    ls_record-date      = `20240229`.
    ls_record-text      = `xy`.
    cl_abap_unit_assert=>assert_equals( exp = `AB   100000720240229xy    `
                                        act = zabaputil_cl_util_util_context=>conv_struct_to_text( ls_record ) ).
  ENDMETHOD.

  METHOD text_to_struct.
    DATA ls_record TYPE ty_s_record.
    zabaputil_cl_util_util_context=>conv_text_to_struct( EXPORTING val    = `AB   100000720240229xy    ignored`
                                                         IMPORTING result = ls_record ).
    cl_abap_unit_assert=>assert_equals( exp = `AB`
                                        act = ls_record-id ).
    cl_abap_unit_assert=>assert_equals( exp = `1000`
                                        act = ls_record-key-plant ).
    cl_abap_unit_assert=>assert_equals( exp = `007`
                                        act = ls_record-key-item ).
    cl_abap_unit_assert=>assert_equals( exp = `20240229`
                                        act = ls_record-date ).
    cl_abap_unit_assert=>assert_equals( exp = `xy`
                                        act = ls_record-text ).
  ENDMETHOD.

  METHOD text_to_struct_short.
    DATA ls_record TYPE ty_s_record.
    ls_record-text = `old`.
    " the text ends inside the key: the item and what follows stay initial
    zabaputil_cl_util_util_context=>conv_text_to_struct( EXPORTING val    = `AB   10`
                                                         IMPORTING result = ls_record ).
    cl_abap_unit_assert=>assert_equals( exp = `10`
                                        act = ls_record-key-plant ).
    cl_abap_unit_assert=>assert_initial( ls_record-key-item ).
    cl_abap_unit_assert=>assert_initial( ls_record-date ).
    cl_abap_unit_assert=>assert_initial( ls_record-text ).

    " blanks are no date
    zabaputil_cl_util_util_context=>conv_text_to_struct( EXPORTING val    = `AB   1000007        xy`
                                                         IMPORTING result = ls_record ).
    cl_abap_unit_assert=>assert_initial( ls_record-date ).
    cl_abap_unit_assert=>assert_equals( exp = `xy`
                                        act = ls_record-text ).
  ENDMETHOD.

  METHOD struct_text_not_charlike.
    DATA ls_mixed TYPE ty_s_mixed.
    TRY.
        zabaputil_cl_util_util_context=>conv_struct_to_text( ls_mixed ).
        cl_abap_unit_assert=>fail( `a numeric component must raise` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_to_text).
        cl_abap_unit_assert=>assert_not_initial( lx_to_text->get_text( ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>conv_text_to_struct( EXPORTING val    = `AB   1`
                                                             IMPORTING result = ls_mixed ).
        cl_abap_unit_assert=>fail( `a numeric component must raise` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_to_struct).
        cl_abap_unit_assert=>assert_not_initial( lx_to_struct->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD class_inherits.
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>rtti_check_class_inherits( class      = `zabaputil_cx_util_util_error`
                                                                   superclass = `CX_NO_CHECK` ) ).
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>rtti_check_class_inherits( class      = `ZABAPUTIL_CX_UTIL_UTIL_ERROR`
                                                                   superclass = `CX_ROOT` ) ).
    " a class is castable to itself
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>rtti_check_class_inherits( class      = `ZABAPUTIL_CX_UTIL_UTIL_ERROR`
                                                                   superclass = `ZABAPUTIL_CX_UTIL_UTIL_ERROR` ) ).
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>rtti_check_class_inherits( class      = `CX_ROOT`
                                                                   superclass = `ZABAPUTIL_CX_UTIL_UTIL_ERROR` ) ).
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>rtti_check_class_inherits( class      = `ZCL_THIS_CLASS_DOES_NOT_EXIST`
                                                                   superclass = `CX_ROOT` ) ).
    " an interface is no class
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>rtti_check_class_inherits( class      = `ZABAPUTIL_IF_UTIL_AJS`
                                                                   superclass = `ZABAPUTIL_IF_UTIL_AJS` ) ).
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>rtti_check_class_inherits( class      = ``
                                                                   superclass = `CX_ROOT` ) ).
  ENDMETHOD.

  METHOD fm_exists.
    TRY.
        cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>sys_fm_check_exists( `` ) ).
        cl_abap_unit_assert=>assert_false(
            zabaputil_cl_util_util_context=>sys_fm_check_exists( `ZABAPUTIL_NO_SUCH_FUNCTION` ) ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        " ABAP Cloud, or a runtime without the function directory
        cl_abap_unit_assert=>assert_not_initial( lx->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD fm_text.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>sys_fm_get_text( `` ) ).
        cl_abap_unit_assert=>assert_initial(
            zabaputil_cl_util_util_context=>sys_fm_get_text( function = `ZABAPUTIL_NO_SUCH_FUNCTION`
                                                             langu    = `E` ) ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_not_initial( lx->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD tvarvc_unknown.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>param_get_tvarvc( `` ) ).
        cl_abap_unit_assert=>assert_initial(
            zabaputil_cl_util_util_context=>param_get_tvarvc( `ZABAPUTIL_NO_SUCH_VARIABLE` ) ).
        cl_abap_unit_assert=>assert_initial(
            zabaputil_cl_util_util_context=>param_get_tvarvc_range( `ZABAPUTIL_NO_SUCH_VARIABLE` ) ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_not_initial( lx->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD work_process.
    TRY.
        DATA(ls_work_process) = zabaputil_cl_util_util_context=>context_get_work_process( ).
        cl_abap_unit_assert=>assert_true( xsdbool( ls_work_process-number >= 0 ) ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_not_initial( lx->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! DICTIONARY, CLIENT, LOG HEADER AND TRANSPORT KEY READS
"! ================================================================
CLASS ltcl_system_reads DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS ddic_name_no_ddic    FOR TESTING RAISING cx_static_check.
    METHODS table_info_no_name   FOR TESTING RAISING cx_static_check.
    METHODS table_info_name      FOR TESTING RAISING cx_static_check.
    METHODS find_tables_empty    FOR TESTING RAISING cx_static_check.
    METHODS client_no_client     FOR TESTING RAISING cx_static_check.
    METHODS client_current       FOR TESTING RAISING cx_static_check.
    METHODS bal_headers_empty    FOR TESTING RAISING cx_static_check.
    METHODS bal_headers_unknown  FOR TESTING RAISING cx_static_check.
    METHODS bal_refresh_answers  FOR TESTING RAISING cx_static_check.
    METHODS tr_keys_empty        FOR TESTING RAISING cx_static_check.
    METHODS lock_owner_empty     FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_system_reads IMPLEMENTATION.

  METHOD ddic_name_no_ddic.
    DATA lo_none TYPE REF TO cl_abap_typedescr.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_ddic_name( lo_none ) ).
    " a type of the language is no dictionary type
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_ddic_name(
                                             zabaputil_cl_util_util_context=>rtti_get_typedescr_by_data( `text` ) ) ).
  ENDMETHOD.

  METHOD table_info_no_name.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>ddic_get_table_info( `` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>ddic_get_table_info(
                                             `ZABAPUTIL_A_NAME_LONGER_THAN_THIRTY` ) ).
  ENDMETHOD.

  METHOD table_info_name.
    " never raises: the name comes back, the fields where the dictionary
    " of the runtime answers - and nothing is read without a row
    DATA(ls_info) = zabaputil_cl_util_util_context=>ddic_get_table_info( ` zabaputil_none ` ).
    cl_abap_unit_assert=>assert_equals( exp = `ZABAPUTIL_NONE`
                                        act = ls_info-tabname ).
    cl_abap_unit_assert=>assert_false( ls_info-found ).
    cl_abap_unit_assert=>assert_initial( ls_info-tabclass ).
    cl_abap_unit_assert=>assert_initial( ls_info-contflag ).
    cl_abap_unit_assert=>assert_false( ls_info-clidep ).
    cl_abap_unit_assert=>assert_initial( ls_info-auth_group ).
    cl_abap_unit_assert=>assert_initial( ls_info-srcsystem ).
  ENDMETHOD.

  METHOD find_tables_empty.
    " an empty selection finds nothing, it does not read every table
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>ddic_find_tables( VALUE #( ) ) ).
        cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
      CATCH zabaputil_cx_util_util_error.
        cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD client_no_client.
    " the client goes into a condition: anything but three digits reads nothing
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>sys_get_client_settings( `` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>sys_get_client_settings( `1234` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>sys_get_client_settings( `0' ` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>sys_get_client_settings( `A00` ) ).
  ENDMETHOD.

  METHOD client_current.
    " never raises - T000 may not be there
    cl_abap_unit_assert=>assert_equals( exp = `999`
                                        act = zabaputil_cl_util_util_context=>sys_get_client_settings( `999` )-client ).
    IF sy-mandt IS NOT INITIAL.
      cl_abap_unit_assert=>assert_equals( exp = CONV string( sy-mandt )
                                          act = zabaputil_cl_util_util_context=>sys_get_client_settings( )-client ).
    ENDIF.
  ENDMETHOD.

  METHOD bal_headers_empty.
    " no handle reads nothing - FOR ALL ENTRIES of an empty table would read all
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>bal_get_headers( VALUE #( ) ) ).
        cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
      CATCH zabaputil_cx_util_util_error.
        cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD bal_headers_unknown.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>bal_get_headers(
                                                 VALUE #( ( `ZABAPUTILNOSUCHHANDLE0` ) ) ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the table
    ENDTRY.
  ENDMETHOD.

  METHOD bal_refresh_answers.
    " never raises: no handle, and a log that is not in memory
    zabaputil_cl_util_util_context=>bal_refresh( VALUE #( ) ).
    zabaputil_cl_util_util_context=>bal_refresh( VALUE #( ( `ZABAPUTILNOSUCHHANDLE0` ) ) ).
  ENDMETHOD.

  METHOD tr_keys_empty.
    " no row records nothing, whatever the task
    TRY.
        zabaputil_cl_util_util_context=>tr_add_table_keys( task  = `ZZZK900000`
                                                           t_key = VALUE #( ) ).
        cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
      CATCH zabaputil_cx_util_util_error.
        cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD lock_owner_empty.
    " the owner is the user holding a foreign lock - no lock, no owner
    DATA(lv_owner) = `before`.
    zabaputil_cl_util_util_context=>lock_call_function( EXPORTING val    = `ENQUEUE_EZABAPUTIL0`
                                                        IMPORTING result = DATA(lv_result)
                                                                  owner  = lv_owner ).
    cl_abap_unit_assert=>assert_false( lv_result ).
    cl_abap_unit_assert=>assert_initial( lv_owner ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_bus_search_help DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS default_quoted_literal     FOR TESTING.
    METHODS default_quoted_blank       FOR TESTING.
    METHODS default_system_field       FOR TESTING.
    METHODS default_system_field_lower FOR TESTING.
    METHODS default_system_field_unkn  FOR TESTING.
    METHODS default_empty              FOR TESTING.

ENDCLASS.

CLASS ltcl_bus_search_help IMPLEMENTATION.

  METHOD default_quoted_literal.

    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = zabaputil_cl_util_util_context=>bus_search_help_default( `'E'` ) ).

  ENDMETHOD.

  METHOD default_quoted_blank.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>bus_search_help_default( `''` ) ).

  ENDMETHOD.

  METHOD default_system_field.

    DATA lv_exp TYPE string.

    lv_exp = sy-uname.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = zabaputil_cl_util_util_context=>bus_search_help_default( `SY-UNAME` ) ).

  ENDMETHOD.

  METHOD default_system_field_lower.

    DATA lv_exp TYPE string.

    lv_exp = sy-uname.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = zabaputil_cl_util_util_context=>bus_search_help_default( `sy-uname` ) ).

  ENDMETHOD.

  METHOD default_system_field_unkn.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>bus_search_help_default( `SY-NO_SUCH_FIELD` ) ).

  ENDMETHOD.

  METHOD default_empty.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>bus_search_help_default( `` ) ).

  ENDMETHOD.

ENDCLASS.

" helpers written for cloud-erp (2026-12), which kept private copies of
" them: German number format, statistics of a list of numbers, the last
" periods before a date, the number of a GS1 measure AI, a split at several
" separators, the one class of an interface and the worst message type
CLASS ltcl_cloud_erp_helpers DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_cloud_erp_helpers.

CLASS ltcl_cloud_erp_helpers DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS number_decimal_comma     FOR TESTING.
    METHODS number_decimal_default   FOR TESTING.
    METHODS statistics_population    FOR TESTING.
    METHODS statistics_sample        FOR TESTING.
    METHODS statistics_empty         FOR TESTING.
    METHODS periods_before_date      FOR TESTING.
    METHODS periods_with_current     FOR TESTING.
    METHODS gs1_number               FOR TESTING.
    METHODS split_any_default        FOR TESTING.
    METHODS split_any_custom         FOR TESTING.
    METHODS class_single             FOR TESTING.
    METHODS class_single_ambiguous   FOR TESTING.
    METHODS create_impl_intf         FOR TESTING.
    METHODS create_impl_intf_wrong   FOR TESTING.
    METHODS create_by_intf           FOR TESTING.
    METHODS msg_type_rank            FOR TESTING.
    METHODS msg_type_worst           FOR TESTING.
    METHODS msg_worst_type_of_data   FOR TESTING.

ENDCLASS.

CLASS ltcl_cloud_erp_helpers IMPLEMENTATION.

  METHOD number_decimal_comma.

    cl_abap_unit_assert=>assert_equals( exp = `1.234,5`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string(
                                                  val           = CONV decfloat34( '1234.5' )
                                                  decimals      = 1
                                                  sep_thousands = '.'
                                                  sep_decimal   = ',' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-1.234.567,89`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string(
                                                  val           = CONV decfloat34( '-1234567.891' )
                                                  decimals      = 2
                                                  sep_thousands = '.'
                                                  sep_decimal   = ',' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `3,14`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string(
                                                  val         = CONV decfloat34( '3.14' )
                                                  decimals    = 2
                                                  sep_decimal = ',' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1.000`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string(
                                                  val           = 1000
                                                  sep_thousands = '.'
                                                  sep_decimal   = ',' ) ).

  ENDMETHOD.

  METHOD number_decimal_default.

    " without sep_decimal, and with an initial one, the dot stays
    cl_abap_unit_assert=>assert_equals( exp = `1,234.5`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string(
                                                  val           = CONV decfloat34( '1234.5' )
                                                  decimals      = 1
                                                  sep_thousands = ',' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `3.14`
                                        act = zabaputil_cl_util_util_context=>conv_number_to_string(
                                                  val         = CONV decfloat34( '3.14' )
                                                  decimals    = 2
                                                  sep_decimal = ' ' ) ).

  ENDMETHOD.

  METHOD statistics_population.

    DATA lt_value TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    lt_value = VALUE #( ( 2 ) ( 4 ) ( 4 ) ( 4 ) ( 5 ) ( 5 ) ( 7 ) ( 9 ) ).
    DATA(ls_stat) = zabaputil_cl_util_util_context=>num_get_statistics( lt_value ).

    cl_abap_unit_assert=>assert_equals( exp = 8
                                        act = ls_stat-count ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 40 )
                                        act = ls_stat-sum ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 2 )
                                        act = ls_stat-min ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 9 )
                                        act = ls_stat-max ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 5 )
                                        act = ls_stat-mean ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 2 )
                                        act = ls_stat-deviation ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '0.4' )
                                        act = ls_stat-variation ).

  ENDMETHOD.

  METHOD statistics_sample.

    TYPES ty_number TYPE p LENGTH 15 DECIMALS 3.
    DATA lt_value TYPE STANDARD TABLE OF ty_number WITH EMPTY KEY.

    lt_value = VALUE #( ( CONV #( 0 ) ) ( CONV #( 2 ) ) ( CONV #( 4 ) ) ).
    DATA(ls_stat) = zabaputil_cl_util_util_context=>num_get_statistics( val    = lt_value
                                                                        sample = abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 2 )
                                        act = ls_stat-mean ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 2 )
                                        act = ls_stat-deviation ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( 1 )
                                        act = ls_stat-variation ).

    " one value has no sample deviation; a mean of zero no variation
    lt_value = VALUE #( ( CONV #( 7 ) ) ).
    ls_stat = zabaputil_cl_util_util_context=>num_get_statistics( val    = lt_value
                                                                  sample = abap_true ).
    cl_abap_unit_assert=>assert_initial( ls_stat-deviation ).
    DATA lv_value TYPE ty_number.
    CLEAR lt_value.
    lv_value = '-1.5'.
    INSERT lv_value INTO TABLE lt_value.
    lv_value = '1.5'.
    INSERT lv_value INTO TABLE lt_value.
    ls_stat = zabaputil_cl_util_util_context=>num_get_statistics( lt_value ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '1.5' )
                                        act = ls_stat-deviation ).
    cl_abap_unit_assert=>assert_initial( ls_stat-variation ).

    " a mean that is no integer
    lt_value = VALUE #( ( CONV #( 1 ) ) ( CONV #( 2 ) ) ).
    ls_stat = zabaputil_cl_util_util_context=>num_get_statistics( lt_value ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '1.5' )
                                        act = ls_stat-mean ).
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( '0.5' )
                                        act = ls_stat-deviation ).

  ENDMETHOD.

  METHOD statistics_empty.

    DATA lt_value TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>num_get_statistics( lt_value ) ).

  ENDMETHOD.

  METHOD periods_before_date.

    DATA(lt_period) = zabaputil_cl_util_util_context=>cal_get_periods( date   = '20240315'
                                                                       months = 3 ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `202312` ) ( `202401` ) ( `202402` ) )
                                        act = lt_period ).

    lt_period = zabaputil_cl_util_util_context=>cal_get_periods( date   = '20240131'
                                                                 months = 1 ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `202312` ) )
                                        act = lt_period ).

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>cal_get_periods( date   = '20240315'
                                                                                          months = 0 ) ).

  ENDMETHOD.

  METHOD periods_with_current.

    DATA(lt_period) = zabaputil_cl_util_util_context=>cal_get_periods( date         = '20240131'
                                                                       months       = 2
                                                                       with_current = abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `202312` ) ( `202401` ) )
                                        act = lt_period ).

  ENDMETHOD.

  METHOD gs1_number.

    cl_abap_unit_assert=>assert_equals( exp = `1.250`
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_get_number(
                                                  value    = `001250`
                                                  decimals = 3 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1250`
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_get_number( `001250` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.123456`
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_get_number(
                                                  value    = `123456`
                                                  decimals = 6 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.00125`
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_get_number(
                                                  value    = `125`
                                                  decimals = 5 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.00`
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_get_number(
                                                  value    = `000000`
                                                  decimals = 2 ) ).

  ENDMETHOD.

  METHOD split_any_default.

    DATA(lv_text) = |A1, A2;A3\r\nA4\tA5  A6\n\n;|.
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `A1` ) ( `A2` ) ( `A3` ) ( `A4` ) ( `A5` ) ( `A6` ) )
        act = zabaputil_cl_util_util_context=>c_split_any( lv_text ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>c_split_any( `` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>c_split_any( ` ,; ` ) ).

  ENDMETHOD.

  METHOD split_any_custom.

    " the longer separator wins at the same place
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `a` ) ( `b` ) ( `c` ) )
        act = zabaputil_cl_util_util_context=>c_split_any( val   = `a::b:c`
                                                           t_sep = VALUE #( ( `:` ) ( `::` ) ) ) ).
    " parts are trimmed, a blank is no separator here
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `a b` ) ( `c` ) )
        act = zabaputil_cl_util_util_context=>c_split_any( val   = ` a b ||c `
                                                           t_sep = VALUE #( ( `|` ) ) ) ).

  ENDMETHOD.

  METHOD class_single.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_class_single(
                                             t_class = VALUE #( )
                                             intf    = `ZIF_ANY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ZCL_ONE`
                                        act = zabaputil_cl_util_util_context=>rtti_get_class_single(
                                                  t_class = VALUE #( ( classname = `zcl_one` )
                                                                     ( classname = `ZCL_ONE` ) )
                                                  intf    = `ZIF_ANY` ) ).

  ENDMETHOD.

  METHOD class_single_ambiguous.

    TRY.
        zabaputil_cl_util_util_context=>rtti_get_class_single( t_class = VALUE #( ( classname = `ZCL_B` )
                                                                                  ( classname = `ZCL_A` ) )
                                                               intf    = `ZIF_ANY` ).
        cl_abap_unit_assert=>fail( `two classes must raise` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `*ZIF_ANY*ZCL_A, ZCL_B*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD create_impl_intf.

    DATA li_ajs TYPE REF TO zabaputil_if_util_ajs.

    DATA(lo_object) = zabaputil_cl_util_util_context=>rtti_create_impl_intf( class = `zabaputil_cl_util_ajs`
                                                                             intf  = `ZABAPUTIL_IF_UTIL_AJS` ).
    cl_abap_unit_assert=>assert_bound( lo_object ).
    li_ajs ?= lo_object.
    cl_abap_unit_assert=>assert_bound( li_ajs ).

  ENDMETHOD.

  METHOD create_impl_intf_wrong.

    TRY.
        zabaputil_cl_util_util_context=>rtti_create_impl_intf( class = `ZABAPUTIL_CL_UTIL_AJS`
                                                               intf  = `IF_SERIALIZABLE_OBJECT` ).
        cl_abap_unit_assert=>fail( `a class without the interface must raise` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD create_by_intf.

    " the repository lookup is the environment's: where it answers, the one
    " class of the ajson interface in this catalog is instantiated
    DATA li_ajs TYPE REF TO zabaputil_if_util_ajs.
    DATA lo_object TYPE REF TO object.

    TRY.
        lo_object = zabaputil_cl_util_util_context=>rtti_create_by_intf( `ZABAPUTIL_IF_UTIL_AJS` ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    IF lo_object IS BOUND.
      li_ajs ?= lo_object.
      cl_abap_unit_assert=>assert_bound( li_ajs ).
    ENDIF.

  ENDMETHOD.

  METHOD msg_type_rank.

    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = zabaputil_cl_util_util_context=>msg_get_type_rank( `E` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = zabaputil_cl_util_util_context=>msg_get_type_rank( `x` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = zabaputil_cl_util_util_context=>msg_get_type_rank( `W` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = zabaputil_cl_util_util_context=>msg_get_type_rank( `S` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabaputil_cl_util_util_context=>msg_get_type_rank( `I` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabaputil_cl_util_util_context=>msg_get_type_rank( `` ) ).

  ENDMETHOD.

  METHOD msg_type_worst.

    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = zabaputil_cl_util_util_context=>msg_get_type_worst( type1 = `W`
                                                                                                  type2 = `E` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `W`
                                        act = zabaputil_cl_util_util_context=>msg_get_type_worst( type1 = `w`
                                                                                                  type2 = `S` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = zabaputil_cl_util_util_context=>msg_get_type_worst( type1 = `S`
                                                                                                  type2 = `A` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `I`
                                        act = zabaputil_cl_util_util_context=>msg_get_type_worst( type1 = ``
                                                                                                  type2 = `I` ) ).

  ENDMETHOD.

  METHOD msg_worst_type_of_data.

    DATA lt_bapiret TYPE STANDARD TABLE OF bapiret2 WITH DEFAULT KEY.
    DATA ls_bapiret TYPE bapiret2.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>msg_get_worst_type( lt_bapiret ) ).

    ls_bapiret-type    = `S`.
    ls_bapiret-message = `saved`.
    INSERT ls_bapiret INTO TABLE lt_bapiret.
    ls_bapiret-type    = `W`.
    ls_bapiret-message = `look`.
    INSERT ls_bapiret INTO TABLE lt_bapiret.
    ls_bapiret-type    = `I`.
    ls_bapiret-message = `note`.
    INSERT ls_bapiret INTO TABLE lt_bapiret.
    cl_abap_unit_assert=>assert_equals( exp = `W`
                                        act = zabaputil_cl_util_util_context=>msg_get_worst_type( lt_bapiret ) ).

    ls_bapiret-type    = `A`.
    ls_bapiret-message = `abort`.
    INSERT ls_bapiret INTO TABLE lt_bapiret.
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = zabaputil_cl_util_util_context=>msg_get_worst_type( lt_bapiret ) ).

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_token_crypt DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_token_crypt.

CLASS ltcl_token_crypt DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS base64url_round_trip   FOR TESTING.
    METHODS base64url_rejects      FOR TESTING.
    METHODS hmac_raw_vectors       FOR TESTING.
    METHODS hmac_by_digest_vectors FOR TESTING.
    METHODS unix_time              FOR TESTING.
    METHODS jwt_known_token        FOR TESTING.
    METHODS jwt_header_and_expiry  FOR TESTING.
    METHODS jwt_wrong_secret       FOR TESTING.
    METHODS jwt_rejects            FOR TESTING.
    METHODS aes_ctr_vector         FOR TESTING.
    METHODS aes_key_lengths        FOR TESTING.
    METHODS aes_cbc_round_trip     FOR TESTING.

    METHODS has_digest
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.

CLASS ltcl_token_crypt IMPLEMENTATION.

  METHOD has_digest.
    result = zabaputil_cl_util_util_context=>rtti_check_class_exists( `CL_ABAP_MESSAGE_DIGEST` ).
  ENDMETHOD.

  METHOD base64url_round_trip.
    " FB FF 3E is `+/8+` in base64: both characters base64url replaces
    cl_abap_unit_assert=>assert_equals(
        exp = `-_8-`
        act = zabaputil_cl_util_util_context=>conv_encode_x_base64url( CONV xstring( `FBFF3E` ) ) ).
    " one and two bytes: the padding is left out
    cl_abap_unit_assert=>assert_equals(
        exp = `AA`
        act = zabaputil_cl_util_util_context=>conv_encode_x_base64url( CONV xstring( `00` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `AAE`
        act = zabaputil_cl_util_util_context=>conv_encode_x_base64url( CONV xstring( `0001` ) ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `FBFF3E` )
        act = zabaputil_cl_util_util_context=>conv_decode_x_base64url( `-_8-` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `00` )
        act = zabaputil_cl_util_util_context=>conv_decode_x_base64url( `AA` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `0001` )
        act = zabaputil_cl_util_util_context=>conv_decode_x_base64url( `AAE` ) ).
    " with its padding, and as plain base64
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `0001` )
        act = zabaputil_cl_util_util_context=>conv_decode_x_base64url( `AAE=` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `FBFF3E` )
        act = zabaputil_cl_util_util_context=>conv_decode_x_base64url( `+/8+` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>conv_decode_x_base64url( `` ) ).
  ENDMETHOD.

  METHOD base64url_rejects.
    " five characters: no number of bytes encodes to that
    TRY.
        zabaputil_cl_util_util_context=>conv_decode_x_base64url( `AAAAA` ).
        cl_abap_unit_assert=>fail( `a text of five characters is no base64url` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD hmac_raw_vectors.
    " RFC 4231, test case 2
    IF has_digest( ) = abap_false.
      RETURN.
    ENDIF.
    DATA(lv_key)  = zabaputil_cl_util_util_context=>conv_get_xstring_by_string( `Jefe` ).
    DATA(lv_data) = zabaputil_cl_util_util_context=>conv_get_xstring_by_string( `what do ya want for nothing?` ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `5BDCC146BF60754E6A042426089575C75A003F089D2739839DEC58B964EC3843` )
        act = zabaputil_cl_util_util_context=>hash_hmac_raw( val = lv_data
                                                             key = lv_key ) ).
  ENDMETHOD.

  METHOD hmac_by_digest_vectors.
    " the definition, without the HMAC class: a short key, and keys longer
    " than a block (64 bytes for SHA-1, 128 for SHA-512), which are hashed
    DATA lv_long TYPE xstring.

    IF has_digest( ) = abap_false.
      RETURN.
    ENDIF.
    DATA(lv_key)  = zabaputil_cl_util_util_context=>conv_get_xstring_by_string( `Jefe` ).
    DATA(lv_data) = zabaputil_cl_util_util_context=>conv_get_xstring_by_string( `what do ya want for nothing?` ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `5BDCC146BF60754E6A042426089575C75A003F089D2739839DEC58B964EC3843` )
        act = zabaputil_cl_util_util_context=>hash_hmac_by_digest( val       = lv_data
                                                                   key       = lv_key
                                                                   algorithm = `SHA256` ) ).

    lv_data = zabaputil_cl_util_util_context=>conv_get_xstring_by_string(
                  `Test Using Larger Than Block-Size Key - Hash Key First` ).
    lv_long = repeat( val = `AA`
                      occ = 80 ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `AA4AE5E15272D00E95705637CE8A3B55ED402112` )
        act = zabaputil_cl_util_util_context=>hash_hmac_by_digest( val       = lv_data
                                                                   key       = lv_long
                                                                   algorithm = `SHA1` ) ).
    lv_long = repeat( val = `AA`
                      occ = 131 ).
    TRY.
        DATA(lv_sha512) = zabaputil_cl_util_util_context=>hash_hmac_by_digest( val       = lv_data
                                                                               key       = lv_long
                                                                               algorithm = `SHA512` ).
      CATCH zabaputil_cx_util_util_error.
        " a digest class without SHA-512
        RETURN.
    ENDTRY.
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `80B24263C7C1A3EBB71493C1DD7BE8B49B46D1F41B4AEEC1121B013783F8F352` &&
                            `6B56D037E05F2598BD0FD2215D6A1E5295E64F73F63F0AEC8B915A985D786598` )
        act = lv_sha512 ).
  ENDMETHOD.

  METHOD unix_time.
    DATA lv_stamp TYPE timestamp.

    lv_stamp = '19700101000001'.
    cl_abap_unit_assert=>assert_equals(
        exp = CONV zabaputil_cl_util_util_context=>ty_unix_seconds( 1 )
        act = zabaputil_cl_util_util_context=>time_get_unix_by_stamp( lv_stamp ) ).
    lv_stamp = '20240101120000'.
    cl_abap_unit_assert=>assert_equals(
        exp = CONV zabaputil_cl_util_util_context=>ty_unix_seconds( 1704110400 )
        act = zabaputil_cl_util_util_context=>time_get_unix_by_stamp( lv_stamp ) ).
    " without a stamp: now
    cl_abap_unit_assert=>assert_true(
        xsdbool( zabaputil_cl_util_util_context=>time_get_unix_by_stamp( ) > 1704110400 ) ).
  ENDMETHOD.

  METHOD jwt_known_token.
    " the token every JWT documentation shows
    CONSTANTS lc_payload TYPE string VALUE `{"sub":"1234567890","name":"John Doe","iat":1516239022}`.
    CONSTANTS lc_token   TYPE string
      VALUE `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c`.

    IF has_digest( ) = abap_false.
      RETURN.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = lc_token
        act = zabaputil_cl_util_util_context=>jwt_create( payload = lc_payload
                                                          secret  = `your-256-bit-secret` ) ).

    DATA(ls_jwt) = zabaputil_cl_util_util_context=>jwt_decode( token  = lc_token
                                                               secret = `your-256-bit-secret` ).
    cl_abap_unit_assert=>assert_equals( exp = `{"alg":"HS256","typ":"JWT"}`
                                        act = ls_jwt-header ).
    cl_abap_unit_assert=>assert_equals( exp = lc_payload
                                        act = ls_jwt-payload ).
    cl_abap_unit_assert=>assert_equals( exp = `HS256`
                                        act = ls_jwt-algorithm ).
    cl_abap_unit_assert=>assert_equals( exp = `SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c`
                                        act = ls_jwt-signature ).
    cl_abap_unit_assert=>assert_true( ls_jwt-verified ).
    " no `exp`: nothing that could be over
    cl_abap_unit_assert=>assert_false( ls_jwt-expired ).
  ENDMETHOD.

  METHOD jwt_header_and_expiry.
    " HS512, a header field of the caller, and an `exp` of 1970
    CONSTANTS lc_token TYPE string
      VALUE `eyJhbGciOiJIUzUxMiIsInR5cCI6IkpXVCIsImtpZCI6ImsxIn0.eyJleHAiOjF9.AQ06tTqXEUE9FnnlyC26F2DXEyGMQG4jtV6YRJDCL-WPDJTRpYe_Ant9lMljUzhX-ktX07pG6dBmqCdi03zfsQ`.

    IF has_digest( ) = abap_false.
      RETURN.
    ENDIF.
    TRY.
        DATA(lv_token) = zabaputil_cl_util_util_context=>jwt_create(
                             payload   = `{"exp":1}`
                             secret    = `s3cret`
                             algorithm = `hs512`
                             t_header  = VALUE #( ( n = `kid` v = `k1` )
                                                  ( n = `alg` v = `none` ) ) ).
      CATCH zabaputil_cx_util_util_error.
        " a digest class without SHA-512
        RETURN.
    ENDTRY.
    " `alg` of the caller is not taken: the algorithm is the one that signs
    cl_abap_unit_assert=>assert_equals( exp = lc_token
                                        act = lv_token ).

    DATA(ls_jwt) = zabaputil_cl_util_util_context=>jwt_decode( token  = lv_token
                                                               secret = `s3cret` ).
    cl_abap_unit_assert=>assert_true( ls_jwt-verified ).
    cl_abap_unit_assert=>assert_true( ls_jwt-expired ).

    " far in the future
    ls_jwt = zabaputil_cl_util_util_context=>jwt_decode(
                 zabaputil_cl_util_util_context=>jwt_create( payload = `{"exp":99999999999}`
                                                             secret  = `s3cret` ) ).
    cl_abap_unit_assert=>assert_false( ls_jwt-expired ).
    " without a secret nothing is verified
    cl_abap_unit_assert=>assert_false( ls_jwt-verified ).
  ENDMETHOD.

  METHOD jwt_wrong_secret.
    IF has_digest( ) = abap_false.
      RETURN.
    ENDIF.
    DATA(lv_token) = zabaputil_cl_util_util_context=>jwt_create( payload = `{"sub":"a"}`
                                                                 secret  = `one` ).
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>jwt_decode( token  = lv_token
                                                    secret = `two` )-verified ).

    " the payload exchanged, the signature kept
    SPLIT lv_token AT `.` INTO DATA(lv_header) DATA(lv_payload) DATA(lv_signature).
    lv_payload = zabaputil_cl_util_util_context=>conv_encode_x_base64url(
                     zabaputil_cl_util_util_context=>conv_get_xstring_by_string( `{"sub":"b"}` ) ).
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>jwt_decode( token  = |{ lv_header }.{ lv_payload }.{ lv_signature }|
                                                    secret = `one` )-verified ).

    " an unsigned token of algorithm `none` is read and never verified
    DATA(ls_none) = zabaputil_cl_util_util_context=>jwt_decode( token  = `eyJhbGciOiJub25lIn0.eyJzdWIiOiJhIn0.`
                                                                secret = `one` ).
    cl_abap_unit_assert=>assert_equals( exp = `none`
                                        act = ls_none-algorithm ).
    cl_abap_unit_assert=>assert_equals( exp = `{"sub":"a"}`
                                        act = ls_none-payload ).
    cl_abap_unit_assert=>assert_false( ls_none-verified ).
  ENDMETHOD.

  METHOD jwt_rejects.
    TRY.
        zabaputil_cl_util_util_context=>jwt_decode( `no token` ).
        cl_abap_unit_assert=>fail( `a text without a dot is no token` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>jwt_decode( `a.b.c.d` ).
        cl_abap_unit_assert=>fail( `four parts are no token` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>jwt_create( payload = `{}`
                                                    secret  = `` ).
        cl_abap_unit_assert=>fail( `a token is not signed without a secret` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>jwt_create( payload   = `{}`
                                                    secret    = `s`
                                                    algorithm = `RS256` ).
        cl_abap_unit_assert=>fail( `RS256 is not signed with a shared secret` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD aes_ctr_vector.
    " NIST SP 800-38A, F.5.1 (CTR-AES128): the first block and three bytes
    " of the second - a stream cipher has no block to fill
    DATA(lv_key)   = CONV xstring( `2B7E151628AED2A6ABF7158809CF4F3C` ).
    DATA(lv_iv)    = CONV xstring( `F0F1F2F3F4F5F6F7F8F9FAFBFCFDFEFF` ).
    DATA(lv_plain) = CONV xstring( `6BC1BEE22E409F96E93D7E117393172AAE2D8A` ).

    TRY.
        DATA(lv_cipher) = zabaputil_cl_util_util_context=>crypt_aes_ctr( val = lv_plain
                                                                         key = lv_key
                                                                         iv  = lv_iv ).
      CATCH zabaputil_cx_util_util_error.
        " a system without CL_SEC_SXML_WRITER=>CRYPT_AES_CTR
        RETURN.
    ENDTRY.
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `874D6191B620E3261BEF6864990DB6CE9806F6` )
                                        act = lv_cipher ).
    " the same call decrypts
    cl_abap_unit_assert=>assert_equals(
        exp = lv_plain
        act = zabaputil_cl_util_util_context=>crypt_aes_ctr( val = lv_cipher
                                                             key = lv_key
                                                             iv  = lv_iv ) ).
  ENDMETHOD.

  METHOD aes_key_lengths.
    DATA(lv_iv) = CONV xstring( `F0F1F2F3F4F5F6F7F8F9FAFBFCFDFEFF` ).

    cl_abap_unit_assert=>assert_equals(
        exp = `http://www.w3.org/2001/04/xmlenc#aes128-cbc`
        act = zabaputil_cl_util_util_context=>crypt_aes_algorithm( CONV xstring( `000102030405060708090A0B0C0D0E0F` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `http://www.w3.org/2001/04/xmlenc#aes256-cbc`
        act = zabaputil_cl_util_util_context=>crypt_aes_algorithm(
                  CONV xstring( `000102030405060708090A0B0C0D0E0F000102030405060708090A0B0C0D0E0F` ) ) ).

    " a key of five bytes, a counter block of two, a cipher text without a block
    TRY.
        zabaputil_cl_util_util_context=>crypt_aes_ctr( val = lv_iv
                                                       key = CONV xstring( `0001020304` )
                                                       iv  = lv_iv ).
        cl_abap_unit_assert=>fail( `a key of five bytes is no AES key` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>crypt_aes_ctr( val = lv_iv
                                                       key = lv_iv
                                                       iv  = CONV xstring( `0001` ) ).
        cl_abap_unit_assert=>fail( `a counter block has 16 bytes` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>crypt_aes_encrypt( val = lv_iv
                                                           key = CONV xstring( `0001020304` ) ).
        cl_abap_unit_assert=>fail( `a key of five bytes is no AES key` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>crypt_aes_decrypt( val = lv_iv
                                                           key = lv_iv ).
        cl_abap_unit_assert=>fail( `an IV alone is no cipher text` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD aes_cbc_round_trip.
    " where the system encrypts: the IV in front, another one for each
    " call, and the bytes back
    DATA(lv_key)   = CONV xstring( `000102030405060708090A0B0C0D0E0F101112131415161718191A1B1C1D1E1F` ).
    DATA(lv_plain) = zabaputil_cl_util_util_context=>conv_get_xstring_by_string( `the quick brown fox` ).

    TRY.
        DATA(lv_cipher) = zabaputil_cl_util_util_context=>crypt_aes_encrypt( val = lv_plain
                                                                             key = lv_key ).
      CATCH zabaputil_cx_util_util_error.
        " a runtime without CL_SEC_SXML_WRITER=>ENCRYPT
        RETURN.
    ENDTRY.
    " 16 bytes of IV and two blocks of 16
    cl_abap_unit_assert=>assert_equals( exp = 48
                                        act = xstrlen( lv_cipher ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = lv_plain
        act = zabaputil_cl_util_util_context=>crypt_aes_decrypt( val = lv_cipher
                                                                 key = lv_key ) ).
    cl_abap_unit_assert=>assert_differs(
        exp = lv_cipher
        act = zabaputil_cl_util_util_context=>crypt_aes_encrypt( val = lv_plain
                                                                 key = lv_key ) ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_random DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_random.

CLASS ltcl_random DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS int_stays_in_range FOR TESTING.
    METHODS int_takes_each     FOR TESTING.
    METHODS fallback_in_range  FOR TESTING.
    METHODS string_of_chars    FOR TESTING.
    METHODS bytes_of_length    FOR TESTING.
    METHODS pick_is_a_row      FOR TESTING.
    METHODS shuffle_keeps_rows FOR TESTING.

ENDCLASS.

CLASS ltcl_random IMPLEMENTATION.

  METHOD int_stays_in_range.
    DO 200 TIMES.
      DATA(lv_value) = zabaputil_cl_util_util_context=>random_int( min = -3
                                                                   max = 3 ).
      cl_abap_unit_assert=>assert_true( xsdbool( lv_value >= -3 AND lv_value <= 3 ) ).
    ENDDO.
    " one value, and the bounds the wrong way round
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = zabaputil_cl_util_util_context=>random_int( min = 7
                                                                                          max = 7 ) ).
    DO 50 TIMES.
      lv_value = zabaputil_cl_util_util_context=>random_int( min = 9
                                                             max = 8 ).
      cl_abap_unit_assert=>assert_true( xsdbool( lv_value = 8 OR lv_value = 9 ) ).
    ENDDO.
  ENDMETHOD.

  METHOD int_takes_each.
    " 400 draws of 0 to 3: a value that never comes is no accident
    DATA lt_seen TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    DO 400 TIMES.
      DATA(lv_value) = zabaputil_cl_util_util_context=>random_int( 3 ).
      IF NOT line_exists( lt_seen[ table_line = lv_value ] ).
        INSERT lv_value INTO TABLE lt_seen.
      ENDIF.
    ENDDO.
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( lt_seen ) ).
  ENDMETHOD.

  METHOD fallback_in_range.
    " the generator of a runtime without CL_ABAP_RANDOM
    DATA lt_seen TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    DATA lv_value TYPE i.

    DO 400 TIMES.
      lv_value = zabaputil_cl_util_util_context=>random_fallback( 5 ).
      cl_abap_unit_assert=>assert_true( xsdbool( lv_value >= 0 AND lv_value <= 4 ) ).
      IF NOT line_exists( lt_seen[ table_line = lv_value ] ).
        INSERT lv_value INTO TABLE lt_seen.
      ENDIF.
    ENDDO.
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( lt_seen ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>random_fallback( 1 ) ).
  ENDMETHOD.

  METHOD string_of_chars.
    DATA(lv_text) = zabaputil_cl_util_util_context=>random_string( ).
    cl_abap_unit_assert=>assert_equals( exp = 16
                                        act = strlen( lv_text ) ).
    cl_abap_unit_assert=>assert_true(
        xsdbool( lv_text CO `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789` ) ).

    lv_text = zabaputil_cl_util_util_context=>random_string( length = 40
                                                             chars  = `01` ).
    cl_abap_unit_assert=>assert_equals( exp = 40
                                        act = strlen( lv_text ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_text CO `01` ) ).
    " forty draws of two characters are not all the same
    cl_abap_unit_assert=>assert_true( xsdbool( lv_text CA `0` AND lv_text CA `1` ) ).

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>random_string( length = 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `xxx`
                                        act = zabaputil_cl_util_util_context=>random_string( length = 3
                                                                                             chars  = `x` ) ).
  ENDMETHOD.

  METHOD bytes_of_length.
    cl_abap_unit_assert=>assert_equals(
        exp = 32
        act = xstrlen( zabaputil_cl_util_util_context=>random_bytes( 32 ) ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>random_bytes( 0 ) ).
    cl_abap_unit_assert=>assert_differs( exp = zabaputil_cl_util_util_context=>random_bytes( 16 )
                                         act = zabaputil_cl_util_util_context=>random_bytes( 16 ) ).
  ENDMETHOD.

  METHOD pick_is_a_row.
    DATA lt_empty TYPE string_table.
    FIELD-SYMBOLS <row> TYPE any.

    DATA(lt_tab) = VALUE string_table( ( `a` ) ( `b` ) ( `c` ) ).
    DO 20 TIMES.
      DATA(lr_row) = zabaputil_cl_util_util_context=>random_pick( lt_tab ).
      ASSIGN lr_row->* TO <row>.
      cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_tab[ table_line = <row> ] ) ) ).
    ENDDO.
    cl_abap_unit_assert=>assert_not_bound( zabaputil_cl_util_util_context=>random_pick( lt_empty ) ).
  ENDMETHOD.

  METHOD shuffle_keeps_rows.
    DATA lt_tab    TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    DATA lt_sorted TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    DATA lt_one    TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    DO 50 TIMES.
      INSERT sy-index INTO TABLE lt_tab.
    ENDDO.
    DATA(lt_before) = lt_tab.

    zabaputil_cl_util_util_context=>random_shuffle( CHANGING tab = lt_tab ).
    " fifty rows that come out in their order: once in 50 factorial
    cl_abap_unit_assert=>assert_true( xsdbool( lt_before <> lt_tab ) ).
    lt_sorted = lt_tab.
    SORT lt_sorted BY table_line.
    cl_abap_unit_assert=>assert_equals( exp = lt_before
                                        act = lt_sorted ).

    INSERT 1 INTO TABLE lt_one.
    zabaputil_cl_util_util_context=>random_shuffle( CHANGING tab = lt_one ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_one ) ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_names_iban_diff DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS camel_case          FOR TESTING.
    METHODS snake_case          FOR TESTING.
    METHODS iban_valid          FOR TESTING.
    METHODS iban_invalid        FOR TESTING.
    METHODS diff_equal_texts    FOR TESTING.
    METHODS diff_changed_line   FOR TESTING.
    METHODS diff_added_removed  FOR TESTING.
    METHODS diff_moved_block    FOR TESTING.
    METHODS diff_empty_sides    FOR TESTING.

    METHODS diff_as_text
      IMPORTING
        t_diff        TYPE zabaputil_cl_util_util_context=>ty_t_text_diff
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.

CLASS ltcl_names_iban_diff IMPLEMENTATION.

  METHOD camel_case.
    cl_abap_unit_assert=>assert_equals( exp = `userName`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `user_name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `userName`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `USER_NAME` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `userName`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `user-name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `userName`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( ` user  name ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `userName`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `UserName` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `UserName`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( val         = `user_name`
                                                                                               upper_first = abap_true ) ).
    " a word in mixed case keeps its capitals, a word in capitals is a word
    cl_abap_unit_assert=>assert_equals( exp = `userID`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `userID` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `salesOrderId`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `SALES_ORDER_ID` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `A` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `line2Text`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `line_2_text` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>c_to_camel_case( `` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>c_to_camel_case( `_-_` ) ).
  ENDMETHOD.

  METHOD snake_case.
    cl_abap_unit_assert=>assert_equals( exp = `user_name`
                                        act = zabaputil_cl_util_util_context=>c_to_snake_case( `userName` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `user_name`
                                        act = zabaputil_cl_util_util_context=>c_to_snake_case( `UserName` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `user_name`
                                        act = zabaputil_cl_util_util_context=>c_to_snake_case( `user-name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `user_name`
                                        act = zabaputil_cl_util_util_context=>c_to_snake_case( `User  Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `user_name`
                                        act = zabaputil_cl_util_util_context=>c_to_snake_case( `user_name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `user_name`
                                        act = zabaputil_cl_util_util_context=>c_to_snake_case( `USER_NAME` ) ).
    " a run of capitals is one word, its last capital starts the next
    cl_abap_unit_assert=>assert_equals( exp = `http_request`
                                        act = zabaputil_cl_util_util_context=>c_to_snake_case( `HTTPRequest` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `user_id`
                                        act = zabaputil_cl_util_util_context=>c_to_snake_case( `userID` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `line2_text`
                                        act = zabaputil_cl_util_util_context=>c_to_snake_case( `line2Text` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `abc`
                                        act = zabaputil_cl_util_util_context=>c_to_snake_case( `ABC` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `sales-order-id`
                                        act = zabaputil_cl_util_util_context=>c_to_snake_case( val = `salesOrderId`
                                                                                               sep = `-` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `user_name`
                                        act = zabaputil_cl_util_util_context=>c_to_snake_case( `_user__name_` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>c_to_snake_case( `` ) ).
    " there and back
    cl_abap_unit_assert=>assert_equals(
        exp = `salesOrderId`
        act = zabaputil_cl_util_util_context=>c_to_camel_case(
                  zabaputil_cl_util_util_context=>c_to_snake_case( `salesOrderId` ) ) ).
  ENDMETHOD.

  METHOD iban_valid.
    " the example IBANs of the standard's registry
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_iban( `DE89370400440532013000` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_iban( `DE89 3704 0044 0532 0130 00` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_iban( `de89370400440532013000` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_iban( `GB82WEST12345698765432` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_iban( `FR1420041010050500013M02606` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_iban( `NL91ABNA0417164300` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_iban( `NO9386011117947` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_iban( `MT84MALT011000012345MTLCAST001S` ) ).
    " a country whose length is not listed here: the check digits decide
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_iban( `BR1800360305000010009795493C1` ) ).
  ENDMETHOD.

  METHOD iban_invalid.
    " one digit changed, two digits swapped
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_iban( `DE89370400440532013001` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_iban( `DE89370400440532010300` ) ).
    " a German IBAN has 22 characters
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_iban( `DE8937040044053201300` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_iban( `` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_iban( `1289370400440532013000` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_iban( `DEXX370400440532013000` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_iban( `DE89-3704-0044-0532-0130-00` ) ).
  ENDMETHOD.

  METHOD diff_as_text.
    LOOP AT t_diff INTO DATA(ls_diff).
      result = |{ result }{ ls_diff-operation }{ ls_diff-line }{ ls_diff-old_index }{ ls_diff-new_index } |.
    ENDLOOP.
  ENDMETHOD.

  METHOD diff_equal_texts.
    DATA(lt_text) = VALUE string_table( ( `a` ) ( `b` ) ( `c` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `=a11 =b22 =c33 `
        act = diff_as_text( zabaputil_cl_util_util_context=>text_diff( t_old = lt_text
                                                                       t_new = lt_text ) ) ).
  ENDMETHOD.

  METHOD diff_changed_line.
    " the removed line in front of the added one
    cl_abap_unit_assert=>assert_equals(
        exp = `=a11 -b20 +x02 =c33 `
        act = diff_as_text( zabaputil_cl_util_util_context=>text_diff(
                                t_old = VALUE #( ( `a` ) ( `b` ) ( `c` ) )
                                t_new = VALUE #( ( `a` ) ( `x` ) ( `c` ) ) ) ) ).
  ENDMETHOD.

  METHOD diff_added_removed.
    cl_abap_unit_assert=>assert_equals(
        exp = `=a11 +b02 =c23 `
        act = diff_as_text( zabaputil_cl_util_util_context=>text_diff(
                                t_old = VALUE #( ( `a` ) ( `c` ) )
                                t_new = VALUE #( ( `a` ) ( `b` ) ( `c` ) ) ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `-a10 =b21 =c32 `
        act = diff_as_text( zabaputil_cl_util_util_context=>text_diff(
                                t_old = VALUE #( ( `a` ) ( `b` ) ( `c` ) )
                                t_new = VALUE #( ( `b` ) ( `c` ) ) ) ) ).
    " a line that repeats: the shorter text is part of the longer one
    cl_abap_unit_assert=>assert_equals(
        exp = `=a11 =a22 +a03 `
        act = diff_as_text( zabaputil_cl_util_util_context=>text_diff(
                                t_old = VALUE #( ( `a` ) ( `a` ) )
                                t_new = VALUE #( ( `a` ) ( `a` ) ( `a` ) ) ) ) ).
  ENDMETHOD.

  METHOD diff_moved_block.
    " nothing in common at either end: the middle is all there is, and the
    " longest common subsequence b, c, d is kept
    DATA(lt_diff) = zabaputil_cl_util_util_context=>text_diff(
                        t_old = VALUE #( ( `a` ) ( `b` ) ( `c` ) ( `d` ) )
                        t_new = VALUE #( ( `b` ) ( `c` ) ( `d` ) ( `a` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-a10 =b21 =c32 =d43 +a04 `
                                        act = diff_as_text( lt_diff ) ).

    lt_diff = zabaputil_cl_util_util_context=>text_diff(
                  t_old = VALUE #( ( `1` ) ( `a` ) ( `b` ) ( `c` ) ( `9` ) )
                  t_new = VALUE #( ( `1` ) ( `c` ) ( `a` ) ( `b` ) ( `9` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `=111 +c02 =a23 =b34 -c40 =955 `
                                        act = diff_as_text( lt_diff ) ).
  ENDMETHOD.

  METHOD diff_empty_sides.
    DATA lt_none TYPE string_table.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>text_diff( t_old = lt_none
                                                                                    t_new = lt_none ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `+a01 +b02 `
        act = diff_as_text( zabaputil_cl_util_util_context=>text_diff( t_old = lt_none
                                                                       t_new = VALUE #( ( `a` ) ( `b` ) ) ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `-a10 -b20 `
        act = diff_as_text( zabaputil_cl_util_util_context=>text_diff( t_old = VALUE #( ( `a` ) ( `b` ) )
                                                                       t_new = lt_none ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `-a10 +b01 `
        act = diff_as_text( zabaputil_cl_util_util_context=>text_diff( t_old = VALUE #( ( `a` ) )
                                                                       t_new = VALUE #( ( `b` ) ) ) ) ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_file_content DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_file_content.

CLASS ltcl_file_content DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS utf8_well_formed      FOR TESTING.
    METHODS utf8_malformed        FOR TESTING.
    METHODS encoding_of_bytes     FOR TESTING.
    METHODS ascii_head            FOR TESTING.
    METHODS type_by_signature     FOR TESTING.
    METHODS type_of_containers    FOR TESTING.
    METHODS type_of_office_file   FOR TESTING.
    METHODS type_of_text          FOR TESTING.
    METHODS type_unknown          FOR TESTING.

    METHODS type_of
      IMPORTING
        hex           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS type_of_string
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.

CLASS ltcl_file_content IMPLEMENTATION.

  METHOD type_of.
    DATA(ls_type) = zabaputil_cl_util_util_context=>file_detect_type( CONV xstring( hex ) ).
    result = |{ ls_type-extension } { ls_type-mimetype }|.
  ENDMETHOD.

  METHOD type_of_string.
    DATA(ls_type) = zabaputil_cl_util_util_context=>file_detect_type(
                        zabaputil_cl_util_util_context=>conv_get_xstring_by_string( val ) ).
    result = |{ ls_type-extension } { ls_type-mimetype }|.
  ENDMETHOD.

  METHOD utf8_well_formed.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `` ) ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `48656C6C6F` ) ) ).
    " two, three and four bytes: a-umlaut, the euro sign, an emoji
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `C3A4` ) ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `E282AC` ) ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `F09F9880` ) ) ).
    " the first and last character of each length, and those next to the surrogates
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `C280DFBF` ) ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `E0A080EFBFBF` ) ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `ED9FBFEE8080` ) ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `F0908080F48FBFBF` ) ) ).
    " the byte order mark is a character
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `EFBBBF41` ) ) ).
  ENDMETHOD.

  METHOD utf8_malformed.
    " a-umlaut of a single-byte code page, a following byte alone
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `48E4` ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `80` ) ) ).
    " cut off behind the lead byte, behind the second of three
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `C3` ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `E282` ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `E28241` ) ) ).
    " overlong forms of `/` and of U+0000
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `C0AF` ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `C180` ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `E09FBF` ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `F08FBFBF` ) ) ).
    " a surrogate, and beyond U+10FFFF
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `EDA080` ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `F4908080` ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `F5808080` ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>conv_check_utf8( CONV xstring( `FF` ) ) ).
  ENDMETHOD.

  METHOD encoding_of_bytes.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `US-ASCII`
        act = zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `48656C6C6F` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `UTF-8`
        act = zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `48C3A4` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `UTF-8`
        act = zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `EFBBBF48` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `UTF-16LE`
        act = zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `FFFE4800` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `UTF-16BE`
        act = zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `FEFF0048` ) ) ).
    " a-umlaut as one byte: some single-byte code page
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `48E4` ) ) ).
  ENDMETHOD.

  METHOD ascii_head.
    " `A z~`, a tab, a line feed, NUL and a byte above 127
    cl_abap_unit_assert=>assert_equals(
        exp = `A z~  ??`
        act = zabaputil_cl_util_util_context=>file_ascii_head( val = CONV xstring( `41207A7E090A00E4` )
                                                               max = 100 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `A `
        act = zabaputil_cl_util_util_context=>file_ascii_head( val = CONV xstring( `41207A7E` )
                                                               max = 2 ) ).
    " the first and the last of the printable characters, and the backtick
    cl_abap_unit_assert=>assert_equals(
        exp = `!~``\`
        act = zabaputil_cl_util_util_context=>file_ascii_head( val = CONV xstring( `217E605C` )
                                                               max = 4 ) ).
  ENDMETHOD.

  METHOD type_by_signature.
    cl_abap_unit_assert=>assert_equals( exp = `pdf application/pdf`
                                        act = type_of( `255044462D312E370A` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `png image/png`
                                        act = type_of( `89504E470D0A1A0A0000000D49484452` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `jpg image/jpeg`
                                        act = type_of( `FFD8FFE000104A464946` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `gif image/gif`
                                        act = type_of( `474946383961` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `tif image/tiff`
                                        act = type_of( `49492A0008000000` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `gz application/gzip`
                                        act = type_of( `1F8B0800` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `7z application/x-7z-compressed`
                                        act = type_of( `377ABCAF271C0004` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `cfb application/x-cfb`
                                        act = type_of( `D0CF11E0A1B11AE10000` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `mp3 audio/mpeg`
                                        act = type_of( `494433030000` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `woff2 font/woff2`
                                        act = type_of( `774F463200010000` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `exe application/vnd.microsoft.portable-executable`
                                        act = type_of( `4D5A90000300` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `sqlite application/vnd.sqlite3`
                                        act = type_of( `53514C69746520666F726D617420330010000101` ) ).
    " a bitmap: BM, the size, the reserved bytes
    cl_abap_unit_assert=>assert_equals( exp = `bmp image/bmp`
                                        act = type_of( `424D460000000000000036000000` ) ).
  ENDMETHOD.

  METHOD type_of_containers.
    " RIFF: the format behind the size
    cl_abap_unit_assert=>assert_equals( exp = `webp image/webp`
                                        act = type_of( `524946462400000057454250565038` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `wav audio/wav`
                                        act = type_of( `524946462400000057415645666D7420` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `avi video/x-msvideo`
                                        act = type_of( `5249464624000000415649204C495354` ) ).
    " ISO base media: ftyp and the brand - isom, qt, heic
    cl_abap_unit_assert=>assert_equals( exp = `mp4 video/mp4`
                                        act = type_of( `000000206674797069736F6D00000200` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `mov video/quicktime`
                                        act = type_of( `00000014667479707174202000000000` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `heic image/heic`
                                        act = type_of( `00000018667479706865696300000000` ) ).
    " ustar at offset 257 of a block of zeros
    cl_abap_unit_assert=>assert_equals(
        exp = `tar application/x-tar`
        act = type_of( |{ repeat( val = `00`
                                  occ = 257 ) }7573746172003030| ) ).
  ENDMETHOD.

  METHOD type_of_office_file.
    " a ZIP archive is what its files say
    DATA(lv_zip) = zabaputil_cl_util_util_context=>zip_pack(
                       VALUE #( ( name = `readme.txt` content = CONV xstring( `41` ) ) ) ).
    DATA(ls_type) = zabaputil_cl_util_util_context=>file_detect_type( lv_zip ).
    cl_abap_unit_assert=>assert_equals( exp = `zip`
                                        act = ls_type-extension ).
    cl_abap_unit_assert=>assert_equals( exp = `application/zip`
                                        act = ls_type-mimetype ).

    lv_zip = zabaputil_cl_util_util_context=>zip_pack(
                 VALUE #( ( name = `[Content_Types].xml` content = CONV xstring( `41` ) )
                          ( name = `xl/workbook.xml`     content = CONV xstring( `41` ) ) ) ).
    ls_type = zabaputil_cl_util_util_context=>file_detect_type( lv_zip ).
    cl_abap_unit_assert=>assert_equals( exp = `xlsx`
                                        act = ls_type-extension ).
    cl_abap_unit_assert=>assert_equals( exp = `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`
                                        act = ls_type-mimetype ).

    lv_zip = zabaputil_cl_util_util_context=>zip_pack(
                 VALUE #( ( name = `word/document.xml` content = CONV xstring( `41` ) ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `docx`
        act = zabaputil_cl_util_util_context=>file_detect_type( lv_zip )-extension ).

    lv_zip = zabaputil_cl_util_util_context=>zip_pack(
                 VALUE #( ( name = `META-INF/MANIFEST.MF` content = CONV xstring( `41` ) ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `jar`
        act = zabaputil_cl_util_util_context=>file_detect_type( lv_zip )-extension ).

    " the signature of an archive in front of bytes that are none
    cl_abap_unit_assert=>assert_equals( exp = `zip application/zip`
                                        act = type_of( `504B030400000000` ) ).
  ENDMETHOD.

  METHOD type_of_text.
    cl_abap_unit_assert=>assert_equals( exp = `xml application/xml`
                                        act = type_of_string( `<?xml version="1.0"?><root/>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `svg image/svg+xml`
                                        act = type_of_string( `<?xml version="1.0"?><svg xmlns="x"/>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `svg image/svg+xml`
                                        act = type_of_string( `<svg xmlns="x"/>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `html text/html`
                                        act = type_of_string( |\n<!DOCTYPE html><html></html>| ) ).
    cl_abap_unit_assert=>assert_equals( exp = `html text/html`
                                        act = type_of_string( `<HTML><body/></HTML>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `rtf application/rtf`
                                        act = type_of_string( `{\rtf1\ansi text}` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `json application/json`
                                        act = type_of_string( |\{ "a": [1, 2] \}\n| ) ).
    cl_abap_unit_assert=>assert_equals( exp = `json application/json`
                                        act = type_of_string( `[1,2,3]` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `txt text/plain`
                                        act = type_of_string( `{ not closed` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `txt text/plain`
                                        act = type_of_string( |a;b;c\r\n1;2;3\r\n| ) ).
    " UTF-8 with its byte order mark, and with an umlaut
    cl_abap_unit_assert=>assert_equals( exp = `xml application/xml`
                                        act = type_of( `EFBBBF3C3F786D6C3F3E` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `txt text/plain`
                                        act = type_of( `48C3A46C6C6F` ) ).
  ENDMETHOD.

  METHOD type_unknown.
    DATA(ls_type) = zabaputil_cl_util_util_context=>file_detect_type( CONV xstring( `` ) ).
    cl_abap_unit_assert=>assert_initial( ls_type ).
    " a control character, a single-byte umlaut: no text, and nothing known
    ls_type = zabaputil_cl_util_util_context=>file_detect_type( CONV xstring( `0102030405` ) ).
    cl_abap_unit_assert=>assert_initial( ls_type ).
    ls_type = zabaputil_cl_util_util_context=>file_detect_type( CONV xstring( `48E46C6C6F` ) ).
    cl_abap_unit_assert=>assert_initial( ls_type ).
    " BM as the beginning of a text is no bitmap
    cl_abap_unit_assert=>assert_equals( exp = `txt text/plain`
                                        act = type_of_string( `BMW and others, a text` ) ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_http_sign_oauth DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_http_sign_oauth.

CLASS ltcl_http_sign_oauth DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    CONSTANTS cv_key    TYPE string VALUE `AKIDEXAMPLE`.
    CONSTANTS cv_secret TYPE string VALUE `wJalrXUtnFEMI/K7MDENG+bPxRfiCYEXAMPLEKEY`.
    CONSTANTS cv_stamp  TYPE timestamp VALUE '20150830123600'.

    METHODS aws_documented_request FOR TESTING.
    METHODS aws_vanilla_request    FOR TESTING.
    METHODS aws_post_with_token    FOR TESTING.
    METHODS aws_s3_path_once       FOR TESTING.
    METHODS aws_unsigned_payload   FOR TESTING.
    METHODS aws_rejects            FOR TESTING.
    METHODS oauth_client_basic     FOR TESTING.
    METHODS oauth_client_in_body   FOR TESTING.
    METHODS oauth_password_refresh FOR TESTING.
    METHODS oauth_request_rejects  FOR TESTING.
    METHODS oauth_response_token   FOR TESTING.
    METHODS oauth_response_error   FOR TESTING.

    METHODS header
      IMPORTING
        t_header      TYPE zabaputil_cl_util_util_context=>ty_t_name_value
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.

CLASS ltcl_http_sign_oauth IMPLEMENTATION.

  METHOD header.

    LOOP AT t_header INTO DATA(ls_header) WHERE n = name.
      result = ls_header-v.
    ENDLOOP.

  ENDMETHOD.

  METHOD aws_documented_request.

    " the worked example of the signing documentation
    DATA(lt_header) = zabaputil_cl_util_util_context=>http_sign_aws_v4(
        url            = `https://iam.amazonaws.com/?Action=ListUsers&Version=2010-05-08`
        region         = `us-east-1`
        service        = `iam`
        access_key     = cv_key
        secret_key     = cv_secret
        timestamp      = cv_stamp
        content_sha256 = abap_false
        t_header       = VALUE #( ( n = `Content-Type`
                                    v = `application/x-www-form-urlencoded; charset=utf-8` ) ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = `AWS4-HMAC-SHA256 Credential=AKIDEXAMPLE/20150830/us-east-1/iam/aws4_request, ` &&
              `SignedHeaders=content-type;host;x-amz-date, ` &&
              `Signature=5d672d79c15b13162d9279b0855cfba6789a8edb4c82c400e06b5924a6f2b5d7`
        act = header( t_header = lt_header
                      name     = `Authorization` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20150830T123600Z`
                                        act = header( t_header = lt_header
                                                      name     = `x-amz-date` ) ).
    " the caller's header comes back as it was given, no hash header
    cl_abap_unit_assert=>assert_equals( exp = `application/x-www-form-urlencoded; charset=utf-8`
                                        act = header( t_header = lt_header
                                                      name     = `Content-Type` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_header ) ).

  ENDMETHOD.

  METHOD aws_vanilla_request.

    DATA(lt_header) = zabaputil_cl_util_util_context=>http_sign_aws_v4(
        url            = `https://example.amazonaws.com/`
        region         = `us-east-1`
        service        = `service`
        access_key     = cv_key
        secret_key     = cv_secret
        timestamp      = cv_stamp
        content_sha256 = abap_false ).

    cl_abap_unit_assert=>assert_equals(
        exp = `AWS4-HMAC-SHA256 Credential=AKIDEXAMPLE/20150830/us-east-1/service/aws4_request, ` &&
              `SignedHeaders=host;x-amz-date, ` &&
              `Signature=5fa00fa31553b73ebf1942676e86291e8372ff2a2260956d9b8aae1d763fbf31`
        act = header( t_header = lt_header
                      name     = `Authorization` ) ).

    " no path at all is the path /
    DATA(lt_no_path) = zabaputil_cl_util_util_context=>http_sign_aws_v4(
        url            = `https://EXAMPLE.amazonaws.com:443`
        region         = `us-east-1`
        service        = `service`
        access_key     = cv_key
        secret_key     = cv_secret
        timestamp      = cv_stamp
        content_sha256 = abap_false ).
    cl_abap_unit_assert=>assert_equals( exp = header( t_header = lt_header
                                                      name     = `Authorization` )
                                        act = header( t_header = lt_no_path
                                                      name     = `Authorization` ) ).

  ENDMETHOD.

  METHOD aws_post_with_token.

    " a body, a session token, a query out of order, a path to encode
    " twice, a header value with blanks to collapse
    DATA(lt_header) = zabaputil_cl_util_util_context=>http_sign_aws_v4(
        method        = `post`
        url           = `https://example.execute-api.eu-central-1.amazonaws.com/prod/orders/a b?b=2&a=x%2Fy&a=1`
        body          = `{"id":1}`
        region        = `eu-central-1`
        service       = `execute-api`
        access_key    = cv_key
        secret_key    = cv_secret
        session_token = `TOKEN123`
        timestamp     = cv_stamp
        t_header      = VALUE #( ( n = `Content-Type` v = `application/json` )
                                 ( n = `X-Custom`     v = `  two   spaces ` ) ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = `AWS4-HMAC-SHA256 Credential=AKIDEXAMPLE/20150830/eu-central-1/execute-api/aws4_request, ` &&
              `SignedHeaders=content-type;host;x-amz-content-sha256;x-amz-date;x-amz-security-token;x-custom, ` &&
              `Signature=b8faa80a7f2bb8c5413572cc6ed7137eba5edcc2453c107638b38d1a66400c59`
        act = header( t_header = lt_header
                      name     = `Authorization` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `037c9214eef74cc3887f3a4f085b4e17d76280dafd273b0ee160c09c4ba1cfd4`
                                        act = header( t_header = lt_header
                                                      name     = `x-amz-content-sha256` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `TOKEN123`
                                        act = header( t_header = lt_header
                                                      name     = `x-amz-security-token` ) ).

  ENDMETHOD.

  METHOD aws_s3_path_once.

    DATA(lt_header) = zabaputil_cl_util_util_context=>http_sign_aws_v4(
        method     = `PUT`
        url        = `https://bucket.s3.amazonaws.com/folder/my%20file%2B1.txt`
        body       = `hello`
        region     = `us-east-1`
        service    = `s3`
        access_key = cv_key
        secret_key = cv_secret
        timestamp  = cv_stamp ).

    cl_abap_unit_assert=>assert_equals(
        exp = `AWS4-HMAC-SHA256 Credential=AKIDEXAMPLE/20150830/us-east-1/s3/aws4_request, ` &&
              `SignedHeaders=host;x-amz-content-sha256;x-amz-date, ` &&
              `Signature=be1ac4832e4788e721789ded629da7e62f4d902c68fcca80e60123614e6744f8`
        act = header( t_header = lt_header
                      name     = `Authorization` ) ).

  ENDMETHOD.

  METHOD aws_unsigned_payload.

    DATA(lt_header) = zabaputil_cl_util_util_context=>http_sign_aws_v4(
        url          = `https://bucket.s3.amazonaws.com/a.txt`
        region       = `us-east-1`
        service      = `s3`
        access_key   = cv_key
        secret_key   = cv_secret
        timestamp    = cv_stamp
        payload_hash = `UNSIGNED-PAYLOAD` ).

    cl_abap_unit_assert=>assert_equals( exp = `UNSIGNED-PAYLOAD`
                                        act = header( t_header = lt_header
                                                      name     = `x-amz-content-sha256` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool(
        header( t_header = lt_header
                name     = `Authorization` )
          CS `Signature=2c1f0e515d47d88c51b0278375160c2fed6cc36213ea23cb1c60ffa560dab714` ) ).

  ENDMETHOD.

  METHOD aws_rejects.

    TRY.
        zabaputil_cl_util_util_context=>http_sign_aws_v4( url        = `iam.amazonaws.com/`
                                                          region     = `us-east-1`
                                                          service    = `iam`
                                                          access_key = cv_key
                                                          secret_key = cv_secret ).
        cl_abap_unit_assert=>fail( `a URL without a scheme was signed` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_url).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_url->get_text( ) CS `absolute URL` ) ).
    ENDTRY.

    TRY.
        zabaputil_cl_util_util_context=>http_sign_aws_v4( url        = `https://iam.amazonaws.com/`
                                                          region     = ``
                                                          service    = `iam`
                                                          access_key = cv_key
                                                          secret_key = cv_secret ).
        cl_abap_unit_assert=>fail( `a request without a region was signed` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_region).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_region->get_text( ) CS `required` ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD oauth_client_basic.

    DATA(ls_request) = zabaputil_cl_util_util_context=>http_oauth_request(
        client_id           = `my-client`
        client_secret       = `s3cr:t %`
        grant_type          = `client_credentials`
        scope               = `read write`
        username            = ``
        password            = ``
        refresh_token       = ``
        credentials_in_body = abap_false
        t_param             = VALUE #( ( n = `audience` v = `https://api.example.com/` ) ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = `grant_type=client_credentials&scope=read%20write&audience=https%3A%2F%2Fapi.example.com%2F`
        act = ls_request-body ).
    " base64 of my-client:s3cr%3At%20%25
    cl_abap_unit_assert=>assert_equals( exp = `Basic bXktY2xpZW50OnMzY3IlM0F0JTIwJTI1`
                                        act = header( t_header = ls_request-t_header
                                                      name     = `Authorization` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `application/json`
                                        act = header( t_header = ls_request-t_header
                                                      name     = `Accept` ) ).

  ENDMETHOD.

  METHOD oauth_client_in_body.

    DATA(ls_request) = zabaputil_cl_util_util_context=>http_oauth_request(
        client_id           = `my-client`
        client_secret       = `a&b=c`
        grant_type          = `client_credentials`
        scope               = ``
        username            = ``
        password            = ``
        refresh_token       = ``
        credentials_in_body = abap_true
        t_param             = VALUE #( ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = `grant_type=client_credentials&client_id=my-client&client_secret=a%26b%3Dc`
        act = ls_request-body ).
    cl_abap_unit_assert=>assert_initial( header( t_header = ls_request-t_header
                                                 name     = `Authorization` ) ).

  ENDMETHOD.

  METHOD oauth_password_refresh.

    DATA(ls_password) = zabaputil_cl_util_util_context=>http_oauth_request(
        client_id           = ``
        client_secret       = ``
        grant_type          = `password`
        scope               = ``
        username            = `jane`
        password            = `p w`
        refresh_token       = ``
        credentials_in_body = abap_false
        t_param             = VALUE #( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `grant_type=password&username=jane&password=p%20w`
                                        act = ls_password-body ).
    " no client, no Basic header
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_password-t_header ) ).

    " a field of t_param replaces the one of the same name
    DATA(ls_refresh) = zabaputil_cl_util_util_context=>http_oauth_request(
        client_id           = ``
        client_secret       = ``
        grant_type          = `refresh_token`
        scope               = `a`
        username            = ``
        password            = ``
        refresh_token       = `R1`
        credentials_in_body = abap_false
        t_param             = VALUE #( ( n = `scope` v = `b` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `grant_type=refresh_token&refresh_token=R1&scope=b`
                                        act = ls_refresh-body ).

  ENDMETHOD.

  METHOD oauth_request_rejects.

    TRY.
        zabaputil_cl_util_util_context=>http_oauth_request( client_id           = `c`
                                                            client_secret       = `s`
                                                            grant_type          = `password`
                                                            scope               = ``
                                                            username            = ``
                                                            password            = ``
                                                            refresh_token       = ``
                                                            credentials_in_body = abap_false
                                                            t_param             = VALUE #( ) ).
        cl_abap_unit_assert=>fail( `a password grant without a user was built` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_user).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_user->get_text( ) CS `username` ) ).
    ENDTRY.

    TRY.
        zabaputil_cl_util_util_context=>http_oauth_token( url       = ``
                                                          client_id = `c` ).
        cl_abap_unit_assert=>fail( `a token was fetched without an endpoint` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_url).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_url->get_text( ) CS `token endpoint` ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD oauth_response_token.

    DATA(lv_before) = zabaputil_cl_util_util_context=>time_get_timestamp( ).
    DATA(ls_token) = zabaputil_cl_util_util_context=>http_oauth_response( VALUE #(
        code = 200
        body = `{"access_token":"abc.def","token_type":"Bearer","expires_in":3600,` &&
               `"refresh_token":"r-1","scope":"read write"}` ) ).

    cl_abap_unit_assert=>assert_equals( exp = `abc.def`
                                        act = ls_token-access_token ).
    cl_abap_unit_assert=>assert_equals( exp = `Bearer`
                                        act = ls_token-token_type ).
    cl_abap_unit_assert=>assert_equals( exp = 3600
                                        act = ls_token-expires_in ).
    cl_abap_unit_assert=>assert_equals( exp = `r-1`
                                        act = ls_token-refresh_token ).
    cl_abap_unit_assert=>assert_equals( exp = `read write`
                                        act = ls_token-scope ).
    cl_abap_unit_assert=>assert_true( xsdbool( ls_token-expires_at > lv_before ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( ls_token-raw CS `access_token` ) ).

    " no expires_in: no expiry
    DATA(ls_open) = zabaputil_cl_util_util_context=>http_oauth_response( VALUE #(
        code = 200
        body = `{"access_token":"t"}` ) ).
    cl_abap_unit_assert=>assert_initial( ls_open-expires_in ).
    cl_abap_unit_assert=>assert_initial( ls_open-expires_at ).

  ENDMETHOD.

  METHOD oauth_response_error.

    TRY.
        zabaputil_cl_util_util_context=>http_oauth_response( VALUE #(
            code = 401
            body = `{"error":"invalid_client","error_description":"Unknown client"}` ) ).
        cl_abap_unit_assert=>fail( `an error answer became a token` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_client).
        cl_abap_unit_assert=>assert_equals( exp = `OAUTH_TOKEN_FAILED - HTTP 401: invalid_client - Unknown client`
                                            act = lx_client->get_text( ) ).
    ENDTRY.

    " the error page of a proxy is no JSON
    TRY.
        zabaputil_cl_util_util_context=>http_oauth_response( VALUE #( code = 502
                                                                      body = `<html>Bad Gateway</html>` ) ).
        cl_abap_unit_assert=>fail( `an HTML page became a token` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_html).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_html->get_text( ) CS `HTTP 502` ) ).
    ENDTRY.

    " a success status without a token is no success
    TRY.
        zabaputil_cl_util_util_context=>http_oauth_response( VALUE #( code = 200
                                                                      body = `{"token_type":"Bearer"}` ) ).
        cl_abap_unit_assert=>fail( `an answer without a token passed` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_empty).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_empty->get_text( ) CS `no access_token` ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_sap_wrappers DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_sap_wrappers.

CLASS ltcl_sap_wrappers DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS bdc_recording          FOR TESTING.
    METHODS bdc_rejects            FOR TESTING.
    METHODS source_rejects         FOR TESTING.
    METHODS where_used_escape      FOR TESTING.
    METHODS aunit_rejects          FOR TESTING.
    METHODS aunit_alert_as_text    FOR TESTING.
    METHODS cds_annotation_values  FOR TESTING.
    METHODS idoc_rejects           FOR TESTING.
    METHODS idoc_control_to_row    FOR TESTING.
    METHODS cert_pem_to_der        FOR TESTING.
    METHODS cert_rejects           FOR TESTING.
    METHODS ftp_rejects            FOR TESTING.
    METHODS holiday_rejects        FOR TESTING.
    METHODS otr_rejects            FOR TESTING.
    METHODS update_task_outside    FOR TESTING.
    METHODS method_param_names     FOR TESTING.
    METHODS row_set_by_name        FOR TESTING.
    METHODS without_the_system     FOR TESTING.

    METHODS raised
      IMPORTING
        error TYPE REF TO zabaputil_cx_util_util_error
        text  TYPE string.

ENDCLASS.

CLASS ltcl_sap_wrappers IMPLEMENTATION.

  METHOD raised.

    cl_abap_unit_assert=>assert_true( act = xsdbool( error->get_text( ) CS text )
                                      msg = error->get_text( ) ).

  ENDMETHOD.

  METHOD bdc_recording.

    DATA lt_bdc TYPE zabaputil_cl_util_util_context=>ty_t_bdc.

    zabaputil_cl_util_util_context=>bdc_add_screen( EXPORTING program = `sapmm03m`
                                                              dynpro  = `0100`
                                                    CHANGING  t_bdc   = lt_bdc ).
    zabaputil_cl_util_util_context=>bdc_add_field( EXPORTING name  = `RM03M-MATNR`
                                                             value = `4711`
                                                   CHANGING  t_bdc = lt_bdc ).
    zabaputil_cl_util_util_context=>bdc_add_field( EXPORTING name  = `BDC_OKCODE`
                                                             value = `/00`
                                                   CHANGING  t_bdc = lt_bdc ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_bdc ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_s_bdc( program  = `SAPMM03M`
                                                              dynpro   = `0100`
                                                              dynbegin = abap_true )
        act = lt_bdc[ 1 ] ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_s_bdc( fnam = `BDC_OKCODE`
                                                              fval = `/00` )
        act = lt_bdc[ 3 ] ).

  ENDMETHOD.

  METHOD bdc_rejects.

    DATA lt_bdc TYPE zabaputil_cl_util_util_context=>ty_t_bdc.

    TRY.
        zabaputil_cl_util_util_context=>bdc_call_transaction( tcode = `MM03`
                                                              t_bdc = lt_bdc ).
        cl_abap_unit_assert=>fail( `a transaction ran without a recording` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_empty).
        raised( error = lx_empty
                text  = `recording` ).
    ENDTRY.

    zabaputil_cl_util_util_context=>bdc_add_screen( EXPORTING program = `SAPMM03M`
                                                              dynpro  = `0100`
                                                    CHANGING  t_bdc   = lt_bdc ).
    TRY.
        zabaputil_cl_util_util_context=>bdc_call_transaction( tcode = ``
                                                              t_bdc = lt_bdc ).
        cl_abap_unit_assert=>fail( `a recording ran without a transaction` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_tcode).
        raised( error = lx_tcode
                text  = `transaction code` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>bdc_call_transaction( tcode = `MM03`
                                                              t_bdc = lt_bdc
                                                              mode  = `Q` ).
        cl_abap_unit_assert=>fail( `the mode Q was taken` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_mode).
        raised( error = lx_mode
                text  = `no mode` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>bdc_call_transaction( tcode  = `MM03`
                                                              t_bdc  = lt_bdc
                                                              update = `AS` ).
        cl_abap_unit_assert=>fail( `the update mode AS was taken` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_update).
        raised( error = lx_update
                text  = `no update mode` ).
    ENDTRY.

  ENDMETHOD.

  METHOD source_rejects.

    TRY.
        zabaputil_cl_util_util_context=>source_get_program( `` ).
        cl_abap_unit_assert=>fail( `a program without a name was read` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_name).
        raised( error = lx_name
                text  = `name of the program` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>source_search(
            pattern   = ``
            t_program = VALUE #( ( sign = `I` option = `CP` low = `Z*` ) ) ).
        cl_abap_unit_assert=>fail( `an empty text was searched` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_pattern).
        raised( error = lx_pattern
                text  = `text to search` ).
    ENDTRY.
    " every program of the system is no search
    TRY.
        zabaputil_cl_util_util_context=>source_search( pattern   = `SELECT`
                                                       t_program = VALUE #( ) ).
        cl_abap_unit_assert=>fail( `a search without programs started` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_programs).
        raised( error = lx_programs
                text  = `t_program` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>source_where_used( `` ).
        cl_abap_unit_assert=>fail( `a where-used list without an object` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_object).
        raised( error = lx_object
                text  = `name of the object` ).
    ENDTRY.

  ENDMETHOD.

  METHOD where_used_escape.

    " the underscore of a name is no wildcard of LIKE
    cl_abap_unit_assert=>assert_equals( exp = `ZCL#_MY#_CLASS`
                                        act = zabaputil_cl_util_util_context=>filter_sql_like_escape( `ZCL_MY_CLASS` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `A#%B##C`
                                        act = zabaputil_cl_util_util_context=>filter_sql_like_escape( `A%B#C` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `PLAIN`
                                        act = zabaputil_cl_util_util_context=>filter_sql_like_escape( `PLAIN` ) ).

  ENDMETHOD.

  METHOD aunit_rejects.

    TRY.
        zabaputil_cl_util_util_context=>aunit_run( `` ).
        cl_abap_unit_assert=>fail( `tests ran without an object` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_name).
        raised( error = lx_name
                text  = `name of the object` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>aunit_run( object_name = `ZCL_ANY`
                                                   object_type = `TABL` ).
        cl_abap_unit_assert=>fail( `tests of a table ran` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_type).
        raised( error = lx_type
                text  = `CLAS, PROG or FUGR` ).
    ENDTRY.

  ENDMETHOD.

  METHOD aunit_alert_as_text.

    TYPES:
      BEGIN OF ty_s_text_info,
        id     TYPE c LENGTH 4,
        params TYPE string_table,
      END OF ty_s_text_info.
    TYPES:
      BEGIN OF ty_s_alert,
        kind       TYPE c LENGTH 1,
        header     TYPE ty_s_text_info,
        text_infos TYPE STANDARD TABLE OF ty_s_text_info WITH EMPTY KEY,
      END OF ty_s_alert.

    DATA(ls_alert) = VALUE ty_s_alert(
        kind       = `F`
        header     = VALUE #( params = VALUE #( ( `Critical Assertion Error:` ) ( `'Equals'` ) ) )
        text_infos = VALUE #( ( params = VALUE #( ( `Expected [1]` ) ( `Actual [2]` ) ) )
                              ( params = VALUE #( ) )
                              ( params = VALUE #( ( `  Test 'LTCL=>M'  ` ) ) ) ) ).

    DATA(lt_text) = zabaputil_cl_util_util_context=>aunit_alert_texts( ls_alert ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_text ) ).
    cl_abap_unit_assert=>assert_equals( exp = `[F] Critical Assertion Error: 'Equals'`
                                        act = lt_text[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = `Expected [1] Actual [2]`
                                        act = lt_text[ 2 ] ).
    cl_abap_unit_assert=>assert_equals( exp = `Test 'LTCL=>M'`
                                        act = lt_text[ 3 ] ).

  ENDMETHOD.

  METHOD cds_annotation_values.

    cl_abap_unit_assert=>assert_equals( exp = `Sales Order`
                                        act = zabaputil_cl_util_util_context=>cds_annotation_value( `'Sales Order'` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `it's`
                                        act = zabaputil_cl_util_util_context=>cds_annotation_value( `'it''s'` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `#CHECK`
                                        act = zabaputil_cl_util_util_context=>cds_annotation_value( `#CHECK` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `true`
                                        act = zabaputil_cl_util_util_context=>cds_annotation_value( `true` ) ).
    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabaputil_cl_util_util_context=>cds_annotation_value( `''` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `'`
                                        act = zabaputil_cl_util_util_context=>cds_annotation_value( `'` ) ).

    TRY.
        zabaputil_cl_util_util_context=>cds_get_annotations( `` ).
        cl_abap_unit_assert=>fail( `annotations of no entity were read` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_entity).
        raised( error = lx_entity
                text  = `name of the entity` ).
    ENDTRY.

  ENDMETHOD.

  METHOD idoc_rejects.

    DATA(lt_segment) = VALUE zabaputil_cl_util_util_context=>ty_t_idoc_segment( ( segnam = `E1MARAM`
                                                                                 sdata  = `X` ) ).

    TRY.
        zabaputil_cl_util_util_context=>idoc_create( control   = VALUE #( message_type = `MATMAS` )
                                                     t_segment = lt_segment ).
        cl_abap_unit_assert=>fail( `an IDoc without a basic type was created` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_type).
        raised( error = lx_type
                text  = `basic_type` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>idoc_create( control   = VALUE #( message_type = `MATMAS`
                                                                          basic_type   = `MATMAS05` )
                                                     t_segment = VALUE #( ) ).
        cl_abap_unit_assert=>fail( `an IDoc without segments was created` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_segment).
        raised( error = lx_segment
                text  = `segment` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>idoc_create( control   = VALUE #( message_type = `MATMAS`
                                                                          basic_type   = `MATMAS05`
                                                                          direction    = `3` )
                                                     t_segment = lt_segment ).
        cl_abap_unit_assert=>fail( `an IDoc of direction 3 was created` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_direction).
        raised( error = lx_direction
                text  = `no direction` ).
    ENDTRY.

    TRY.
        zabaputil_cl_util_util_context=>idoc_set_status( docnum = ``
                                                         status = `68` ).
        cl_abap_unit_assert=>fail( `a status was written to no IDoc` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_docnum).
        raised( error = lx_docnum
                text  = `IDoc number` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>idoc_set_status( docnum = `4711`
                                                         status = `6A` ).
        cl_abap_unit_assert=>fail( `the status 6A was written` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_status).
        raised( error = lx_status
                text  = `no IDoc status` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>idoc_reprocess( `` ).
        cl_abap_unit_assert=>fail( `no IDoc was reprocessed` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_reprocess).
        raised( error = lx_reprocess
                text  = `IDoc number` ).
    ENDTRY.

  ENDMETHOD.

  METHOD idoc_control_to_row.

    TYPES:
      BEGIN OF ty_s_edidc,
        docnum TYPE n LENGTH 16,
        direct TYPE c LENGTH 1,
        mestyp TYPE c LENGTH 30,
        idoctp TYPE c LENGTH 30,
        sndprt TYPE c LENGTH 2,
        sndprn TYPE c LENGTH 10,
        rcvprt TYPE c LENGTH 2,
        rcvprn TYPE c LENGTH 10,
      END OF ty_s_edidc.
    DATA ls_row TYPE ty_s_edidc.

    " a row without the port fields: what is not there is left out
    zabaputil_cl_util_util_context=>idoc_fill_control(
      EXPORTING control   = VALUE #( message_type     = `MATMAS`
                                     basic_type       = `MATMAS05`
                                     sender_port      = `SAPDEV`
                                     sender_type      = `LS`
                                     sender_partner   = `DEVCLNT100`
                                     receiver_type    = `LS`
                                     receiver_partner = `QASCLNT200` )
                direction = `2`
      CHANGING  row       = ls_row ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_s_edidc( direct = `2`
                                                                mestyp = `MATMAS`
                                                                idoctp = `MATMAS05`
                                                                sndprt = `LS`
                                                                sndprn = `DEVCLNT100`
                                                                rcvprt = `LS`
                                                                rcvprn = `QASCLNT200` )
                                        act = ls_row ).

  ENDMETHOD.

  METHOD cert_pem_to_der.

    DATA(lv_der) = CONV xstring( `3082010A0282010100C1D2E3F405` ).
    DATA(lv_base64) = zabaputil_cl_util_util_context=>conv_encode_x_base64( lv_der ).

    " DER passes as it is
    cl_abap_unit_assert=>assert_equals( exp = lv_der
                                        act = zabaputil_cl_util_util_context=>cert_get_der( lv_der ) ).

    " PEM: the armor and the line breaks go, with LF and with CR LF
    DATA(lv_pem) = |-----BEGIN CERTIFICATE-----\n{ lv_base64(8) }\n{ lv_base64+8 }\n-----END CERTIFICATE-----\n|.
    cl_abap_unit_assert=>assert_equals(
        exp = lv_der
        act = zabaputil_cl_util_util_context=>cert_get_der(
                  zabaputil_cl_util_util_context=>conv_get_xstring_by_string( lv_pem ) ) ).
    lv_pem = |-----BEGIN CERTIFICATE-----\r\n{ lv_base64 }\r\n-----END CERTIFICATE-----\r\n|.
    cl_abap_unit_assert=>assert_equals(
        exp = lv_der
        act = zabaputil_cl_util_util_context=>cert_get_der(
                  zabaputil_cl_util_util_context=>conv_get_xstring_by_string( lv_pem ) ) ).

    " a chain: the first certificate
    lv_pem = |-----BEGIN CERTIFICATE-----\n{ lv_base64 }\n-----END CERTIFICATE-----\n| &&
             |-----BEGIN CERTIFICATE-----\nAAAA\n-----END CERTIFICATE-----\n|.
    cl_abap_unit_assert=>assert_equals(
        exp = lv_der
        act = zabaputil_cl_util_util_context=>cert_get_der(
                  zabaputil_cl_util_util_context=>conv_get_xstring_by_string( lv_pem ) ) ).

    " too short for either
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `3082` )
                                        act = zabaputil_cl_util_util_context=>cert_get_der( CONV xstring( `3082` ) ) ).

  ENDMETHOD.

  METHOD cert_rejects.

    DATA lv_empty TYPE xstring.

    TRY.
        zabaputil_cl_util_util_context=>cert_parse( lv_empty ).
        cl_abap_unit_assert=>fail( `an empty certificate was parsed` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_parse).
        raised( error = lx_parse
                text  = `certificate is empty` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>cert_add( lv_empty ).
        cl_abap_unit_assert=>fail( `an empty certificate was added` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_add).
        raised( error = lx_add
                text  = `certificate is empty` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>cert_list( context = `` ).
        cl_abap_unit_assert=>fail( `a PSE without a context was read` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_list).
        raised( error = lx_list
                text  = `context and application` ).
    ENDTRY.

  ENDMETHOD.

  METHOD ftp_rejects.

    DATA lv_empty TYPE xstring.

    TRY.
        zabaputil_cl_util_util_context=>ftp_connect( host     = ``
                                                     user     = `u`
                                                     password = `p` ).
        cl_abap_unit_assert=>fail( `a connection to no host was opened` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_host).
        raised( error = lx_host
                text  = `host and user` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>ftp_command( handle  = 1
                                                     command = `` ).
        cl_abap_unit_assert=>fail( `an empty command was sent` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_command).
        raised( error = lx_command
                text  = `command is missing` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>ftp_upload( handle  = 1
                                                    name    = ``
                                                    content = lv_empty ).
        cl_abap_unit_assert=>fail( `a file without a name was written` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_upload).
        raised( error = lx_upload
                text  = `name of the file` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>ftp_download( handle = 1
                                                      name   = `` ).
        cl_abap_unit_assert=>fail( `a file without a name was read` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_download).
        raised( error = lx_download
                text  = `name of the file` ).
    ENDTRY.

  ENDMETHOD.

  METHOD holiday_rejects.

    DATA lv_no_date TYPE d.

    TRY.
        zabaputil_cl_util_util_context=>cal_is_holiday( date        = '20241225'
                                                        calendar_id = `` ).
        cl_abap_unit_assert=>fail( `a holiday without a calendar` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_calendar).
        raised( error = lx_calendar
                text  = `holiday calendar is missing` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>cal_is_holiday( date        = lv_no_date
                                                        calendar_id = `DE` ).
        cl_abap_unit_assert=>fail( `a holiday without a date` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_date).
        raised( error = lx_date
                text  = `date is missing` ).
    ENDTRY.

  ENDMETHOD.

  METHOD otr_rejects.

    TRY.
        zabaputil_cl_util_util_context=>otr_get_text( `` ).
        cl_abap_unit_assert=>fail( `a text without an alias was read` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_alias).
        raised( error = lx_alias
                text  = `alias is missing` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>otr_get_text_by_id( `NOT-A-GUID` ).
        cl_abap_unit_assert=>fail( `a concept that is no id was read` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_concept).
        raised( error = lx_concept
                text  = `no OTR concept` ).
    ENDTRY.

  ENDMETHOD.

  METHOD update_task_outside.

    " a unit test never runs in the update task
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>update_task_is_active( ) ).

  ENDMETHOD.

  METHOD method_param_names.

    DATA(lt_importing) = zabaputil_cl_util_util_context=>sys_method_param_names(
                             type_name = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT`
                             method    = `bdc_add_field`
                             kind      = cl_abap_objectdescr=>importing ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `NAME` ) ( `VALUE` ) )
                                        act = lt_importing ).

    DATA(lt_changing) = zabaputil_cl_util_util_context=>sys_method_param_names(
                            type_name = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT`
                            method    = `BDC_ADD_FIELD`
                            kind      = cl_abap_objectdescr=>changing ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `T_BDC` ) )
                                        act = lt_changing ).

    " no such method, no such class: empty, no dump
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>sys_method_param_names(
                                             type_name = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT`
                                             method    = `NO_SUCH_METHOD`
                                             kind      = cl_abap_objectdescr=>importing ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>sys_method_param_names(
                                             type_name = `ZCL_ABAPUTIL_NO_SUCH_CLASS`
                                             method    = `ANY`
                                             kind      = cl_abap_objectdescr=>importing ) ).

  ENDMETHOD.

  METHOD row_set_by_name.

    TYPES:
      BEGIN OF ty_s_row,
        fnam   TYPE c LENGTH 10,
        number TYPE n LENGTH 6,
      END OF ty_s_row.
    DATA ls_row TYPE ty_s_row.

    zabaputil_cl_util_util_context=>row_set( EXPORTING name  = `fnam`
                                                       value = `MATNR`
                                             CHANGING  row   = ls_row ).
    zabaputil_cl_util_util_context=>row_set( EXPORTING name  = `NUMBER`
                                                       value = 7
                                             CHANGING  row   = ls_row ).
    zabaputil_cl_util_util_context=>row_set( EXPORTING name  = `NOT_THERE`
                                                       value = `x`
                                             CHANGING  row   = ls_row ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE ty_s_row( fnam   = `MATNR`
                                                              number = `000007` )
                                        act = ls_row ).

  ENDMETHOD.

  METHOD without_the_system.

    " a runtime without the repository tables and function modules, and a
    " system without the object: an exception of this catalog or an empty
    " answer, never a dump
    TRY.
        cl_abap_unit_assert=>assert_initial(
            zabaputil_cl_util_util_context=>source_where_used( `ZABAPUTIL_NO_SUCH_OBJECT` ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        cl_abap_unit_assert=>assert_initial(
            zabaputil_cl_util_util_context=>cds_get_annotations( `ZABAPUTIL_NO_SUCH_VIEW` ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>enh_get_implementations(
            t_name = VALUE #( ( sign = `I` option = `EQ` low = `ZABAPUTIL_NONE` ) ) ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>otr_get_text_by_id(
                                                 concept = `00000000000000000000000000000000`
                                                 langu   = `E` ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>source_search(
            pattern   = `ZABAPUTIL_NO_SUCH_TEXT`
            t_program = VALUE #( ( sign = `I` option = `EQ` low = `ZABAPUTIL_NO_SUCH_PROGRAM` ) ) ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! Review findings 2026-12: strings, regular expressions, CSV, checks,
"! texts and messages
"! ================================================================
CLASS ltcl_fix_a DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS date_surplus_digits    FOR TESTING.
    METHODS text_get_iso_langu     FOR TESTING.
    METHODS camel_leading_capitals FOR TESTING.
    METHODS convexit_ext_no_exit   FOR TESTING.
    METHODS cur_decimals_iso       FOR TESTING.
    METHODS collect_skips_no_text  FOR TESTING.
    METHODS ui5_type_lower_case    FOR TESTING.
    METHODS cut_at_empty_sub       FOR TESTING.
    METHODS replace_all_empty_sub  FOR TESTING.
    METHODS csv_cell_no_separator  FOR TESTING.
    METHODS regex_invalid_pattern  FOR TESTING.
    METHODS regex_valid_pattern    FOR TESTING.
    METHODS last_t100_not_bound    FOR TESTING.

ENDCLASS.

CLASS ltcl_fix_a IMPLEMENTATION.

  METHOD date_surplus_digits.
    " digits in one run are the date and nothing else - a ninth digit was
    " dropped and the rest taken for a date
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_date_valid( val    = `202403151`
                                                                                      format = `YYYYMMDD` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>check_is_date_valid( `202403151` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_date_valid( val    = `20240315`
                                                                                     format = `YYYYMMDD` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_date_valid( `20240315` ) ).
    " what stands behind a date after a separator stays a time that is not looked at
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_is_date_valid( `2024-03-15 10:30` ) ).
  ENDMETHOD.

  METHOD text_get_iso_langu.
    " a two-letter ISO code reads the language it names - cut to its first
    " letter, `ES` was `E`, English. Where T100 has no Spanish text (and in
    " the transpiled runtime) both answer in the logon language
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_util_context=>text_get( msgid = `00`
                                                                                   msgno = `055`
                                                                                   langu = `S` )
                                        act = zabaputil_cl_util_util_context=>text_get( msgid = `00`
                                                                                   msgno = `055`
                                                                                   langu = `ES` ) ).
    " a code no language has: the logon language, never empty
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_util_context=>text_get( msgid = `00`
                                                                                   msgno = `055` )
                                        act = zabaputil_cl_util_util_context=>text_get( msgid = `00`
                                                                                   msgno = `055`
                                                                                   langu = `XQ` ) ).
  ENDMETHOD.

  METHOD camel_leading_capitals.
    cl_abap_unit_assert=>assert_equals( exp = `httpRequest`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `HTTPRequest` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `xmlHttpRequestId`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `XMLHttpRequest_id` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `http2Request`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `HTTP2Request` ) ).
    " one capital, inner capitals and PascalCase as before
    cl_abap_unit_assert=>assert_equals( exp = `userName`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `UserName` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `userID`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( `userID` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `HTTPRequest`
                                        act = zabaputil_cl_util_util_context=>c_to_camel_case( val         = `HTTPRequest`
                                                                                          upper_first = abap_true ) ).
  ENDMETHOD.

  METHOD convexit_ext_no_exit.
    " an exit that does not exist converts nothing and raises nothing. The
    " message of an exit that refuses a value needs a system: the
    " transpiled runtime has neither TFDIR nor a conversion exit
    DATA ls_dfies  TYPE zabaputil_cl_util_util_context=>ty_s_dfies.
    DATA lv_result TYPE string.

    ls_dfies-convexit = `ZZ9NO`.
    lv_result = `before`.
    TRY.
        zabaputil_cl_util_util_context=>convexit_ext( EXPORTING name   = ls_dfies
                                                           val    = `1`
                                                 CHANGING  result = lv_result ).
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.
    cl_abap_unit_assert=>assert_equals( exp = `before`
                                        act = lv_result ).
  ENDMETHOD.

  METHOD cur_decimals_iso.
    " the answer of currency_get_decimals: ISO 4217 where no table can be
    " read, not two for every currency
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_util_context=>currency_get_decimals( `JPY` )
                                        act = zabaputil_cl_util_util_context=>cur_get_decimals( `JPY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_util_context=>currency_get_decimals( `KWD` )
                                        act = zabaputil_cl_util_util_context=>cur_get_decimals( `kwd` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = zabaputil_cl_util_util_context=>cur_get_decimals( `EUR` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = zabaputil_cl_util_util_context=>cur_get_decimals( `` ) ).
  ENDMETHOD.

  METHOD collect_skips_no_text.
    " a message without a text is no line of `- ` only
    DATA lt_msg TYPE zabaputil_cl_util_util_context=>ty_t_msg.
    DATA ls_msg TYPE zabaputil_cl_util_util_context=>ty_s_msg.

    ls_msg-type = `E`.
    ls_msg-text = `first`.
    INSERT ls_msg INTO TABLE lt_msg.
    ls_msg-type = `W`.
    ls_msg-text = ``.
    INSERT ls_msg INTO TABLE lt_msg.
    ls_msg-type = `S`.
    ls_msg-text = `third`.
    INSERT ls_msg INTO TABLE lt_msg.

    cl_abap_unit_assert=>assert_equals( exp = |- first{ zabaputil_cl_util_util_context=>cv_char_util_newline }- third|
                                        act = zabaputil_cl_util_util_context=>msg_get_collect( lt_msg ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( zabaputil_cl_util_util_context=>msg_get_texts( lt_msg ) ) ).
  ENDMETHOD.

  METHOD ui5_type_lower_case.
    cl_abap_unit_assert=>assert_equals( exp = `Error`
                                        act = zabaputil_cl_util_util_context=>ui5_get_msg_type( `e` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Error`
                                        act = zabaputil_cl_util_util_context=>ui5_get_msg_type( `a` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Warning`
                                        act = zabaputil_cl_util_util_context=>ui5_get_msg_type( `w` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Success`
                                        act = zabaputil_cl_util_util_context=>ui5_get_msg_type( ` s ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Information`
                                        act = zabaputil_cl_util_util_context=>ui5_get_msg_type( `i` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Information`
                                        act = zabaputil_cl_util_util_context=>ui5_get_msg_type( `` ) ).
  ENDMETHOD.

  METHOD cut_at_empty_sub.
    " nothing to cut at: val as it is, no CX_SY_STRG_PAR_VAL of find( )
    DATA lv_blank TYPE c LENGTH 3.

    cl_abap_unit_assert=>assert_equals( exp = `ZCL_X?a=1`
                                        act = zabaputil_cl_util_util_context=>c_cut_at( val = `ZCL_X?a=1`
                                                                                   sub = `` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ZCL_X?a=1`
                                        act = zabaputil_cl_util_util_context=>c_cut_at( val = `ZCL_X?a=1`
                                                                                   sub = lv_blank ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ZCL_X`
                                        act = zabaputil_cl_util_util_context=>c_cut_at( val = `ZCL_X?a=1`
                                                                                   sub = `?` ) ).
  ENDMETHOD.

  METHOD replace_all_empty_sub.
    " nothing to look for: val as it is, no CX_SY_STRG_PAR_VAL of replace( )
    DATA lv_blank TYPE c LENGTH 3.

    cl_abap_unit_assert=>assert_equals( exp = `a-b-c`
                                        act = zabaputil_cl_util_util_context=>c_replace_all( val     = `a-b-c`
                                                                                        sub     = ``
                                                                                        new_val = `+` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a-b-c`
                                        act = zabaputil_cl_util_util_context=>c_replace_all( val     = `a-b-c`
                                                                                        sub     = lv_blank
                                                                                        new_val = `+` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a+b+c`
                                        act = zabaputil_cl_util_util_context=>c_replace_all( val     = `a-b-c`
                                                                                        sub     = `-`
                                                                                        new_val = `+` ) ).
    " a string of one blank is a text to look for
    cl_abap_unit_assert=>assert_equals( exp = `a_b`
                                        act = zabaputil_cl_util_util_context=>c_replace_all( val     = `a b`
                                                                                        sub     = ` `
                                                                                        new_val = `_` ) ).
  ENDMETHOD.

  METHOD csv_cell_no_separator.
    " no separator to look for: only a quote or a line break asks for quotes
    cl_abap_unit_assert=>assert_equals( exp = `a;b`
                                        act = zabaputil_cl_util_util_context=>csv_escape_cell( val       = `a;b`
                                                                                          separator = `` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `"say ""hi"""`
                                        act = zabaputil_cl_util_util_context=>csv_escape_cell( val       = `say "hi"`
                                                                                          separator = `` ) ).
    cl_abap_unit_assert=>assert_equals( exp = |"a\nb"|
                                        act = zabaputil_cl_util_util_context=>csv_escape_cell( val       = |a\nb|
                                                                                          separator = `` ) ).
  ENDMETHOD.

  METHOD regex_invalid_pattern.
    " an invalid pattern raises the exception of this catalog with the
    " exception of the system as its previous one, from all three methods
    DATA lv_raised TYPE i.

    TRY.
        zabaputil_cl_util_util_context=>regex_match( val   = `abc`
                                                regex = `a(b` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_match).
        lv_raised = lv_raised + 1.
        cl_abap_unit_assert=>assert_bound( lx_match->previous ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>regex_find_all( val   = `abc`
                                                   regex = `a(b` ).
      CATCH zabaputil_cx_util_util_error.
        lv_raised = lv_raised + 1.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>regex_replace_all( val     = `abc`
                                                      regex   = `a(b`
                                                      new_val = `x` ).
      CATCH zabaputil_cx_util_util_error.
        lv_raised = lv_raised + 1.
    ENDTRY.
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lv_raised ).
  ENDMETHOD.

  METHOD regex_valid_pattern.
    " a pattern that is one still does its work
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>regex_match( val   = `abc`
                                                                             regex = `a.c` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>regex_match( val   = `abcd`
                                                                              regex = `a.c` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `x-x`
                                        act = zabaputil_cl_util_util_context=>regex_replace_all( val     = `12-345`
                                                                                            regex   = `[0-9]+`
                                                                                            new_val = `x` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( zabaputil_cl_util_util_context=>regex_find_all( val   = `12-345`
                                                                                                regex = `[0-9]+` ) ) ).
  ENDMETHOD.

  METHOD last_t100_not_bound.
    " no exception, no text - and no access to a reference that is not bound
    DATA lx_none TYPE REF TO cx_root.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>x_get_last_t100( lx_none ) ).
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! REVIEW FINDINGS: URL, HTTP, UUID, FILE DETECTION, XML, SOURCE CODE
"! ================================================================
CLASS ltcl_fix_b DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS encoding_utf16_without_mark    FOR TESTING.
    METHODS etag_weak_current_tag          FOR TESTING.
    METHODS content_type_any_spelling      FOR TESTING.
    METHODS file_types_without_blank       FOR TESTING.
    METHODS source_file_keeps_code         FOR TESTING.
    METHODS param_tab_cuts_fragment        FOR TESTING.
    METHODS c32_to_c22_hex_only            FOR TESTING.
    METHODS authority_protocol_relative    FOR TESTING.
    METHODS source_unknown_class_raises    FOR TESTING.
    METHODS srtti_stringify_round_trip     FOR TESTING.

ENDCLASS.

CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_fix_b.

CLASS ltcl_fix_b IMPLEMENTATION.

  METHOD encoding_utf16_without_mark.

    " AB in UTF-16 without a byte order mark: the zero bytes are below 128
    " and passed as US-ASCII
    cl_abap_unit_assert=>assert_equals(
        exp = `UTF-16LE`
        act = zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `41004200` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `UTF-16BE`
        act = zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `00410042` ) ) ).
    " a-umlaut is of the Latin range too
    cl_abap_unit_assert=>assert_equals(
        exp = `UTF-16LE`
        act = zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `4100E400` ) ) ).

    " no zero byte, or zero bytes in no order: as before
    cl_abap_unit_assert=>assert_equals(
        exp = `US-ASCII`
        act = zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `4142` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `US-ASCII`
        act = zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `41000042` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `UTF-8`
        act = zabaputil_cl_util_util_context=>file_detect_encoding( CONV xstring( `4142C3A4` ) ) ).

  ENDMETHOD.

  METHOD etag_weak_current_tag.

    " a current tag that is weak itself matched nothing but `*`
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = `W/"1.0-11"`
        etag          = `W/"1.0-11"` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = `"a", "1.0-11"`
        etag          = `W/"1.0-11"` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = `"1.0-11-gzip"`
        etag          = `W/"1.0-11"` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>http_check_etag_match(
        if_none_match = `W/"1.0-99"`
        etag          = `W/"1.0-11"` ) ).

  ENDMETHOD.

  METHOD content_type_any_spelling.

    " a field name has no case: the default was sent as a second content
    " type beside the caller's CONTENT-TYPE
    DATA(lt_header) = zabaputil_cl_util_util_context=>http_header_with_type(
        content_type = `application/json`
        t_header     = VALUE #( ( n = `CONTENT-TYPE` v = `text/plain` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_t_name_value( ( n = `CONTENT-TYPE` v = `text/plain` ) )
        act = lt_header ).

    lt_header = zabaputil_cl_util_util_context=>http_header_with_type(
        content_type = `application/json`
        t_header     = VALUE #( ( n = `Content-type` v = `text/xml` ) ( n = `accept` v = `*/*` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_header ) ).

    " none named: the default is added, and an empty one is not
    lt_header = zabaputil_cl_util_util_context=>http_header_with_type(
        content_type = `application/json`
        t_header     = VALUE #( ( n = `accept` v = `*/*` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_t_name_value( ( n = `accept` v = `*/*` )
                                                                ( n = `content-type` v = `application/json` ) )
        act = lt_header ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>http_header_with_type(
                                             content_type = ``
                                             t_header     = VALUE #( ) ) ).

  ENDMETHOD.

  METHOD file_types_without_blank.

    DATA(lt_type) = zabaputil_cl_util_util_context=>source_get_file_types( ).

    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_type[ table_line = `abap` ] ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_type[ table_line = `json` ] ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_type[ table_line = `cssound_document` ] ) ) ).
    LOOP AT lt_type INTO DATA(lv_type).
      cl_abap_unit_assert=>assert_equals( exp = condense( lv_type )
                                          act = lv_type ).
      cl_abap_unit_assert=>assert_not_initial( lv_type ).
    ENDLOOP.

  ENDMETHOD.

  METHOD source_file_keeps_code.

    " the comment column goes, the first character of a statement stays
    DATA(lv_nl) = zabaputil_cl_util_util_context=>cv_char_util_newline.
    cl_abap_unit_assert=>assert_equals(
        exp = |<a>{ lv_nl }DATA x.{ lv_nl }b{ lv_nl }{ lv_nl }{ lv_nl }.{ lv_nl }|
        act = zabaputil_cl_util_util_context=>source_method_to_file(
                  VALUE #( ( `*<a>` ) ( `DATA x.` ) ( `"b` ) ( `*` ) ( `` ) ( `.` ) ) ) ).
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>source_method_to_file( VALUE #( ) ) ).

  ENDMETHOD.

  METHOD param_tab_cuts_fragment.

    " the fragment stayed in the value of the last parameter
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_t_name_value( ( n = `a` v = `1` )
                                                                ( n = `b` v = `2` ) )
        act = zabaputil_cl_util_util_context=>url_param_get_tab( `https://h/p?a=1&b=2#Shell-home` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `2`
        act = zabaputil_cl_util_util_context=>url_param_get( val = `b`
                                                        url = `a=1&b=2#/route` ) ).

    " the query of a launchpad intent sits behind the `#` and is still read
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_t_name_value( ( n = `p` v = `v` ) )
        act = zabaputil_cl_util_util_context=>url_param_get_tab( `#Object-action?p=v` ) ).

  ENDMETHOD.

  METHOD c32_to_c22_hex_only.

    " 32 characters that are no hex digits were encoded as whatever the
    " move into an xstring made of them
    TRY.
        zabaputil_cl_util_util_context=>uuid_conv_c32_to_c22( `550E8400E29B41D4A71644665544000G` ).
        cl_abap_unit_assert=>fail( `no hex digit: expected INVALID_UUID_C32` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_error->get_text( ) CS `INVALID_UUID_C32` ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>uuid_conv_c32_to_c22( `550E8400-E29B-41D4-A716-44665544` ).
        cl_abap_unit_assert=>fail( `hyphens: expected INVALID_UUID_C32` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

    " lower case is still read, and comes back
    cl_abap_unit_assert=>assert_equals(
        exp = `550E8400E29B41D4A716446655440000`
        act = zabaputil_cl_util_util_context=>uuid_conv_c22_to_c32(
                  zabaputil_cl_util_util_context=>uuid_conv_c32_to_c22( `550e8400e29b41d4a716446655440000` ) ) ).

  ENDMETHOD.

  METHOD authority_protocol_relative.

    " `//host/path` has no `://` to cut, and the split at the first slash
    " left nothing
    cl_abap_unit_assert=>assert_equals(
        exp = `host.example`
        act = zabaputil_cl_util_util_context=>url_get_authority( `//Host.Example/path?x=1` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `host.example:8443`
        act = zabaputil_cl_util_util_context=>url_get_authority( `//host.example:8443` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `host.example`
        act = zabaputil_cl_util_util_context=>url_get_authority( `//host.example:443/p?u=https://other` ) ).
    " with a scheme as before
    cl_abap_unit_assert=>assert_equals(
        exp = `host.example`
        act = zabaputil_cl_util_util_context=>url_get_authority( `https://host.example/path` ) ).

  ENDMETHOD.

  METHOD source_unknown_class_raises.

    " neither XCO nor the workbench reads a class that does not exist: the
    " exception of this catalog, not the one of a dynamic call - or no
    " lines, where XCO answers for such a class without raising
    TRY.
        cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>source_get_method(
                                                 iv_classname  = `ZABAPUTIL_CL_NO_SUCH_CLASS`
                                                 iv_methodname = `NO_SUCH_METHOD` ) ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_error->get_text( ) CS `SOURCE_NOT_FOUND` ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD srtti_stringify_round_trip.

    " the one document with type and data, written and read back
    TYPES:
      BEGIN OF ty_s_row,
        name  TYPE string,
        count TYPE i,
      END OF ty_s_row.
    FIELD-SYMBOLS <back> TYPE any.

    DATA(ls_row) = VALUE ty_s_row( name  = `payload-value`
                                   count = 7 ).
    DATA(lv_xml) = zabaputil_cl_util_util_context=>xml_srtti_stringify( ls_row ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_xml CS `payload-value` ) ).

    DATA(lr_back) = zabaputil_cl_util_util_context=>xml_srtti_parse( lv_xml ).
    ASSIGN lr_back->* TO <back>.
    cl_abap_unit_assert=>assert_subrc( ).
    ASSIGN COMPONENT `NAME` OF STRUCTURE <back> TO FIELD-SYMBOL(<name>).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( exp = `payload-value`
                                        act = <name> ).

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_fix_c DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_fix_c.

CLASS ltcl_fix_c DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_city,
        name TYPE string,
        city TYPE string,
      END OF ty_s_city.
    TYPES ty_t_city TYPE STANDARD TABLE OF ty_s_city WITH EMPTY KEY.
    TYPES:
      BEGIN OF ty_s_item,
        category TYPE string,
        amount   TYPE string,
      END OF ty_s_item.
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH EMPTY KEY.
    TYPES:
      BEGIN OF ty_s_address,
        city TYPE string,
      END OF ty_s_address.
    TYPES:
      BEGIN OF ty_s_deep,
        name    TYPE string,
        count   TYPE i,
        address TYPE ty_s_address,
        t_tags  TYPE string_table,
      END OF ty_s_deep.

    METHODS search_help_field_type   FOR TESTING.
    METHODS filter_val_unknown_field FOR TESTING.
    METHODS filter_val_lower_field   FOR TESTING.
    METHODS paginate_no_such_page    FOR TESTING.
    METHODS attri_cloud_long_name    FOR TESTING.
    METHODS relative_name_unbound    FOR TESTING.
    METHODS count_by_lower_field     FOR TESTING.
    METHODS type_name_lower_case     FOR TESTING.
    METHODS data_by_nodes_keeps_type FOR TESTING.
    METHODS diff_complex_component   FOR TESTING.
    METHODS diff_elementary_raises   FOR TESTING.
    METHODS get_by_path_no_text      FOR TESTING.
    METHODS set_by_path_no_number    FOR TESTING.
    METHODS filter_multi_no_struct   FOR TESTING.
    METHODS filter_update_no_entry   FOR TESTING.
    METHODS get_by_struc_elementary  FOR TESTING.
    METHODS sum_by_no_number         FOR TESTING.
    METHODS classes_intf_cloud_error FOR TESTING.
    METHODS ddic_type_name_no_elem   FOR TESTING.
    METHODS intfname_no_reference    FOR TESTING.
    METHODS attri_by_any_no_struct   FOR TESTING.
    METHODS value_descr_without_low  FOR TESTING.

ENDCLASS.

CLASS ltcl_fix_c IMPLEMENTATION.

  METHOD search_help_field_type.
    " a list field without a data element is a text of its output length -
    " the lookup of an empty type name raised for the whole value help
    DATA lr_data TYPE REF TO data.
    FIELD-SYMBOLS <value> TYPE any.

    DATA(lo_type) = zabaputil_cl_util_util_context=>bus_search_help_field_type(
                        VALUE #( fieldname = `CODE` outputlen = 4 ) ).
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>typekind_char
                                        act = lo_type->type_kind ).
    CREATE DATA lr_data TYPE HANDLE lo_type.
    ASSIGN lr_data->* TO <value>.
    <value> = `ABCDEF`.
    cl_abap_unit_assert=>assert_equals( exp = `ABCD`
                                        act = |{ <value> }| ).

    " without a length as well: a string
    lo_type = zabaputil_cl_util_util_context=>bus_search_help_field_type( VALUE #( fieldname = `CODE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>typekind_string
                                        act = lo_type->type_kind ).

    " a data element stays the type of the column
    lo_type = zabaputil_cl_util_util_context=>bus_search_help_field_type(
                  VALUE #( fieldname = `CODE` rollname = `STRING` outputlen = 4 ) ).
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>typekind_string
                                        act = lo_type->type_kind ).
  ENDMETHOD.

  METHOD filter_val_unknown_field.
    " no name of the list is a component: a filter on nothing, the table
    " stays - it lost every row
    DATA(lt_tab) = VALUE ty_t_city( ( name = `Alice` city = `Berlin` )
                                    ( name = `Bob`   city = `Paris` ) ).
    zabaputil_cl_util_util_context=>itab_filter_by_val( EXPORTING val    = `Berlin`
                                                             fields = VALUE #( ( `NO_SUCH_FIELD` ) )
                                                   CHANGING  tab    = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_tab ) ).

    " one name that is a component is the filter, the unknown one is ignored
    zabaputil_cl_util_util_context=>itab_filter_by_val( EXPORTING val    = `Berlin`
                                                             fields = VALUE #( ( `NO_SUCH_FIELD` ) ( `CITY` ) )
                                                   CHANGING  tab    = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_tab ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Alice`
                                        act = lt_tab[ 1 ]-name ).
  ENDMETHOD.

  METHOD filter_val_lower_field.
    DATA(lt_tab) = VALUE ty_t_city( ( name = `Berlin` city = `Paris` )
                                    ( name = `Bob`    city = `Berlin` ) ).
    zabaputil_cl_util_util_context=>itab_filter_by_val( EXPORTING val    = `Berlin`
                                                             fields = VALUE #( ( `city` ) )
                                                   CHANGING  tab    = lt_tab ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_tab ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Bob`
                                        act = lt_tab[ 1 ]-name ).
  ENDMETHOD.

  METHOD paginate_no_such_page.
    " page 0 and a negative page are no page: empty, not the whole table
    DATA lr_result TYPE REF TO data.
    DATA lv_count  TYPE i.
    DATA lv_pages  TYPE i.
    FIELD-SYMBOLS <page> TYPE STANDARD TABLE.

    DATA(lt_tab) = VALUE string_table( ( `a` ) ( `b` ) ( `c` ) ( `d` ) ( `e` ) ).

    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab         = lt_tab
                                                        page        = 0
                                                        page_size   = 2
                                              IMPORTING result      = lr_result
                                                        total_count = lv_count
                                                        total_pages = lv_pages ).
    cl_abap_unit_assert=>assert_bound( lr_result ).
    ASSIGN lr_result->* TO <page>.
    cl_abap_unit_assert=>assert_initial( <page> ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lv_count ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lv_pages ).

    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab       = lt_tab
                                                        page      = -1
                                                        page_size = 2
                                              IMPORTING result    = lr_result ).
    ASSIGN lr_result->* TO <page>.
    cl_abap_unit_assert=>assert_initial( <page> ).

    " a page size of 0 puts all rows on page 1 - there is no page 2
    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab       = lt_tab
                                                        page      = 1
                                                        page_size = 0
                                              IMPORTING result    = lr_result ).
    ASSIGN lr_result->* TO <page>.
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( <page> ) ).
    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab       = lt_tab
                                                        page      = 2
                                                        page_size = 0
                                              IMPORTING result    = lr_result ).
    ASSIGN lr_result->* TO <page>.
    cl_abap_unit_assert=>assert_initial( <page> ).

    " the last page keeps its rows
    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab       = lt_tab
                                                        page      = 3
                                                        page_size = 2
                                              IMPORTING result    = lr_result ).
    ASSIGN lr_result->* TO <page>.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( <page> ) ).
  ENDMETHOD.

  METHOD attri_cloud_long_name.
    " a name longer than the 16 characters of a database table is not cut
    " for the XCO lookup: it is read under its whole name, and one the
    " system does not know has no fields - no exception
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>rtti_get_t_attri_on_cloud( `ZABAPUTIL_T_91_NO_SUCH_TABLE` ) ).
  ENDMETHOD.

  METHOD relative_name_unbound.
    " an unbound reference left the field symbol unassigned, and it was
    " handed on
    DATA lr_tab TYPE REF TO data.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_tab_get_relative_name( lr_tab ) ).

    " a reference to a table of scalars still answers empty
    DATA(lt_text) = VALUE string_table( ( `a` ) ).
    lr_tab = REF #( lt_text ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_tab_get_relative_name( lr_tab ) ).
  ENDMETHOD.

  METHOD count_by_lower_field.
    DATA(lt_tab) = VALUE ty_t_item( ( category = `A` ) ( category = `B` ) ( category = `A` ) ).
    DATA(lt_count) = zabaputil_cl_util_util_context=>itab_count_by( tab       = lt_tab
                                                               fieldname = `category` ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_count ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = lt_count[ n = `A` ]-v ).
    cl_abap_unit_assert=>assert_equals( exp = `1`
                                        act = lt_count[ n = `B` ]-v ).
  ENDMETHOD.

  METHOD type_name_lower_case.
    " a type name is upper case, whatever the caller wrote - as
    " rtti_describe_by_name and rtti_check_class_exists take it
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>rtti_check_type_exists( `string` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_type_exists( `zz_no_such_type_at_all` ) ).

    cl_abap_unit_assert=>assert_bound( zabaputil_cl_util_util_context=>rtti_create_tab_by_name( `string` ) ).
    cl_abap_unit_assert=>assert_not_bound(
        zabaputil_cl_util_util_context=>rtti_create_tab_by_name( `zz_no_such_type_at_all` ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = lines( zabaputil_cl_util_util_context=>rtti_get_t_attri_by_table_name( `ZABAPUTIL_T_91` ) )
        act = lines( zabaputil_cl_util_util_context=>rtti_get_t_attri_by_table_name( `zabaputil_t_91` ) ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = zabaputil_cl_util_util_context=>rtti_get_t_ddic_fixed_values( `XSDBOOLEAN` )
        act = zabaputil_cl_util_util_context=>rtti_get_t_ddic_fixed_values( `xsdboolean` ) ).
  ENDMETHOD.

  METHOD data_by_nodes_keeps_type.
    " the types rtti_get_t_type_node_by_name writes come back as they were
    " read: DECFLOAT34 was a STRING, the small and the long integer an I
    DATA ls_statistics TYPE zabaputil_cl_util_util_context=>ty_s_num_statistics.
    DATA lo_type       TYPE REF TO cl_abap_typedescr.
    FIELD-SYMBOLS <data>  TYPE any.
    FIELD-SYMBOLS <field> TYPE any.

    DATA(lr_data) = zabaputil_cl_util_util_context=>rtti_create_data_by_nodes( VALUE #(
        ( id = 1 parent = 0 kind = `S` )
        ( id = 2 parent = 1 kind = `E` name = `SUM` type = `DECFLOAT34` )
        ( id = 3 parent = 1 kind = `E` name = `SHORT` type = `DECFLOAT16` )
        ( id = 4 parent = 1 kind = `E` name = `LONG` type = `INT8` )
        ( id = 5 parent = 1 kind = `E` name = `SMALL` type = `INT1` )
        ( id = 6 parent = 1 kind = `E` name = `COUNT` type = `I` ) ) ).
    cl_abap_unit_assert=>assert_bound( lr_data ).
    ASSIGN lr_data->* TO <data>.

    ASSIGN COMPONENT `COUNT` OF STRUCTURE <data> TO <field>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>typekind_int
                                        act = cl_abap_typedescr=>describe_by_data( <field> )->type_kind ).

    ASSIGN COMPONENT `SUM` OF STRUCTURE <data> TO <field>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>describe_by_data( ls_statistics-sum )->type_kind
                                        act = cl_abap_typedescr=>describe_by_data( <field> )->type_kind ).
    " a number again: it is calculated with, where the text was joined
    <field> = `1.5`.
    cl_abap_unit_assert=>assert_true( xsdbool( <field> * 2 = 3 ) ).

    " DECFLOAT16 stays the text it was: the transpiled runtime describes
    " no such type
    ASSIGN COMPONENT `SHORT` OF STRUCTURE <data> TO <field>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>typekind_string
                                        act = cl_abap_typedescr=>describe_by_data( <field> )->type_kind ).

    " the integers by their name: what the system knows is that type, what
    " it does not know stays the I it was before
    ASSIGN COMPONENT `LONG` OF STRUCTURE <data> TO <field>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = `INT8`
                                         RECEIVING  p_descr_ref    = lo_type
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc = 0.
      cl_abap_unit_assert=>assert_equals( exp = lo_type->type_kind
                                          act = cl_abap_typedescr=>describe_by_data( <field> )->type_kind ).
    ELSE.
      cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>typekind_int
                                          act = cl_abap_typedescr=>describe_by_data( <field> )->type_kind ).
    ENDIF.

    ASSIGN COMPONENT `SMALL` OF STRUCTURE <data> TO <field>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = `INT1`
                                         RECEIVING  p_descr_ref    = lo_type
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc = 0.
      cl_abap_unit_assert=>assert_equals( exp = lo_type->type_kind
                                          act = cl_abap_typedescr=>describe_by_data( <field> )->type_kind ).
    ELSE.
      cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>typekind_int
                                          act = cl_abap_typedescr=>describe_by_data( <field> )->type_kind ).
    ENDIF.
  ENDMETHOD.

  METHOD diff_complex_component.
    " a component that is a table or a structure has no text: its row names
    " it, with empty values - it went into a string template
    DATA(ls_old) = VALUE ty_s_deep( name    = `a`
                                    count   = 1
                                    address = VALUE #( city = `Berlin` )
                                    t_tags  = VALUE #( ( `x` ) ) ).
    DATA(ls_new) = VALUE ty_s_deep( name    = `b`
                                    count   = 1
                                    address = VALUE #( city = `Paris` )
                                    t_tags  = VALUE #( ( `x` ) ( `y` ) ) ).

    DATA(lt_diff) = zabaputil_cl_util_util_context=>data_diff( old = ls_old
                                                          new = ls_new ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_diff ) ).
    cl_abap_unit_assert=>assert_equals( exp = `a`
                                        act = lt_diff[ fieldname = `NAME` ]-old_value ).
    cl_abap_unit_assert=>assert_equals( exp = `b`
                                        act = lt_diff[ fieldname = `NAME` ]-new_value ).
    cl_abap_unit_assert=>assert_initial( lt_diff[ fieldname = `ADDRESS` ]-old_value ).
    cl_abap_unit_assert=>assert_initial( lt_diff[ fieldname = `ADDRESS` ]-new_value ).
    cl_abap_unit_assert=>assert_initial( lt_diff[ fieldname = `T_TAGS` ]-old_value ).
    cl_abap_unit_assert=>assert_initial( lt_diff[ fieldname = `T_TAGS` ]-new_value ).
  ENDMETHOD.

  METHOD diff_elementary_raises.
    TRY.
        zabaputil_cl_util_util_context=>data_diff( old = `a`
                                              new = `b` ).
        cl_abap_unit_assert=>fail( `expected zabaputil_cx_util_util_error` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_bound( lx_error ).
    ENDTRY.
  ENDMETHOD.

  METHOD get_by_path_no_text.
    " a path that ends at a structure or a table, and an empty path, have
    " no text - they went into a string template
    DATA(ls_data) = VALUE ty_s_deep( name    = `a`
                                     address = VALUE #( city = `Berlin` )
                                     t_tags  = VALUE #( ( `x` ) ) ).

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>data_get_by_path( data = ls_data
                                                                                     path = `address` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>data_get_by_path( data = ls_data
                                                                                     path = `t_tags` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>data_get_by_path( data = ls_data
                                                                                     path = `` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Berlin`
                                        act = zabaputil_cl_util_util_context=>data_get_by_path( data = ls_data
                                                                                           path = `address-city` ) ).
  ENDMETHOD.

  METHOD set_by_path_no_number.
    " letters for a number: the conversion error of the runtime leaves as
    " the exception of this catalog
    DATA(ls_data) = VALUE ty_s_deep( count = 1 ).

    TRY.
        zabaputil_cl_util_util_context=>data_set_by_path( EXPORTING path  = `count`
                                                               value = `abc`
                                                     CHANGING  data  = ls_data ).
        cl_abap_unit_assert=>fail( `expected zabaputil_cx_util_util_error` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_bound( lx_error->previous ).
    ENDTRY.

    " a value that fits is still set
    zabaputil_cl_util_util_context=>data_set_by_path( EXPORTING path  = `count`
                                                           value = `7`
                                                 CHANGING  data  = ls_data ).
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = ls_data-count ).
  ENDMETHOD.

  METHOD filter_multi_no_struct.
    " a value without components: the exception of this catalog, not the
    " failing cast of the runtime
    TRY.
        zabaputil_cl_util_util_context=>filter_get_multi_by_data( `a text` ).
        cl_abap_unit_assert=>fail( `expected zabaputil_cx_util_util_error` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_bound( lx_error ).
    ENDTRY.

    DATA(lt_text) = VALUE string_table( ( `a` ) ).
    TRY.
        zabaputil_cl_util_util_context=>filter_get_multi_by_data( lt_text ).
        cl_abap_unit_assert=>fail( `expected zabaputil_cx_util_util_error` ).
      CATCH zabaputil_cx_util_util_error INTO lx_error.
        cl_abap_unit_assert=>assert_bound( lx_error ).
    ENDTRY.

    " a table of structures keeps its entries
    DATA(lt_city) = VALUE ty_t_city( ).
    cl_abap_unit_assert=>assert_equals(
        exp = 2
        act = lines( zabaputil_cl_util_util_context=>filter_get_multi_by_data( lt_city ) ) ).
  ENDMETHOD.

  METHOD filter_update_no_entry.
    DATA(lt_filter) = VALUE zabaputil_cl_util_util_context=>ty_t_filter_multi(
                          ( name          = `CITY`
                            t_token_added = VALUE #( ( key = `1` text = `Berlin` ) ) ) ).

    TRY.
        zabaputil_cl_util_util_context=>filter_update_tokens( val  = lt_filter
                                                         name = `NO_SUCH_ENTRY` ).
        cl_abap_unit_assert=>fail( `expected zabaputil_cx_util_util_error` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_bound( lx_error ).
    ENDTRY.

    " an entry that is there is updated as before
    DATA(lt_result) = zabaputil_cl_util_util_context=>filter_update_tokens( val  = lt_filter
                                                                       name = `CITY` ).
    DATA(ls_entry) = lt_result[ 1 ].
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_entry-t_token ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Berlin`
                                        act = ls_entry-t_range[ 1 ]-low ).
    cl_abap_unit_assert=>assert_initial( ls_entry-t_token_added ).
  ENDMETHOD.

  METHOD get_by_struc_elementary.
    TRY.
        zabaputil_cl_util_util_context=>itab_get_by_struc( `a text` ).
        cl_abap_unit_assert=>fail( `expected zabaputil_cx_util_util_error` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_bound( lx_error ).
    ENDTRY.
  ENDMETHOD.

  METHOD sum_by_no_number.
    " a text that is no number: the conversion error of the runtime leaves
    " as the exception of this catalog
    DATA(lt_tab) = VALUE ty_t_item( ( category = `A` amount = `1` )
                                    ( category = `A` amount = `abc` ) ).

    TRY.
        zabaputil_cl_util_util_context=>itab_sum_by( tab       = lt_tab
                                                fieldname = `amount` ).
        cl_abap_unit_assert=>fail( `expected zabaputil_cx_util_util_error` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_bound( lx_error->previous ).
    ENDTRY.

    TRY.
        zabaputil_cl_util_util_context=>itab_group_sum_by( tab      = lt_tab
                                                      group_by = `category`
                                                      sum_by   = `amount` ).
        cl_abap_unit_assert=>fail( `expected zabaputil_cx_util_util_error` ).
      CATCH zabaputil_cx_util_util_error INTO lx_error.
        cl_abap_unit_assert=>assert_bound( lx_error->previous ).
    ENDTRY.

    " numbers as text are still added up
    DELETE lt_tab INDEX 2.
    INSERT VALUE #( category = `A` amount = `2.5` ) INTO TABLE lt_tab.
    cl_abap_unit_assert=>assert_equals( exp = CONV decfloat34( `3.5` )
                                        act = zabaputil_cl_util_util_context=>itab_sum_by( tab       = lt_tab
                                                                                      fieldname = `amount` ) ).
  ENDMETHOD.

  METHOD classes_intf_cloud_error.
    " the XCO lookup of ABAP Cloud: where it fails - as in a runtime
    " without XCO - the exception is the one of this catalog; where XCO is
    " there, an interface nobody implements has no classes
    TRY.
        cl_abap_unit_assert=>assert_initial(
            zabaputil_cl_util_util_context=>rtti_get_classes_intf_cloud( `ZABAPUTIL_IF_DOES_NOT_EXIST` ) ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_bound( lx_error->previous ).
      CATCH cx_root.
        cl_abap_unit_assert=>fail( `expected zabaputil_cx_util_util_error` ).
    ENDTRY.
  ENDMETHOD.

  METHOD ddic_type_name_no_elem.
    " no description and one of a structure name no data element: empty,
    " where the dereference and the cast failed
    DATA lo_type TYPE REF TO cl_abap_datadescr.
    DATA ls_city TYPE ty_s_city.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_ddic_type_name( lo_type ) ).

    lo_type ?= cl_abap_typedescr=>describe_by_data( ls_city ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_ddic_type_name( lo_type ) ).

    " an elementary description keeps its name - the part behind TYPE= of
    " whatever absolute name the runtime gives it
    lo_type ?= cl_abap_typedescr=>describe_by_name( `STRING` ).
    cl_abap_unit_assert=>assert_equals( exp = substring_after( val = lo_type->absolute_name
                                                               sub = `\TYPE=` )
                                        act = zabaputil_cl_util_util_context=>rtti_get_ddic_type_name( lo_type ) ).
    cl_abap_unit_assert=>assert_not_initial( zabaputil_cl_util_util_context=>rtti_get_ddic_type_name( lo_type ) ).
  ENDMETHOD.

  METHOD intfname_no_reference.
    " a value that is no reference is typed with no interface: empty, where
    " the cast failed
    DATA lo_json TYPE REF TO zabaputil_if_util_ajs.
    DATA lo_this TYPE REF TO ltcl_fix_c.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_intfname_by_ref( `a text` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_intfname_by_ref( 1 ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_intfname_by_ref( lo_this ) ).
    " a reference typed with an interface is read as before - the part
    " behind INTERFACE= of whatever absolute name the runtime gives it
    DATA(lo_ref) = CAST cl_abap_refdescr( cl_abap_typedescr=>describe_by_data( lo_json ) ).
    cl_abap_unit_assert=>assert_equals( exp = substring_after( val = lo_ref->get_referenced_type( )->absolute_name
                                                               sub = `\INTERFACE=` )
                                        act = zabaputil_cl_util_util_context=>rtti_get_intfname_by_ref( lo_json ) ).
  ENDMETHOD.

  METHOD attri_by_any_no_struct.
    " a scalar and a table of scalars have no components: the exception of
    " this catalog, not CX_SY_MOVE_CAST_ERROR
    TRY.
        zabaputil_cl_util_util_context=>rtti_get_t_attri_by_any( `a text` ).
        cl_abap_unit_assert=>fail( `expected zabaputil_cx_util_util_error` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_bound( lx_error->previous ).
    ENDTRY.

    DATA(lt_text) = VALUE string_table( ( `a` ) ).
    TRY.
        zabaputil_cl_util_util_context=>rtti_get_t_attri_by_any( lt_text ).
        cl_abap_unit_assert=>fail( `expected zabaputil_cx_util_util_error` ).
      CATCH zabaputil_cx_util_util_error INTO lx_error.
        cl_abap_unit_assert=>assert_bound( lx_error->previous ).
    ENDTRY.

    " a structure and a table of structures keep their components
    DATA(lt_city) = VALUE ty_t_city( ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( zabaputil_cl_util_util_context=>rtti_get_t_attri_by_any( lt_city ) ) ).
  ENDMETHOD.

  METHOD value_descr_without_low.
    " a table of structures without a component LOW is no range table:
    " unbound - the lookup of the component was a classic exception
    DATA lt_city  TYPE ty_t_city.
    DATA lt_range TYPE RANGE OF string.

    cl_abap_unit_assert=>assert_not_bound( zabaputil_cl_util_util_context=>rtti_get_value_descr( lt_city ) ).

    DATA(lo_descr) = zabaputil_cl_util_util_context=>rtti_get_value_descr( lt_range ).
    cl_abap_unit_assert=>assert_bound( lo_descr ).
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>typekind_string
                                        act = lo_descr->type_kind ).
  ENDMETHOD.

ENDCLASS.

"! Review fixes: time stamps, calendar and change documents refuse what
"! they cannot work with instead of answering with a wrong value
CLASS ltcl_fix_d DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS diff_ms_no_time_stamp      FOR TESTING.
    METHODS text_by_stampl_known_zone  FOR TESTING.
    METHODS text_by_stampl_long_zone   FOR TESTING.
    METHODS unix_by_stamp_valid        FOR TESTING.
    METHODS add_workdays_invalid_date  FOR TESTING.
    METHODS changdoc_without_objectid  FOR TESTING.
    METHODS date_by_stampl             FOR TESTING.
    METHODS time_by_stampl             FOR TESTING.
    METHODS stampl_by_date_time        FOR TESTING.
    METHODS add_seconds                FOR TESTING.
    METHODS subtract_seconds           FOR TESTING.
    METHODS diff_seconds_initial       FOR TESTING.
    METHODS diff_seconds_no_time_stamp FOR TESTING.

ENDCLASS.


CLASS ltcl_fix_d IMPLEMENTATION.

  METHOD diff_ms_no_time_stamp.
    " eight digits are a date, not a time stamp: it was counted as 0
    " seconds, the first of January 1970
    TRY.
        DATA(lv_ms) = zabaputil_cl_util_util_context=>time_diff_milliseconds( time_from = `20261003.0000000`
                                                                              time_to   = `20261003101500.0000000` ).
        cl_abap_unit_assert=>fail( |no exception, { lv_ms } ms| ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( exp = `*no time stamp*`
                                             act = lx->get_text( ) ).
    ENDTRY.
    TRY.
        lv_ms = zabaputil_cl_util_util_context=>time_diff_milliseconds( time_from = `20261003101500.0000000`
                                                                        time_to   = `-20261003101500.0000000` ).
        cl_abap_unit_assert=>fail( |no exception, { lv_ms } ms| ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    " two valid ones are counted as before
    cl_abap_unit_assert=>assert_equals(
        exp = 1500
        act = zabaputil_cl_util_util_context=>time_diff_milliseconds( time_from = `20261003101500.0000000`
                                                                      time_to   = `20261003101501.5000000` ) ).
  ENDMETHOD.

  METHOD text_by_stampl_known_zone.
    " a zone the system knows passes the check - the hour is the zone's
    " (15 on a system, 14 where the template does not convert)
    cl_abap_unit_assert=>assert_char_cp(
        exp = `2026-11-23 1+:05:09`
        act = zabaputil_cl_util_util_context=>time_get_text_by_stampl( val       = CONV timestampl( `20261123140509` )
                                                                       time_zone = `CET` ) ).
  ENDMETHOD.

  METHOD text_by_stampl_long_zone.
    TRY.
        DATA(lv_text) = zabaputil_cl_util_util_context=>time_get_text_by_stampl(
                            val       = CONV timestampl( `20261123140509` )
                            time_zone = `Europe/Berlin` ).
        cl_abap_unit_assert=>fail( |no exception, { lv_text }| ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD unix_by_stamp_valid.
    cl_abap_unit_assert=>assert_equals(
        exp = CONV zabaputil_cl_util_util_context=>ty_unix_seconds( 946684800 )
        act = zabaputil_cl_util_util_context=>time_get_unix_by_stamp( CONV timestamp( `20000101000000` ) ) ).
  ENDMETHOD.

  METHOD add_workdays_invalid_date.
    " 30 February and no date at all were counted on from as they were - a
    " variable, so the syntax check does not reject the literal
    DATA(lv_invalid) = `20240230`.
    TRY.
        DATA(lv_date) = zabaputil_cl_util_util_context=>cal_add_workdays( date = CONV d( lv_invalid )
                                                                          days = 1 ).
        cl_abap_unit_assert=>fail( |invalid date - must raise, not { lv_date }| ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( exp = `*invalid date*`
                                             act = lx->get_text( ) ).
    ENDTRY.
    TRY.
        lv_date = zabaputil_cl_util_util_context=>cal_add_workdays( date = VALUE d( )
                                                                    days = -3 ).
        cl_abap_unit_assert=>fail( |initial date - must raise, not { lv_date }| ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    " a valid date goes back over the weekend as before
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240315` )
        act = zabaputil_cl_util_util_context=>cal_add_workdays( date = CONV d( `20240318` )
                                                                days = -1 ) ).
  ENDMETHOD.

  METHOD changdoc_without_objectid.
    " refused before either API is asked for the whole object class
    TRY.
        DATA(lt_doc) = zabaputil_cl_util_util_context=>changdoc_read( objectclass = `MATERIAL`
                                                                      objectid    = `` ).
        cl_abap_unit_assert=>fail( |no object id - must raise, not { lines( lt_doc ) } rows| ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( exp = `*no object id*`
                                             act = lx->get_text( ) ).
    ENDTRY.
    TRY.
        lt_doc = zabaputil_cl_util_util_context=>changdoc_read( objectclass = `MATERIAL`
                                                                objectid    = `   ` ).
        cl_abap_unit_assert=>fail( |blank object id - must raise, not { lines( lt_doc ) } rows| ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD date_by_stampl.
    " no time stamp stays no date
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>time_get_date_by_stampl( VALUE timestampl( ) ) ).
    " noon in UTC is the 23rd or, far in the east, the 24th
    cl_abap_unit_assert=>assert_char_cp(
        exp = `2026112+`
        act = |{ zabaputil_cl_util_util_context=>time_get_date_by_stampl( CONV timestampl( `20261123120000` ) ) }| ).
  ENDMETHOD.

  METHOD time_by_stampl.
    " no time stamp stays no time
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>time_get_time_by_stampl( VALUE timestampl( ) ) ).
    " the hour is the zone's, and so are the minutes of a zone with a
    " quarter - the seconds are not
    cl_abap_unit_assert=>assert_char_cp(
        exp = `++++15`
        act = |{ zabaputil_cl_util_util_context=>time_get_time_by_stampl( CONV timestampl( `20261123123015` ) ) }| ).
  ENDMETHOD.

  METHOD stampl_by_date_time.
    " no date and no time stay no time stamp
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>time_get_stampl_by_date_time( date = VALUE d( )
                                                                      time = VALUE t( ) ) ).
    " and the way back gives the date and the time that went in
    DATA(lv_stamp) = zabaputil_cl_util_util_context=>time_get_stampl_by_date_time( date = CONV d( `20240615` )
                                                                                   time = CONV t( `123015` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240615` )
        act = zabaputil_cl_util_util_context=>time_get_date_by_stampl( lv_stamp ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV t( `123015` )
        act = zabaputil_cl_util_util_context=>time_get_time_by_stampl( lv_stamp ) ).
  ENDMETHOD.

  METHOD add_seconds.
    cl_abap_unit_assert=>assert_equals(
        exp = CONV timestampl( `20261123140609` )
        act = zabaputil_cl_util_util_context=>time_add_seconds( time    = CONV timestampl( `20261123140509` )
                                                                seconds = 60 ) ).
  ENDMETHOD.

  METHOD subtract_seconds.
    cl_abap_unit_assert=>assert_equals(
        exp = CONV timestampl( `20261123140439` )
        act = zabaputil_cl_util_util_context=>time_subtract_seconds( time    = CONV timestampl( `20261123140509` )
                                                                     seconds = 30 ) ).
  ENDMETHOD.

  METHOD diff_seconds_initial.
    " nothing to count from or to is 0, as in time_diff_milliseconds - the
    " exception of CL_ABAP_TSTMP left the method unwrapped
    cl_abap_unit_assert=>assert_equals(
        exp = 0
        act = zabaputil_cl_util_util_context=>time_diff_seconds( time_from = VALUE timestampl( )
                                                                 time_to   = CONV timestampl( `20261123140509` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = 0
        act = zabaputil_cl_util_util_context=>time_diff_seconds( time_from = CONV timestampl( `20261123140509` )
                                                                 time_to   = VALUE timestampl( ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = 90
        act = zabaputil_cl_util_util_context=>time_diff_seconds( time_from = CONV timestampl( `20261123140509` )
                                                                 time_to   = CONV timestampl( `20261123140639` ) ) ).
  ENDMETHOD.

  METHOD diff_seconds_no_time_stamp.
    " eight digits are a date, not a time stamp: what CL_ABAP_TSTMP raises
    " for it arrives as the exception of this catalog
    TRY.
        DATA(lv_seconds) = zabaputil_cl_util_util_context=>time_diff_seconds(
                               time_from = CONV timestampl( `20261003` )
                               time_to   = CONV timestampl( `20261123140509` ) ).
        cl_abap_unit_assert=>fail( |no exception, { lv_seconds } s| ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.

" ================================================================
" Review fixes, package e: application log, GOS, jobs, locks,
" transport requests. Wrappers of SAP objects the transpiled runtime
" does not have - what runs everywhere is the guard in front of the
" SAP call, and what a system answers for an object that is not there.
" ================================================================
CLASS ltcl_fix_e DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_fix_e.

CLASS ltcl_fix_e DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    DATA mv_cloud  TYPE abap_bool.
    DATA mv_cached TYPE abap_bool.

    METHODS setup.
    METHODS teardown.

    METHODS bal_search_no_criteria   FOR TESTING.
    METHODS bal_search_no_log        FOR TESTING.
    METHODS gos_list_no_attachment   FOR TESTING.
    METHODS job_report_on_cloud      FOR TESTING.
    METHODS lock_read_on_cloud       FOR TESTING.
    METHODS lock_delete_on_cloud     FOR TESTING.
    METHODS lock_owner_lower_names   FOR TESTING.
    METHODS tr_released_unknown      FOR TESTING.
    METHODS bus_tr_add_on_cloud      FOR TESTING.

    "! the methods run as on ABAP Cloud until teardown
    METHODS as_cloud.

    METHODS not_on_cloud
      IMPORTING
        error  TYPE REF TO zabaputil_cx_util_util_error
        method TYPE string.

ENDCLASS.

CLASS ltcl_fix_e IMPLEMENTATION.

  METHOD setup.

    mv_cloud  = zabaputil_cl_util_util_context=>gv_check_cloud.
    mv_cached = zabaputil_cl_util_util_context=>gv_check_cloud_cached.

  ENDMETHOD.

  METHOD teardown.

    zabaputil_cl_util_util_context=>gv_check_cloud        = mv_cloud.
    zabaputil_cl_util_util_context=>gv_check_cloud_cached = mv_cached.

  ENDMETHOD.

  METHOD as_cloud.

    zabaputil_cl_util_util_context=>gv_check_cloud        = abap_true.
    zabaputil_cl_util_util_context=>gv_check_cloud_cached = abap_true.

  ENDMETHOD.

  METHOD not_on_cloud.

    cl_abap_unit_assert=>assert_equals( exp = |{ method }: not available on ABAP Cloud|
                                        act = error->get_text( ) ).

  ENDMETHOD.

  METHOD bal_search_no_criteria.

    " on-premise a search without any criterion is refused by
    " BAL_DB_SEARCH (NO_FILTER_CRITERIA): it raises and is no empty
    " result - as every search does that could not be made
    IF zabaputil_cl_util_util_context=>check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.
    TRY.
        zabaputil_cl_util_util_context=>bal_search( ).
        cl_abap_unit_assert=>fail( `a search that was not made read as no log` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>bal_read( object    = ``
                                                  subobject = ``
                                                  id        = `` ).
        cl_abap_unit_assert=>fail( `a read without a search read as no message` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD bal_search_no_log.

    " no log of the object is an empty result, not an exception; a runtime
    " without the BAL modules raises
    TRY.
        cl_abap_unit_assert=>assert_initial(
            zabaputil_cl_util_util_context=>bal_search( object = `ZABAPUTIL_NO_SUCH_LOG` ) ).
        zabaputil_cl_util_util_context=>bal_delete_before( object      = `ZABAPUTIL_NO_SUCH_LOG`
                                                           with_commit = abap_false ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD gos_list_no_attachment.

    " an object without attachments is an empty list; a runtime without
    " the link service raises - it is not "no attachments" there
    TRY.
        cl_abap_unit_assert=>assert_initial(
            zabaputil_cl_util_util_context=>gos_list( object_type = `ZABAPUTIL`
                                                      object_key  = `ZABAPUTIL_NO_SUCH_OBJECT` ) ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD job_report_on_cloud.

    " the raise names job_submit_report - it was the one of job_submit,
    " which asked for a parameter this method does not have
    as_cloud( ).
    TRY.
        zabaputil_cl_util_util_context=>job_submit_report( `ZABAPUTIL_NO_SUCH_REPORT` ).
        cl_abap_unit_assert=>fail( `a report was submitted on ABAP Cloud` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        not_on_cloud( error  = lx
                      method = `job_submit_report` ).
    ENDTRY.

  ENDMETHOD.

  METHOD lock_read_on_cloud.

    as_cloud( ).
    TRY.
        zabaputil_cl_util_util_context=>lock_read( ).
        cl_abap_unit_assert=>fail( `the lock table was read on ABAP Cloud` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        not_on_cloud( error  = lx
                      method = `lock_read` ).
    ENDTRY.

  ENDMETHOD.

  METHOD lock_delete_on_cloud.

    " abap_false read as "ENQUE_DELETE refused the entries"
    as_cloud( ).
    TRY.
        zabaputil_cl_util_util_context=>lock_delete_entries( VALUE #( ( lock_object = `ZABAPUTIL_T_91` ) ) ).
        cl_abap_unit_assert=>fail( `lock entries were deleted on ABAP Cloud` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        not_on_cloud( error  = lx
                      method = `lock_delete_entries` ).
    ENDTRY.

  ENDMETHOD.

  METHOD lock_owner_lower_names.

    " the names of the key fields in lower case, as lock_call_function
    " takes them: they are the key of the lock - read as not given they
    " matched the lock of any table. Nobody locks this table, so the
    " owner is empty; never an exception
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>lock_get_owner(
            val     = `ENQUEUE_E_TABLE`
            t_param = VALUE #( ( name = `tabname` value = `ZABAPUTIL_NO_SUCH_TABLE` )
                               ( name = `varkey`  value = `ZABAPUTIL_NO_SUCH_KEY` ) ) ) ).

  ENDMETHOD.

  METHOD tr_released_unknown.

    " a request that does not exist is not released (status R and N are);
    " ABAP Cloud raises for a request it cannot read
    TRY.
        cl_abap_unit_assert=>assert_false(
            zabaputil_cl_util_util_context=>tr_is_released( `ZABAPUTIL_NO_REQUEST` ) ).
      CATCH zabaputil_cx_util_util_error.
        cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>check_abap_cloud( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD bus_tr_add_on_cloud.

    " the call came back without recording anything - the caller took
    " the entries for recorded
    DATA lt_row TYPE STANDARD TABLE OF zabaputil_cl_util_util_context=>ty_s_name_value WITH EMPTY KEY.

    as_cloud( ).
    TRY.
        zabaputil_cl_util_util_context=>bus_tr_add( ir_data      = REF #( lt_row )
                                                    iv_tabname   = `ZABAPUTIL_T_91`
                                                    is_transport = VALUE #( task = `ZABAPUTIL_NO_TASK` ) ).
        cl_abap_unit_assert=>fail( `nothing was recorded on ABAP Cloud and nothing was said` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        not_on_cloud( error  = lx
                      method = `bus_tr_add` ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.


" one call per method with literal arguments and the value it returns:
" the API pages take the call of a method from here
CLASS ltcl_hunt_f DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_ret,
        type       TYPE c LENGTH 1,
        id         TYPE c LENGTH 20,
        number     TYPE n LENGTH 3,
        message    TYPE c LENGTH 220,
        message_v1 TYPE c LENGTH 50,
        message_v2 TYPE c LENGTH 50,
        message_v3 TYPE c LENGTH 50,
        message_v4 TYPE c LENGTH 50,
      END OF ty_s_ret,
      ty_t_ret TYPE STANDARD TABLE OF ty_s_ret WITH EMPTY KEY.

    METHODS text_align               FOR TESTING RAISING cx_static_check.
    METHODS xml_stringify_parse      FOR TESTING RAISING cx_static_check.
    METHODS xml_srtti_descr          FOR TESTING RAISING cx_static_check.
    METHODS entity_select            FOR TESTING RAISING cx_static_check.
    METHODS uuid_get_c32             FOR TESTING RAISING cx_static_check.
    METHODS uuid_get_c22             FOR TESTING RAISING cx_static_check.
    METHODS uuid_get_c36             FOR TESTING RAISING cx_static_check.
    METHODS app_get_url_source_code  FOR TESTING RAISING cx_static_check.
    METHODS url_escape               FOR TESTING RAISING cx_static_check.
    METHODS itab_filter_by_t_range   FOR TESTING RAISING cx_static_check.
    METHODS itab_to_json             FOR TESTING RAISING cx_static_check.
    METHODS itab_from_json           FOR TESTING RAISING cx_static_check.
    METHODS itab_filter_check_field  FOR TESTING RAISING cx_static_check.
    METHODS filter_get_data_by_multi FOR TESTING RAISING cx_static_check.
    METHODS rtti_check_serializable  FOR TESTING RAISING cx_static_check.
    METHODS rtti_typedescr_by_ref    FOR TESTING RAISING cx_static_check.
    METHODS rtti_create_sel_tab_type FOR TESTING RAISING cx_static_check.
    METHODS rtti_check_kind_dref     FOR TESTING RAISING cx_static_check.
    METHODS rtti_check_boolean_descr FOR TESTING RAISING cx_static_check.
    METHODS ui5_get_model_type       FOR TESTING RAISING cx_static_check.
    METHODS ui5_get_format_options   FOR TESTING RAISING cx_static_check.
    METHODS ui5_binding_by_kind      FOR TESTING RAISING cx_static_check.
    METHODS msg_get_by_msg           FOR TESTING RAISING cx_static_check.
    METHODS x_raise                  FOR TESTING RAISING cx_static_check.
    METHODS msg_get_text             FOR TESTING RAISING cx_static_check.
    METHODS msg_get_by_sy            FOR TESTING RAISING cx_static_check.
    METHODS msg_map                  FOR TESTING RAISING cx_static_check.
    METHODS bapi_msg_add_sy          FOR TESTING RAISING cx_static_check.
    METHODS cal_is_workday           FOR TESTING RAISING cx_static_check.
    METHODS time_get_user_timezone   FOR TESTING RAISING cx_static_check.
    METHODS context_get_tenant       FOR TESTING RAISING cx_static_check.
    METHODS context_get_sy           FOR TESTING RAISING cx_static_check.
    METHODS context_get_user         FOR TESTING RAISING cx_static_check.
    METHODS param_get_user_default   FOR TESTING RAISING cx_static_check.
    METHODS db_check_table_exists    FOR TESTING RAISING cx_static_check.
    METHODS db_select_by_name        FOR TESTING RAISING cx_static_check.
    METHODS db_count_by_name         FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_hunt_f IMPLEMENTATION.

  METHOD text_align.

    cl_abap_unit_assert=>assert_equals(
        exp = `   abc`
        act = zabaputil_cl_util_util_context=>text_align( val = `abc` width = 6 align = `RIGHT` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `  abc   `
        act = zabaputil_cl_util_util_context=>text_align( val = `abc` width = 8 align = `CENTER` ) ).

  ENDMETHOD.

  METHOD xml_stringify_parse.

    " what xml_stringify writes, xml_parse reads back into a variable of the same type
    DATA lv_text TYPE string.

    zabaputil_cl_util_util_context=>xml_parse(
      EXPORTING xml = zabaputil_cl_util_util_context=>xml_stringify( `abc` )
      IMPORTING any = lv_text ).

    cl_abap_unit_assert=>assert_equals( exp = `abc`
                                        act = lv_text ).
    cl_abap_unit_assert=>assert_true(
        xsdbool( zabaputil_cl_util_util_context=>xml_stringify( `abc` ) CS `<DATA>abc</DATA>` ) ).

  ENDMETHOD.

  METHOD xml_srtti_descr.

    cl_abap_unit_assert=>assert_not_initial( zabaputil_cl_util_util_context=>xml_srtti_descr( `text` ) ).

  ENDMETHOD.

  METHOD entity_select.

    " the table of this catalog is the one entity every target has
    cl_abap_unit_assert=>assert_not_initial(
        zabaputil_cl_util_util_context=>entity_select( entity = `ZABAPUTIL_T_91` max = 10 ) ).

  ENDMETHOD.

  METHOD uuid_get_c32.

    cl_abap_unit_assert=>assert_not_initial( zabaputil_cl_util_util_context=>uuid_get_c32( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 32
                                        act = strlen( zabaputil_cl_util_util_context=>uuid_get_c32( ) ) ).

  ENDMETHOD.

  METHOD uuid_get_c22.

    cl_abap_unit_assert=>assert_not_initial( zabaputil_cl_util_util_context=>uuid_get_c22( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 22
                                        act = strlen( zabaputil_cl_util_util_context=>uuid_get_c22( ) ) ).

  ENDMETHOD.

  METHOD uuid_get_c36.

    cl_abap_unit_assert=>assert_not_initial( zabaputil_cl_util_util_context=>uuid_get_c36( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 36
                                        act = strlen( zabaputil_cl_util_util_context=>uuid_get_c36( ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `-`
        act = substring( val = zabaputil_cl_util_util_context=>uuid_get_c36( ) off = 8 len = 1 ) ).

  ENDMETHOD.

  METHOD app_get_url_source_code.

    cl_abap_unit_assert=>assert_equals(
        exp = `https://my.host:44300/sap/bc/adt/oo/classes/ZCL_MY_APP/source/main`
        act = zabaputil_cl_util_util_context=>app_get_url_source_code( classname = `ZCL_MY_APP`
                                                                       origin    = `https://my.host:44300` ) ).

  ENDMETHOD.

  METHOD url_escape.

    cl_abap_unit_assert=>assert_equals( exp = `a%20b%2Fc%3Fd%3De%26f`
                                        act = zabaputil_cl_util_util_context=>url_escape( `a b/c?d=e&f` ) ).

  ENDMETHOD.

  METHOD itab_filter_by_t_range.

    DATA(lt_tab) = VALUE zabaputil_cl_util_util_context=>ty_t_name_value( ( n = `A` v = `1` )
                                                                          ( n = `B` v = `2` ) ).

    zabaputil_cl_util_util_context=>itab_filter_by_t_range(
      EXPORTING val = VALUE #( ( name = `N` t_range = VALUE #( ( sign = `I` option = `EQ` low = `B` ) ) ) )
      CHANGING  tab = lt_tab ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_tab ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = lt_tab[ 1 ]-v ).

  ENDMETHOD.

  METHOD itab_to_json.

    cl_abap_unit_assert=>assert_equals(
        exp = `[{"n":"A","v":"1"}]`
        act = zabaputil_cl_util_util_context=>itab_to_json(
                  VALUE zabaputil_cl_util_util_context=>ty_t_name_value( ( n = `A` v = `1` ) ) ) ).

  ENDMETHOD.

  METHOD itab_from_json.

    DATA lt_tab TYPE zabaputil_cl_util_util_context=>ty_t_name_value.

    zabaputil_cl_util_util_context=>itab_from_json( EXPORTING val  = `[{"n":"A","v":"1"},{"n":"B","v":"2"}]`
                                                    CHANGING  data = lt_tab ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_tab ) ).
    cl_abap_unit_assert=>assert_equals( exp = `B`
                                        act = lt_tab[ 2 ]-n ).
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = lt_tab[ 2 ]-v ).

  ENDMETHOD.

  METHOD itab_filter_check_field.

    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>itab_filter_check_field( field       = `Hello World`
                                                                 search      = `world`
                                                                 ignore_case = abap_true ) ).
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>itab_filter_check_field( field       = `Hello World`
                                                                 search      = `world`
                                                                 ignore_case = abap_false ) ).

  ENDMETHOD.

  METHOD filter_get_data_by_multi.

    " the entry without a range and without a token is left out
    DATA(lt_filter) = zabaputil_cl_util_util_context=>filter_get_data_by_multi(
        VALUE #( ( name = `MATNR` )
                 ( name = `WERKS` t_range = VALUE #( ( sign = `I` option = `EQ` low = `1000` ) ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_filter ) ).
    cl_abap_unit_assert=>assert_equals( exp = `WERKS`
                                        act = lt_filter[ 1 ]-name ).

  ENDMETHOD.

  METHOD rtti_check_serializable.

    " the log class does not implement if_serializable_object
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>rtti_check_serializable( NEW zabaputil_cl_util_util_log( ) ) ).

  ENDMETHOD.

  METHOD rtti_typedescr_by_ref.

    " the description is the one of the string, not of the reference to it
    DATA lv_text TYPE string.

    cl_abap_unit_assert=>assert_equals(
        exp = cl_abap_typedescr=>typekind_string
        act = zabaputil_cl_util_util_context=>rtti_get_typedescr_by_data_ref( REF #( lv_text ) )->type_kind ).

  ENDMETHOD.

  METHOD rtti_create_sel_tab_type.

    " a table of N and V gets a third component for the selection flag
    DATA lt_tab TYPE zabaputil_cl_util_util_context=>ty_t_name_value.

    DATA(ls_type) = zabaputil_cl_util_util_context=>rtti_create_sel_tab_type( ir_tab        = REF #( lt_tab )
                                                                              add_sel_field = abap_true ).
    DATA(lo_line) = CAST cl_abap_structdescr( ls_type-tabledescr->get_table_line_type( ) ).
    DATA(lt_comp) = lo_line->get_components( ).

    cl_abap_unit_assert=>assert_false( ls_type-check_table_line ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_comp ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ZZSELKZ`
                                        act = lt_comp[ 3 ]-name ).

  ENDMETHOD.

  METHOD rtti_check_kind_dref.

    DATA lv_text TYPE string.

    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>rtti_check_type_kind_dref( REF #( lv_text ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_type_kind_dref( lv_text ) ).

  ENDMETHOD.

  METHOD rtti_check_boolean_descr.

    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>rtti_check_boolean_descr(
            cl_abap_typedescr=>describe_by_name( `ABAP_BOOL` ) ) ).
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>rtti_check_boolean_descr(
            cl_abap_typedescr=>describe_by_name( `STRING` ) ) ).

  ENDMETHOD.

  METHOD ui5_get_model_type.

    cl_abap_unit_assert=>assert_equals(
        exp = `DateType`
        act = zabaputil_cl_util_util_context=>ui5_get_model_type( cl_abap_typedescr=>typekind_date ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `CurrType`
        act = zabaputil_cl_util_util_context=>ui5_get_model_type( type_kind      = cl_abap_typedescr=>typekind_packed
                                                                  check_currency = abap_true ) ).

  ENDMETHOD.

  METHOD ui5_get_format_options.

    cl_abap_unit_assert=>assert_equals(
        exp = `{minFractionDigits: 2, maxFractionDigits: 2, groupingEnabled: true}`
        act = zabaputil_cl_util_util_context=>ui5_get_format_options( type_kind = cl_abap_typedescr=>typekind_packed
                                                                      decimals  = 2 ) ).

  ENDMETHOD.

  METHOD ui5_binding_by_kind.

    cl_abap_unit_assert=>assert_equals(
        exp = `{path: '/amount', type: 'IntType', formatOptions: {groupingEnabled: true}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_by_kind( path      = `/amount`
                                                                   type_kind = cl_abap_typedescr=>typekind_int ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `{path: '/day', type: 'DateType', formatOptions: {source: {pattern: 'yyyy-MM-dd'}}}`
        act = zabaputil_cl_util_util_context=>ui5_binding_by_kind( path      = `/day`
                                                                   type_kind = cl_abap_typedescr=>typekind_date ) ).

  ENDMETHOD.

  METHOD msg_get_by_msg.

    " the class comes back in upper case, the variable as it was given
    cl_abap_unit_assert=>assert_equals(
        exp = `ZMY_MSG`
        act = zabaputil_cl_util_util_context=>msg_get_by_msg( id = `zmy_msg` no = `007` v1 = `4711` )-id ).
    cl_abap_unit_assert=>assert_equals(
        exp = `4711`
        act = zabaputil_cl_util_util_context=>msg_get_by_msg( id = `zmy_msg` no = `007` v1 = `4711` )-v1 ).

  ENDMETHOD.

  METHOD x_raise.

    TRY.
        zabaputil_cl_util_util_context=>x_raise( `ORDER_NOT_FOUND` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
    ENDTRY.

    cl_abap_unit_assert=>assert_bound( lx ).
    cl_abap_unit_assert=>assert_equals( exp = `ORDER_NOT_FOUND`
                                        act = lx->get_text( ) ).

  ENDMETHOD.

  METHOD msg_get_text.

    " the text of an exception - the first message msg_get_t finds in it
    cl_abap_unit_assert=>assert_equals(
        exp = `Order 4711 not found`
        act = zabaputil_cl_util_util_context=>msg_get_text(
                  NEW zabaputil_cx_util_util_error( `Order 4711 not found` ) ) ).

  ENDMETHOD.

  METHOD msg_get_by_sy.

    DATA(lv_id) = `ZMY_MSG`.
    MESSAGE ID lv_id TYPE `W` NUMBER `007` WITH `4711` INTO DATA(lv_text) ##NEEDED.

    DATA(lt_msg) = zabaputil_cl_util_util_context=>msg_get_by_sy( ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_msg ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMY_MSG`
                                        act = lt_msg[ 1 ]-id ).
    cl_abap_unit_assert=>assert_equals( exp = `007`
                                        act = lt_msg[ 1 ]-no ).
    cl_abap_unit_assert=>assert_equals( exp = `W`
                                        act = lt_msg[ 1 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `4711`
                                        act = lt_msg[ 1 ]-v1 ).

  ENDMETHOD.

  METHOD msg_map.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_s_msg( type = `S` text = `Saved` )
        act = zabaputil_cl_util_util_context=>msg_map( name = `TEXT` val = `Saved` msg = VALUE #( type = `S` ) ) ).

  ENDMETHOD.

  METHOD bapi_msg_add_sy.

    " the message a function module left in sy-msg* becomes one error row
    DATA lt_return TYPE ty_t_ret.
    DATA(lv_id) = `ZMY_MSG`.
    MESSAGE ID lv_id TYPE `W` NUMBER `007` WITH `4711` INTO DATA(lv_text) ##NEEDED.

    zabaputil_cl_util_util_context=>bapi_msg_add_sy( EXPORTING iv_context = `BAPI_PO_CREATE1`
                                                     CHANGING  ct_bapiret = lt_return ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_return ) ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = lt_return[ 1 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMY_MSG`
                                        act = lt_return[ 1 ]-id ).
    cl_abap_unit_assert=>assert_equals( exp = `007`
                                        act = lt_return[ 1 ]-number ).
    cl_abap_unit_assert=>assert_equals( exp = `4711`
                                        act = lt_return[ 1 ]-message_v1 ).

  ENDMETHOD.

  METHOD cal_is_workday.

    " 8 January 2024 is a Monday, 6 January 2024 a Saturday
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>cal_is_workday( CONV d( `20240108` ) ) ).
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>cal_is_workday( CONV d( `20240106` ) ) ).

  ENDMETHOD.

  METHOD time_get_user_timezone.

    " which zone is the system's - a time zone key has six characters at most
    DATA(lv_zone) = zabaputil_cl_util_util_context=>time_get_user_timezone( ).

    cl_abap_unit_assert=>assert_true( xsdbool( strlen( lv_zone ) <= 6 ) ).

  ENDMETHOD.

  METHOD context_get_tenant.

    " the id alone is the id of the tenant structure - both empty off ABAP Cloud
    DATA(ls_tenant) = zabaputil_cl_util_util_context=>context_get_tenant_info( ).
    DATA(lv_tenant) = zabaputil_cl_util_util_context=>context_get_tenant( ).

    cl_abap_unit_assert=>assert_equals( exp = ls_tenant-id
                                        act = lv_tenant ).

  ENDMETHOD.

  METHOD context_get_sy.

    cl_abap_unit_assert=>assert_equals( exp = sy-uname
                                        act = zabaputil_cl_util_util_context=>context_get_sy( )-uname ).

  ENDMETHOD.

  METHOD context_get_user.

    cl_abap_unit_assert=>assert_equals( exp = sy-uname
                                        act = zabaputil_cl_util_util_context=>context_get_user_tech( ) ).
    cl_abap_unit_assert=>assert_equals( exp = sy-uname
                                        act = zabaputil_cl_util_util_context=>context_get_user_info( )-uname ).

  ENDMETHOD.

  METHOD param_get_user_default.

    " the plant of the user's parameters, empty when the user has none - a value has 40 characters at most
    DATA(lv_plant) = zabaputil_cl_util_util_context=>param_get_user_default( `WRK` ).

    cl_abap_unit_assert=>assert_true( xsdbool( strlen( lv_plant ) <= 40 ) ).

  ENDMETHOD.

  METHOD db_check_table_exists.

    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>db_check_table_exists( `zabaputil_t_91` ) ).
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>db_check_table_exists( `ZNO_SUCH_TABLE` ) ).

  ENDMETHOD.

  METHOD db_select_by_name.

    cl_abap_unit_assert=>assert_not_initial(
        zabaputil_cl_util_util_context=>db_select_by_name( tabname  = `ZABAPUTIL_T_91`
                                                           where    = `UNAME = 'DEVELOPER'`
                                                           max_rows = 10 ) ).

  ENDMETHOD.

  METHOD db_count_by_name.

    cl_abap_unit_assert=>assert_equals(
        exp = 0
        act = zabaputil_cl_util_util_context=>db_count_by_name( tabname = `ZABAPUTIL_T_91`
                                                                where   = `ID = 'NO_SUCH_ID'` ) ).

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_hunt_b DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_hunt_b.

CLASS ltcl_hunt_b DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    DATA mv_cloud  TYPE abap_bool.
    DATA mv_cached TYPE abap_bool.

    METHODS setup.
    METHODS teardown.

    METHODS jwt_exp_no_number        FOR TESTING.
    METHODS jwt_exp_before_1970      FOR TESTING.
    METHODS jwt_exp_number_forms     FOR TESTING.
    METHODS jwt_without_exp          FOR TESTING.
    METHODS tvarvc_range_on_cloud    FOR TESTING.
    METHODS search_help_unknown      FOR TESTING.
    METHODS dtel_docu_no_name        FOR TESTING.
    METHODS value_table_unknown      FOR TESTING.
    METHODS value_table_of_type      FOR TESTING.
    METHODS ref_field_of_ddic_row    FOR TESTING.
    METHODS method_param_unknown     FOR TESTING.
    METHODS dfies_of_class_type      FOR TESTING.
    METHODS dfies_of_class_type_cl   FOR TESTING.

    "! an unsigned token (algorithm none) with this payload
    METHODS token
      IMPORTING
        payload       TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.

CLASS ltcl_hunt_b IMPLEMENTATION.

  METHOD setup.

    mv_cloud  = zabaputil_cl_util_util_context=>gv_check_cloud.
    mv_cached = zabaputil_cl_util_util_context=>gv_check_cloud_cached.

  ENDMETHOD.

  METHOD teardown.

    zabaputil_cl_util_util_context=>gv_check_cloud        = mv_cloud.
    zabaputil_cl_util_util_context=>gv_check_cloud_cached = mv_cached.

  ENDMETHOD.

  METHOD token.

    " eyJhbGciOiJub25lIn0 is the header {"alg":"none"}
    result = |eyJhbGciOiJub25lIn0.{ zabaputil_cl_util_util_context=>conv_encode_x_base64url(
                 zabaputil_cl_util_util_context=>conv_get_xstring_by_string( payload ) ) }.|.

  ENDMETHOD.

  METHOD jwt_exp_no_number.

    " an exp that could not be read as a number was taken for no exp:
    " the token never expired
    cl_abap_unit_assert=>assert_equals(
        exp = abap_true
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":"2020-01-01T00:00:00Z"}` ) )-expired ).
    cl_abap_unit_assert=>assert_equals(
        exp = abap_true
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":"never"}` ) )-expired ).
    cl_abap_unit_assert=>assert_equals(
        exp = abap_true
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":null}` ) )-expired ).
    cl_abap_unit_assert=>assert_equals(
        exp = abap_true
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":true}` ) )-expired ).
    cl_abap_unit_assert=>assert_equals(
        exp = abap_true
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":""}` ) )-expired ).
    cl_abap_unit_assert=>assert_equals(
        exp = abap_true
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":{"at":99999999999}}` ) )-expired ).

  ENDMETHOD.

  METHOD jwt_exp_before_1970.

    " 0 and a negative number are points in time long reached - they
    " read as no exp
    cl_abap_unit_assert=>assert_equals(
        exp = abap_true
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":0}` ) )-expired ).
    cl_abap_unit_assert=>assert_equals(
        exp = abap_true
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":-5}` ) )-expired ).

  ENDMETHOD.

  METHOD jwt_exp_number_forms.

    cl_abap_unit_assert=>assert_equals(
        exp = abap_true
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":1}` ) )-expired ).
    cl_abap_unit_assert=>assert_equals(
        exp = abap_false
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":99999999999}` ) )-expired ).
    " digits as a text are read as the number, as before
    cl_abap_unit_assert=>assert_equals(
        exp = abap_false
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":"99999999999"}` ) )-expired ).
    " a NumericDate may carry a fraction
    cl_abap_unit_assert=>assert_equals(
        exp = abap_false
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":99999999999.5}` ) )-expired ).
    cl_abap_unit_assert=>assert_equals(
        exp = abap_true
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"exp":1.5}` ) )-expired ).

  ENDMETHOD.

  METHOD jwt_without_exp.

    " nothing to read: not expired, as documented
    cl_abap_unit_assert=>assert_equals(
        exp = abap_false
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `{"sub":"a"}` ) )-expired ).
    " the payload of another signed message need not be JSON
    cl_abap_unit_assert=>assert_equals(
        exp = abap_false
        act = zabaputil_cl_util_util_context=>jwt_decode( token( `hello` ) )-expired ).

  ENDMETHOD.

  METHOD tvarvc_range_on_cloud.

    " the range read raised under the name of param_get_tvarvc
    zabaputil_cl_util_util_context=>gv_check_cloud        = abap_true.
    zabaputil_cl_util_util_context=>gv_check_cloud_cached = abap_true.
    TRY.
        zabaputil_cl_util_util_context=>param_get_tvarvc_range( `ZABAPUTIL_NO_SUCH_VARIABLE` ).
        cl_abap_unit_assert=>fail( `param_get_tvarvc_range did not raise on ABAP Cloud` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_range).
        cl_abap_unit_assert=>assert_equals( exp = `param_get_tvarvc_range: not available on ABAP Cloud`
                                            act = lx_range->get_text( ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>param_get_tvarvc( `ZABAPUTIL_NO_SUCH_VARIABLE` ).
        cl_abap_unit_assert=>fail( `param_get_tvarvc did not raise on ABAP Cloud` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_value).
        cl_abap_unit_assert=>assert_equals( exp = `param_get_tvarvc: not available on ABAP Cloud`
                                            act = lx_value->get_text( ) ).
    ENDTRY.
    " also for an initial name: not available is said before anything else
    TRY.
        zabaputil_cl_util_util_context=>param_get_tvarvc_range( `` ).
        cl_abap_unit_assert=>fail( `param_get_tvarvc_range did not raise for an initial name` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_initial).
        cl_abap_unit_assert=>assert_equals( exp = `param_get_tvarvc_range: not available on ABAP Cloud`
                                            act = lx_initial->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD search_help_unknown.

    " never raises: no name and a search help that cannot be read are
    " an unbound result
    cl_abap_unit_assert=>assert_not_bound(
        zabaputil_cl_util_util_context=>search_help_select( VALUE #( ) ) ).
    cl_abap_unit_assert=>assert_not_bound(
        zabaputil_cl_util_util_context=>search_help_select( VALUE #( name  = `ZABAPUTIL_NO_HELP_42`
                                                                     field = `NONE` ) ) ).

  ENDMETHOD.

  METHOD dtel_docu_no_name.

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>dtel_docu_read( `` ) ).

  ENDMETHOD.

  METHOD value_table_unknown.

    " never raises: a table that is not there is a read that fails -
    " describe_by_name ended the program for it (TYPE_NOT_FOUND)
    cl_abap_unit_assert=>assert_not_bound(
        zabaputil_cl_util_util_context=>value_table_select( VALUE #( table  = `ZABAPUTIL_NO_TABLE_42`
                                                                     field  = `ID`
                                                                     fields = VALUE #( ( `ID` ) ) ) ) ).
    cl_abap_unit_assert=>assert_not_bound(
        zabaputil_cl_util_util_context=>value_table_select( VALUE #( ) ) ).

  ENDMETHOD.

  METHOD value_table_of_type.

    DATA lv_land TYPE land1.

    " never raises - with a value table its key field is named as well
    DATA(ls_table) = zabaputil_cl_util_util_context=>rtti_get_value_table(
                         cl_abap_typedescr=>describe_by_data( lv_land ) ).
    IF ls_table-table IS NOT INITIAL.
      cl_abap_unit_assert=>assert_not_initial( ls_table-field ).
    ELSE.
      cl_abap_unit_assert=>assert_initial( ls_table ).
    ENDIF.

  ENDMETHOD.

  METHOD ref_field_of_ddic_row.

    DATA ls_row TYPE zabaputil_t_91.

    " a DDIC structure: the field list is read - no amount, no quantity
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_ref_field( struc = ls_row
                                                                                             comp  = `uname` ) ).

  ENDMETHOD.

  METHOD method_param_unknown.

    " a parameter the method does not have ended the program
    " (PARAMETER_NOT_FOUND) - no caller could wrap it
    TRY.
        zabaputil_cl_util_util_context=>sys_method_param( type_name = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT`
                                                          method    = `c_trim`
                                                          parameter = `no_such` ).
        cl_abap_unit_assert=>fail( `a parameter that is not there was described` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals( exp = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT=>C_TRIM has no parameter NO_SUCH`
                                            act = lx->get_text( ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>sys_method_param( type_name = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT`
                                                          method    = `NO_SUCH_METHOD`
                                                          parameter = `VAL` ).
        cl_abap_unit_assert=>fail( `a method that is not there was described` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    " the parameter that is there, typed and filled
    DATA(lr_value) = zabaputil_cl_util_util_context=>sys_method_param( type_name = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT`
                                                                       method    = `c_trim`
                                                                       parameter = `result`
                                                                       value     = `abc` ).
    FIELD-SYMBOLS <value> TYPE any.
    ASSIGN lr_value->* TO <value>.
    cl_abap_unit_assert=>assert_equals( exp = `abc`
                                        act = <value> ).

  ENDMETHOD.

  METHOD dfies_of_class_type.

    " never raises on Standard ABAP: a structure type of a class has no
    " DDIC field list - asking for it ended the program (NO_DDIC_TYPE)
    IF zabaputil_cl_util_util_context=>check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>rtti_get_t_dfies_by_table_name(
            `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT=>TY_S_NAME_VALUE` ) ).

  ENDMETHOD.

  METHOD dfies_of_class_type_cl.

    " ABAP Cloud: the components by their names, none of them a key
    zabaputil_cl_util_util_context=>gv_check_cloud        = abap_true.
    zabaputil_cl_util_util_context=>gv_check_cloud_cached = abap_true.
    DATA(lt_dfies) = zabaputil_cl_util_util_context=>rtti_get_t_dfies_by_table_name(
                         `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT=>TY_S_NAME_VALUE` ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_dfies ) ).
    cl_abap_unit_assert=>assert_equals( exp = `N`
                                        act = CONV string( lt_dfies[ 1 ]-fieldname ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = lt_dfies[ 1 ]-keyflag ).

  ENDMETHOD.

ENDCLASS.

" ================================================================
" Hunt a: errors of the runtime no caller can catch or expects -
" classic exceptions of functional calls, an ignored return code of
" CONVERT, an unbound reference, a failing cast. For the wrappers of
" SAP objects the transpiled runtime does not have, what runs
" everywhere is the guard in front of the SAP call.
" ================================================================
CLASS ltcl_hunt_a DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_hunt_a.

CLASS ltcl_hunt_a DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    DATA mv_cloud  TYPE abap_bool.
    DATA mv_cached TYPE abap_bool.

    METHODS setup.
    METHODS teardown.

    METHODS value_table_unknown_table  FOR TESTING.
    METHODS value_table_unbound_descr  FOR TESTING.
    METHODS search_help_without_name   FOR TESTING.
    METHODS method_param_unknown       FOR TESTING.
    METHODS method_param_known         FOR TESTING.
    METHODS t_comp_elementary_only     FOR TESTING.
    METHODS aws_valid_timestamp        FOR TESTING.
    METHODS bal_filter_invalid_date    FOR TESTING.
    METHODS docu_read_without_name     FOR TESTING.
    METHODS where_by_dfies_unbound_row FOR TESTING.
    METHODS tr_add_unbound_rows        FOR TESTING.
    METHODS tr_add_sorted_rows         FOR TESTING.
    METHODS csv_table_of_tables        FOR TESTING.
    METHODS regex_still_matches        FOR TESTING.
    METHODS search_help_read_on_cloud  FOR TESTING.
    METHODS search_help_read_no_table  FOR TESTING.
    METHODS dfies_of_table_still_read  FOR TESTING.
    METHODS nodes_invalid_length       FOR TESTING.

    "! the methods run as on ABAP Cloud (abap_true) or as on Standard
    "! ABAP until teardown
    METHODS as_cloud
      IMPORTING
        val TYPE abap_bool.

ENDCLASS.

CLASS ltcl_hunt_a IMPLEMENTATION.

  METHOD setup.

    mv_cloud  = zabaputil_cl_util_util_context=>gv_check_cloud.
    mv_cached = zabaputil_cl_util_util_context=>gv_check_cloud_cached.

  ENDMETHOD.

  METHOD teardown.

    zabaputil_cl_util_util_context=>gv_check_cloud        = mv_cloud.
    zabaputil_cl_util_util_context=>gv_check_cloud_cached = mv_cached.

  ENDMETHOD.

  METHOD as_cloud.

    zabaputil_cl_util_util_context=>gv_check_cloud        = val.
    zabaputil_cl_util_util_context=>gv_check_cloud_cached = abap_true.

  ENDMETHOD.

  METHOD value_table_unknown_table.

    " a table the system does not have was the classic exception
    " TYPE_NOT_FOUND of a functional call - a short dump, not the unbound
    " result the method promises
    cl_abap_unit_assert=>assert_not_bound(
        zabaputil_cl_util_util_context=>value_table_select( VALUE #( table  = `ZABAPUTIL_NO_SUCH_TABLE`
                                                                     field  = `ID`
                                                                     fields = VALUE #( ( `ID` ) ) ) ) ).
    cl_abap_unit_assert=>assert_not_bound(
        zabaputil_cl_util_util_context=>value_table_select( VALUE #( ) ) ).

  ENDMETHOD.

  METHOD value_table_unbound_descr.

    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    DATA lv_text  TYPE string.

    " the guards in front of the DDIC: no descriptor and no DDIC type have
    " no value table
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_value_table( lo_descr ) ).
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>rtti_get_value_table( cl_abap_typedescr=>describe_by_data( lv_text ) ) ).

  ENDMETHOD.

  METHOD search_help_without_name.

    " the guard in front of the F4IF_ modules: no name, no hit list
    cl_abap_unit_assert=>assert_not_bound(
        zabaputil_cl_util_util_context=>search_help_select( VALUE #( field = `ID` ) ) ).

  ENDMETHOD.

  METHOD method_param_unknown.

    " PARAMETER_NOT_FOUND and METHOD_NOT_FOUND were classic exceptions of a
    " functional call
    TRY.
        zabaputil_cl_util_util_context=>sys_method_param( type_name = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT`
                                                          method    = `C_TRIM`
                                                          parameter = `NO_SUCH_PARAMETER` ).
        cl_abap_unit_assert=>fail( `a parameter the method does not have was described` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_parameter).
        cl_abap_unit_assert=>assert_char_cp( exp = `*has no parameter NO_SUCH_PARAMETER`
                                             act = lx_parameter->get_text( ) ).
    ENDTRY.

    TRY.
        zabaputil_cl_util_util_context=>sys_method_param( type_name = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT`
                                                          method    = `NO_SUCH_METHOD`
                                                          parameter = `VAL` ).
        cl_abap_unit_assert=>fail( `a method the class does not have was described` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_method).
        cl_abap_unit_assert=>assert_char_cp( exp = `*NO_SUCH_METHOD has no parameter VAL`
                                             act = lx_method->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD method_param_known.

    FIELD-SYMBOLS <value> TYPE any.

    DATA(lr_value) = zabaputil_cl_util_util_context=>sys_method_param(
                         type_name = `ZABAPUTIL_CL_UTIL_UTIL_CONTEXT`
                         method    = `UUID_CONV_C32_TO_C36`
                         parameter = `RESULT`
                         value     = `a text` ).
    cl_abap_unit_assert=>assert_bound( lr_value ).
    ASSIGN lr_value->* TO <value>.
    cl_abap_unit_assert=>assert_equals( exp = `a text`
                                        act = <value> ).

  ENDMETHOD.

  METHOD t_comp_elementary_only.

    TYPES:
      BEGIN OF ty_s_row,
        id     TYPE i,
        name   TYPE string,
        t_text TYPE string_table,
        amount TYPE p LENGTH 8 DECIMALS 2,
      END OF ty_s_row.
    DATA lt_row TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.

    DATA(lt_comp) = zabaputil_cl_util_util_context=>rtti_get_t_comp( lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_comp ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ID`
                                        act = lt_comp[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `AMOUNT`
                                        act = lt_comp[ 3 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lt_comp[ 3 ]-decimals ).

  ENDMETHOD.

  METHOD aws_valid_timestamp.

    " the return code of the conversion is read now (12: no valid time
    " stamp, which was signed as 00000000T000000Z) - a valid one is signed
    " as before. The transpiled runtime cannot convert an invalid one at all
    DATA(lt_header) = zabaputil_cl_util_util_context=>http_sign_aws_v4(
                          url        = `https://iam.amazonaws.com/`
                          region     = `us-east-1`
                          service    = `iam`
                          access_key = `AKIDEXAMPLE`
                          secret_key = `wJalrXUtnFEMI/K7MDENG+bPxRfiCYEXAMPLEKEY`
                          timestamp  = CONV timestamp( `20240315101500` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20240315T101500Z`
                                        act = VALUE #( lt_header[ n = `x-amz-date` ]-v OPTIONAL ) ).

  ENDMETHOD.

  METHOD bal_filter_invalid_date.

    " 30 February: the conversion left the time stamp as it was - an
    " initial start, so the search of ABAP Cloud took every log up to
    " date_to, or an end equal to the start and no log at all
    DATA(lv_invalid) = `20240230`.
    TRY.
        zabaputil_cl_util_util_context=>bal_cloud_build_filter( object    = `ZABAPUTIL`
                                                                subobject = ``
                                                                id        = ``
                                                                date_from = CONV d( lv_invalid ) ).
        cl_abap_unit_assert=>fail( `a filter was built from a date that is none` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_from).
        cl_abap_unit_assert=>assert_equals( exp = `Application log: date_from 20240230 is no valid date`
                                            act = lx_from->get_text( ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>bal_cloud_build_filter( object    = `ZABAPUTIL`
                                                                subobject = ``
                                                                id        = ``
                                                                date_to   = CONV d( lv_invalid ) ).
        cl_abap_unit_assert=>fail( `a filter was built from a date that is none` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_to).
        cl_abap_unit_assert=>assert_equals( exp = `Application log: date_to 20240230 is no valid date`
                                            act = lx_to->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD docu_read_without_name.

    " the guard in front of DOCU_GET: no data element, no documentation
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>dtel_docu_read( `` ) ).

  ENDMETHOD.

  METHOD where_by_dfies_unbound_row.

    DATA lr_row TYPE REF TO data.

    " no row: reading a component of the unassigned symbol was a short dump
    cl_abap_unit_assert=>assert_equals(
        exp = ``
        act = zabaputil_cl_util_util_context=>tab_get_where_by_dfies(
                  mv_check_tab_field = `F`
                  ms_data_row        = lr_row
                  it_dfies           = VALUE #( ( fieldname = `F` ) ) ) ).

  ENDMETHOD.

  METHOD tr_add_unbound_rows.

    DATA lr_rows TYPE REF TO data.

    as_cloud( abap_false ).
    TRY.
        zabaputil_cl_util_util_context=>bus_tr_add( ir_data      = lr_rows
                                                    iv_tabname   = `ZABAPUTIL_T_91`
                                                    is_transport = VALUE #( task = `ZABAPUTIL_NO_TASK` ) ).
        cl_abap_unit_assert=>fail( `no rows were recorded and nothing was said` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals( exp = `bus_tr_add: ir_data is no reference to a standard table`
                                            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD tr_add_sorted_rows.

    DATA lt_row TYPE SORTED TABLE OF zabaputil_cl_util_util_context=>ty_s_name_value WITH NON-UNIQUE KEY n.

    as_cloud( abap_false ).
    TRY.
        zabaputil_cl_util_util_context=>bus_tr_add( ir_data      = REF #( lt_row )
                                                    iv_tabname   = `ZABAPUTIL_T_91`
                                                    is_transport = VALUE #( task = `ZABAPUTIL_NO_TASK` ) ).
        cl_abap_unit_assert=>fail( `a sorted table was taken for a standard table` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals( exp = `bus_tr_add: ir_data is no reference to a standard table`
                                            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD csv_table_of_tables.

    DATA lt_nested TYPE STANDARD TABLE OF string_table WITH EMPTY KEY.

    " a line that is a table has no cells - the cast to a structure
    " descriptor was CX_SY_MOVE_CAST_ERROR
    INSERT VALUE #( ( `a` ) ) INTO TABLE lt_nested.
    TRY.
        DATA(lv_csv) = zabaputil_cl_util_util_context=>itab_get_csv_by_itab( lt_nested ).
        cl_abap_unit_assert=>fail( |a table of tables was written as { lv_csv }| ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_char_cp( exp = `*a table of tables or references has no cells`
                                             act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD regex_still_matches.

    " the calls of the matcher are wrapped now: what matched before still does
    cl_abap_unit_assert=>assert_equals(
        exp = abap_true
        act = zabaputil_cl_util_util_context=>regex_match( val   = `2024-03-15`
                                                           regex = `[0-9]{4}-[0-9]{2}-[0-9]{2}` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = abap_false
        act = zabaputil_cl_util_util_context=>regex_match( val   = `on 2024-03-15`
                                                           regex = `[0-9]{4}-[0-9]{2}-[0-9]{2}` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `12` ) ( `345` ) )
        act = zabaputil_cl_util_util_context=>regex_find_all( val   = `a12b345c`
                                                              regex = `[0-9]+` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `a#b#c`
        act = zabaputil_cl_util_util_context=>regex_replace_all( val     = `a12b345c`
                                                                 regex   = `[0-9]+`
                                                                 new_val = `#` ) ).

  ENDMETHOD.

  METHOD search_help_read_on_cloud.

    DATA ls_shlp   TYPE zabaputil_cl_util_util_context=>ty_shlp_descr.
    DATA lv_fname  TYPE string VALUE `CARRID`.
    DATA lv_table  TYPE string VALUE `SFLIGHT`.
    DATA lr_data   TYPE REF TO data.
    DATA lt_desc   TYPE zabaputil_cl_util_util_context=>ty_t_dfies_2.
    DATA lv_field  TYPE string.
    DATA lr_hits   TYPE REF TO data.
    DATA lr_row    TYPE REF TO data.

    " SHLP_DESCR is not there on ABAP Cloud: the CREATE DATA left as an
    " exception of the runtime
    as_cloud( abap_true ).
    TRY.
        zabaputil_cl_util_util_context=>bus_search_help_read( CHANGING ms_shlp        = ls_shlp
                                                                       mv_fname       = lv_fname
                                                                       mv_table       = lv_table
                                                                       mr_data        = lr_data
                                                                       mt_result_desc = lt_desc
                                                                       mv_shlpfield   = lv_field
                                                                       mt_data        = lr_hits
                                                                       ms_data_row    = lr_row ).
        cl_abap_unit_assert=>fail( `a search help was read on ABAP Cloud` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals( exp = `bus_search_help_read: not available on ABAP Cloud`
                                            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD search_help_read_no_table.

    DATA ls_shlp   TYPE zabaputil_cl_util_util_context=>ty_shlp_descr.
    DATA lv_fname  TYPE string VALUE `CARRID`.
    DATA lv_table  TYPE string VALUE `SFLIGHT`.
    DATA lr_data   TYPE REF TO data.
    DATA lt_desc   TYPE zabaputil_cl_util_util_context=>ty_t_dfies_2.
    DATA lv_field  TYPE string.
    DATA lr_row    TYPE REF TO data.
    DATA lr_hits   TYPE REF TO data.
    DATA ls_hit    TYPE zabaputil_cl_util_util_context=>ty_s_name_value.

    " the hits are written through a field symbol of a standard table: a
    " reference to a structure was a type conflict of the ASSIGN
    lr_hits = REF #( ls_hit ).
    as_cloud( abap_false ).
    TRY.
        zabaputil_cl_util_util_context=>bus_search_help_read( CHANGING ms_shlp        = ls_shlp
                                                                       mv_fname       = lv_fname
                                                                       mv_table       = lv_table
                                                                       mr_data        = lr_data
                                                                       mt_result_desc = lt_desc
                                                                       mv_shlpfield   = lv_field
                                                                       mt_data        = lr_hits
                                                                       ms_data_row    = lr_row ).
        cl_abap_unit_assert=>fail( `hits were written into a structure` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals( exp = `bus_search_help_read: mt_data is no reference to a standard table`
                                            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD dfies_of_table_still_read.

    DATA lo_dfies TYPE REF TO cl_abap_typedescr.

    " the field list is asked for with EXCEPTIONS now (NO_DDIC_TYPE of a
    " structure that is no type of the dictionary was a classic exception
    " of a functional call) - a table is read as before. The transpiled
    " runtime asserts for a type that is none, so that call cannot run there
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = `DFIES`
                                         RECEIVING  p_descr_ref    = lo_dfies
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0 OR zabaputil_cl_util_util_context=>check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.
    DATA(lt_dfies) = zabaputil_cl_util_util_context=>rtti_get_t_dfies_by_table_name( `ZABAPUTIL_T_91` ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_dfies[ fieldname = `ID` ] ) ) ).

  ENDMETHOD.

  METHOD nodes_invalid_length.

    FIELD-SYMBOLS <data>  TYPE any.
    FIELD-SYMBOLS <field> TYPE any.

    " a packed number of 31 bytes does not exist (16 at most):
    " CX_PARAMETER_INVALID_RANGE left the method - a type that cannot be
    " created is a STRING
    DATA(lr_data) = zabaputil_cl_util_util_context=>rtti_create_data_by_nodes( VALUE #(
        ( id = 1 parent = 0 kind = `S` )
        ( id = 2 parent = 1 kind = `E` name = `AMOUNT` type = `P` length = 31 decimals = 2 )
        ( id = 3 parent = 1 kind = `E` name = `TEXT` type = `C` length = 10 ) ) ).
    cl_abap_unit_assert=>assert_bound( lr_data ).
    ASSIGN lr_data->* TO <data>.
    ASSIGN COMPONENT `AMOUNT` OF STRUCTURE <data> TO <field>.
    cl_abap_unit_assert=>assert_subrc( ).
    ASSIGN COMPONENT `TEXT` OF STRUCTURE <data> TO <field>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_typedescr=>typekind_char
                                        act = cl_abap_typedescr=>describe_by_data( <field> )->type_kind ).

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_hunt_d DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS email_second_at          FOR TESTING.
    METHODS email_line_break         FOR TESTING.
    METHODS date_one_letter_format   FOR TESTING.
    METHODS date_incomplete_format   FOR TESTING.
    METHODS number_short_initial_sep FOR TESTING.
    METHODS time_pm_with_dots        FOR TESTING.
    METHODS text_by_user_too_long    FOR TESTING.
    METHODS text_by_user_blanks      FOR TESTING.
    METHODS url_param_no_query       FOR TESTING.
    METHODS authority_url_in_query   FOR TESTING.
    METHODS random_int_wide_range    FOR TESTING.
    METHODS statistics_no_number     FOR TESTING.
    METHODS srtti_parse_no_type      FOR TESTING.

ENDCLASS.

CLASS ltcl_hunt_d IMPLEMENTATION.

  METHOD email_second_at.
    " a second @ at the very end: the split left nothing behind it, and
    " the address counted as one with exactly one @
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>check_is_email( `a@b.c@` ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>check_is_email( `a@@b.c` ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>check_is_email( `a@b.c` ) ).
  ENDMETHOD.

  METHOD email_line_break.
    " a line break is as little part of an address as a blank - behind the
    " address it is what a header injection needs
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>check_is_email( |a@b.c\n| ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>check_is_email( |a@b.c\r\nBcc: x@y.z| ) ).
    " blanks and tabs around the address are still ignored
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>check_is_email( | a@b.c\t| ) ).
  ENDMETHOD.

  METHOD date_one_letter_format.
    " a format with one letter for the day and the month: the parts were
    " joined as read, the date field held `202435  `
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20240305` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val    = `5.3.2024`
                                                                                                   format = `D.M.YYYY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20241215` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val    = `12/15/2024`
                                                                                                   format = `M/D/YYYY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `20240305` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val    = `532024`
                                                                                                   format = `DMYYYY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>check_is_date_valid( val    = `5.3.2024`
                                                                                                   format = `D.M.YYYY` ) ).
  ENDMETHOD.

  METHOD date_incomplete_format.
    " a format without a year of four digits, a month and a day gives no
    " date - it gave a field of fewer than eight digits (`240315  `), which
    " is neither a date nor initial
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `00000000` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val    = `15.03.24`
                                                                                                   format = `DD.MM.YY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `00000000` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val    = `150324`
                                                                                                   format = `DDMMYY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `00000000` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val    = `03/2024`
                                                                                                   format = `MM/YYYY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV d( `00000000` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_date( val    = `2024`
                                                                                                   format = `YYYY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>check_is_date_valid( val    = `15.03.24`
                                                                                                   format = `DD.MM.YY` ) ).
  ENDMETHOD.

  METHOD number_short_initial_sep.
    " an initial separator is a dot, as in conv_number_to_string: the dot
    " was replaced by nothing and 0.5 read `05`
    cl_abap_unit_assert=>assert_equals(
        exp = `0.5`
        act = zabaputil_cl_util_util_context=>conv_number_to_string_short( val         = CONV decfloat34( `0.5` )
                                                                           sep_decimal = ' ' ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `-12.25`
        act = zabaputil_cl_util_util_context=>conv_number_to_string_short( val         = CONV decfloat34( `-12.250` )
                                                                           sep_decimal = ' ' ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `0.5`
        act = zabaputil_cl_util_util_context=>conv_number_to_string( val         = CONV decfloat34( `0.5` )
                                                                     sep_decimal = ' ' ) ).
    " the default is unchanged
    cl_abap_unit_assert=>assert_equals(
        exp = `0,5`
        act = zabaputil_cl_util_util_context=>conv_number_to_string_short( CONV decfloat34( `0.5` ) ) ).
  ENDMETHOD.

  METHOD time_pm_with_dots.
    " `p.m.` is PM: with its dots it went unseen, the time was 10:30
    cl_abap_unit_assert=>assert_equals( exp = CONV t( `223000` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_time( `10:30 p.m.` ) ).
    cl_abap_unit_assert=>assert_equals( exp = CONV t( `001500` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_time( `12:15 A.M.` ) ).
    " a dot as the separator of the parts is still one
    cl_abap_unit_assert=>assert_equals( exp = CONV t( `223000` )
                                        act = zabaputil_cl_util_util_context=>conv_string_to_time( `10.30 pm` ) ).
  ENDMETHOD.

  METHOD text_by_user_too_long.
    " more digits than the packed number of the formatting has: the number
    " comes back as it is - it left as CX_SY_CONVERSION_OVERFLOW although
    " the method never raises
    cl_abap_unit_assert=>assert_equals(
        exp = `123456789012345678.123456789012345`
        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( `123456789012345678.123456789012345` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `12345678901234567890`
        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( val      = `12345678901234567890`
                                                                     decimals = 14 ) ).
  ENDMETHOD.

  METHOD text_by_user_blanks.
    " a string of blanks is an empty text, not the number 0
    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( `  ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabaputil_cl_util_util_context=>conv_get_text_by_user( '   ' ) ).
  ENDMETHOD.

  METHOD url_param_no_query.
    " a URL without a question mark has no parameters: it was read as a
    " bare query, one parameter named like the URL
    cl_abap_unit_assert=>assert_equals(
        exp = 0
        act = lines( zabaputil_cl_util_util_context=>url_param_get_tab( `http://host/path` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = 0
        act = lines( zabaputil_cl_util_util_context=>url_param_get_tab( `/sap/bc/app#/route` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `a=1`
        act = zabaputil_cl_util_util_context=>url_param_set( url   = `http://host/path`
                                                             name  = `a`
                                                             value = `1` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = ``
        act = zabaputil_cl_util_util_context=>url_param_get( val = `a`
                                                             url = `http://host/path/a=1` ) ).
    " a bare query is still one, a slash in a value does not make it a path
    cl_abap_unit_assert=>assert_equals(
        exp = `x/y`
        act = zabaputil_cl_util_util_context=>url_param_get( val = `b`
                                                             url = `a=1&b=x/y` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `http://host/path`
        act = zabaputil_cl_util_util_context=>url_param_get( val = `next`
                                                             url = `next=http://host/path` ) ).
  ENDMETHOD.

  METHOD authority_url_in_query.
    " a host with its path and no scheme: the `://` of a URL inside the
    " query was taken for the scheme, the authority was `other`
    cl_abap_unit_assert=>assert_equals(
        exp = `host`
        act = zabaputil_cl_util_util_context=>url_get_authority( `host/p?next=https://other` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `host:8080`
        act = zabaputil_cl_util_util_context=>url_get_authority( `Host:8080?next=https://other` ) ).
    " a scheme in front is still dropped
    cl_abap_unit_assert=>assert_equals(
        exp = `host`
        act = zabaputil_cl_util_util_context=>url_get_authority( `HTTPS://Host:443/p?next=http://other` ) ).
  ENDMETHOD.

  METHOD random_int_wide_range.
    " a range the generator of the class has to serve (2 ** 31 values and
    " more): one step of it gives 23 bits, so every number stayed within
    " the lowest 8388608 values above min. With all bits, 50 draws below
    " that bound have a chance of 256 ** -50
    DATA lv_max      TYPE i.
    DATA lv_positive TYPE abap_bool.

    DO 50 TIMES.
      DATA(lv_value) = zabaputil_cl_util_util_context=>random_int( min = 0
                                                                   max = 2147483647 ).
      cl_abap_unit_assert=>assert_true( xsdbool( lv_value >= 0 ) ).
      lv_max = nmax( val1 = lv_max
                     val2 = lv_value ).
      IF zabaputil_cl_util_util_context=>random_int( min = -2147483648
                                                     max = 2147483647 ) > 0.
        lv_positive = abap_true.
      ENDIF.
    ENDDO.

    cl_abap_unit_assert=>assert_true( xsdbool( lv_max > 8388608 ) ).
    cl_abap_unit_assert=>assert_true( lv_positive ).
  ENDMETHOD.

  METHOD statistics_no_number.
    " a line that is no number raises the error of the class, not the
    " conversion error of the runtime
    TRY.
        zabaputil_cl_util_util_context=>num_get_statistics( VALUE string_table( ( `1` ) ( `abc` ) ) ).
        cl_abap_unit_assert=>fail( `a line that is no number has to raise` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_error->get_text( ) CS `NUM_GET_STATISTICS: line 2` ) ).
    ENDTRY.
    " texts that hold numbers are added up
    cl_abap_unit_assert=>assert_equals(
        exp = CONV decfloat34( `4.5` )
        act = zabaputil_cl_util_util_context=>num_get_statistics( VALUE string_table( ( `1.5` ) ( `3` ) ) )-sum ).
  ENDMETHOD.

  METHOD srtti_parse_no_type.
    " a well-formed document without the type description: XML_PARSE_ERROR
    " as documented, not the runtime's error of a call on an initial
    " reference
    TRY.
        zabaputil_cl_util_util_context=>xml_srtti_parse_pair( iv_type = `<a/>`
                                                              iv_data = `<a/>` ).
        cl_abap_unit_assert=>fail( `a document without a type has to raise` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_error->get_text( ) CS `XML_PARSE_ERROR` ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>xml_srtti_parse( `<a/>` ).
        cl_abap_unit_assert=>fail( `a document without a type has to raise` ).
      CATCH zabaputil_cx_util_util_error INTO lx_error.
        cl_abap_unit_assert=>assert_true( xsdbool( lx_error->get_text( ) CS `XML_PARSE_ERROR` ) ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_hunt_e DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_row,
        name TYPE string,
        num  TYPE i,
        tags TYPE string_table,
        ref  TYPE REF TO data,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.

    METHODS sql_string_over_lines       FOR TESTING.
    METHODS sql_where_over_lines        FOR TESTING.
    METHODS sql_where_break_in_literal  FOR TESTING.
    METHODS sql_where_empty_in_list     FOR TESTING.
    METHODS sql_where_empty_parens      FOR TESTING.
    METHODS sql_where_option_initial    FOR TESTING.
    METHODS sql_where_option_unknown    FOR TESTING.
    METHODS range_check_lower_case      FOR TESTING.
    METHODS token_sign_lower_case       FOR TESTING.
    METHODS sql_like_inner_blanks       FOR TESTING.
    METHODS cal_last_day_december_9999  FOR TESTING.
    METHODS cal_add_months_year_9999    FOR TESTING.
    METHODS cal_add_months_off_calendar FOR TESTING.
    METHODS cal_periods_december_9999   FOR TESTING.
    METHODS cal_workdays_behind_9999    FOR TESTING.
    METHODS cal_workdays_before_0001    FOR TESTING.
    METHODS itab_count_by_table_field   FOR TESTING.
    METHODS itab_distinct_ref_field     FOR TESTING.
    METHODS itab_sum_by_table_field     FOR TESTING.
    METHODS itab_group_sum_table_field  FOR TESTING.
    METHODS itab_sort_by_table_field    FOR TESTING.
    METHODS itab_sort_by_name_in_blanks FOR TESTING.
    METHODS itab_filter_lower_name      FOR TESTING.
    METHODS itab_csv_table_of_refs      FOR TESTING.
    METHODS itab_paginate_empty_size_0  FOR TESTING.
    METHODS data_set_by_path_table      FOR TESTING.
    METHODS data_diff_new_no_structure  FOR TESTING.
    METHODS data_diff_old_is_table      FOR TESTING.
    METHODS data_diff_unlike_kinds      FOR TESTING.
    METHODS gs1_get_value_empty_ai      FOR TESTING.
    METHODS sel_tab_type_ref_to_struct  FOR TESTING.

    METHODS rows
      RETURNING
        VALUE(result) TYPE ty_t_row.

ENDCLASS.

CLASS ltcl_hunt_e IMPLEMENTATION.

  METHOD rows.

    result = VALUE #( ( name = `b` num = 2 tags = VALUE #( ( `x` ) ) )
                      ( name = `a` num = 1 )
                      ( name = `c` num = 3 ) ).

  ENDMETHOD.

  METHOD sql_string_over_lines.

    " the line break in front of FROM, WHERE and ORDER BY: the table was
    " not found and the call raised `text behind the literal`
    DATA(ls_sql) = zabaputil_cl_util_util_context=>filter_get_sql_by_sql_string(
                       |SELECT *\n  FROM t100\n  WHERE arbgb = 'X'\n  ORDER BY msgnr| ).

    cl_abap_unit_assert=>assert_equals( exp = `T100`
                                        act = ls_sql-tabname ).
    cl_abap_unit_assert=>assert_equals( exp = `arbgb = 'X'`
                                        act = ls_sql-where ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_sql-t_filter ) ).
    cl_abap_unit_assert=>assert_equals( exp = `X`
                                        act = ls_sql-t_filter[ 1 ]-t_range[ 1 ]-low ).

  ENDMETHOD.

  METHOD sql_where_over_lines.

    " AND at the start of a line, a tab in front of the value
    DATA(lt_filter) = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where(
                          |A = '1'\r\nAND B =\t'2'| ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_filter ) ).
    cl_abap_unit_assert=>assert_equals( exp = `B`
                                        act = lt_filter[ 2 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = lt_filter[ 2 ]-t_range[ 1 ]-low ).

  ENDMETHOD.

  METHOD sql_where_break_in_literal.

    " a line break inside the quotes is part of the value and stays
    DATA(lt_filter) = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( |A = 'x\ny'| ).

    cl_abap_unit_assert=>assert_equals( exp = |x\ny|
                                        act = lt_filter[ 1 ]-t_range[ 1 ]-low ).

  ENDMETHOD.

  METHOD sql_where_empty_in_list.

    " it came back as a filter on A without a range - no restriction
    TRY.
        zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `A IN ( )` ).
        cl_abap_unit_assert=>fail( `IN ( ) is no filter` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals( exp = `A IN ( ): IN without a list`
                                            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD sql_where_empty_parens.

    " it came back as a filter without a name
    TRY.
        zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `A = '1' AND ( )` ).
        cl_abap_unit_assert=>fail( `( ) is no condition` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals( exp = `A = '1' AND ( ): parentheses without a condition`
                                            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD sql_where_option_initial.

    " in variables: a literal that is no sign or option of a range is a
    " finding of the linter
    DATA(lv_none) = ``.
    DATA(lv_i) = `i`.
    DATA(lv_e) = `e`.
    DATA(lv_eq) = `eq`.

    " a row without an option and one with eq are EQ, e is an excluding
    " sign: all three fell out of the WHERE or were read as including
    cl_abap_unit_assert=>assert_equals(
        exp = `( ( A = '1' OR A = '2' ) AND A <> '3' )`
        act = zabaputil_cl_util_util_context=>filter_get_sql_where(
                  VALUE #( ( name    = `A`
                             t_range = VALUE #( ( sign = `I` option = lv_none low = `1` )
                                                ( sign = lv_i option = lv_eq low = `2` )
                                                ( sign = lv_e option = lv_eq low = `3` ) ) ) ) ) ).

  ENDMETHOD.

  METHOD sql_where_option_unknown.

    DATA(lv_unknown) = `XX`.

    " an option that is none is still left out, the row beside it is not
    cl_abap_unit_assert=>assert_equals(
        exp = `( A = '2' )`
        act = zabaputil_cl_util_util_context=>filter_get_sql_where(
                  VALUE #( ( name    = `A`
                             t_range = VALUE #( ( sign = `I` option = lv_unknown low = `1` )
                                                ( sign = `I` option = `EQ` low = `2` ) ) ) ) ) ).

  ENDMETHOD.

  METHOD range_check_lower_case.

    DATA lt_exclude TYPE zabaputil_cl_util_util_context=>ty_t_range.
    DATA lt_include TYPE zabaputil_cl_util_util_context=>ty_t_range.
    " in variables - see sql_where_option_initial
    DATA(lv_i) = `i`.
    DATA(lv_e) = `e`.
    DATA(lv_eq) = `eq`.
    DATA(lv_bt) = `bt`.

    " e/eq matched nothing and counted as an including row: the excluded
    " value was the only one that was in the range
    lt_exclude = VALUE #( ( sign = lv_e option = lv_eq low = `3` ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>range_check( val   = `3`
                                                                                           range = lt_exclude ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>range_check( val   = `4`
                                                                                           range = lt_exclude ) ).

    lt_include = VALUE #( ( sign = lv_i option = lv_bt low = `3` high = `5` ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = zabaputil_cl_util_util_context=>range_check( val   = `4`
                                                                                           range = lt_include ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = zabaputil_cl_util_util_context=>range_check( val   = `6`
                                                                                           range = lt_include ) ).

  ENDMETHOD.

  METHOD token_sign_lower_case.

    DATA lt_range TYPE zabaputil_cl_util_util_context=>ty_t_range.
    " in a variable - see sql_where_option_initial
    DATA(lv_e) = `e`.

    " the excluding row showed as the including token =3
    lt_range = VALUE #( ( sign = lv_e option = `EQ` low = `3` ) ).
    DATA(lt_token) = zabaputil_cl_util_util_context=>filter_get_token_t_by_range_t( lt_range ).

    cl_abap_unit_assert=>assert_equals( exp = `!(=3)`
                                        act = lt_token[ 1 ]-key ).

  ENDMETHOD.

  METHOD sql_like_inner_blanks.

    " the blanks around the pattern go, the two inside it stay - they were
    " made one and the value with two was not found
    cl_abap_unit_assert=>assert_equals( exp = `NAME LIKE 'a  b%' ESCAPE '#'`
                                        act = zabaputil_cl_util_util_context=>sql_like( column  = `name`
                                                                                        pattern = ` a  b* ` ) ).

  ENDMETHOD.

  METHOD cal_last_day_december_9999.

    " every day of the last month of the calendar answered 00000000
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( '99991231' )
        act = zabaputil_cl_util_util_context=>cal_get_last_day_of_month( '99991215' ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( '20241231' )
        act = zabaputil_cl_util_util_context=>cal_get_last_day_of_month( '20241201' ) ).

  ENDMETHOD.

  METHOD cal_add_months_year_9999.

    " 0 months returned 00000000 for the 31.12.9999, a month into December
    " 9999 too
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( '99991231' )
        act = zabaputil_cl_util_util_context=>cal_add_months( date   = '99991231'
                                                              months = 0 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( '99991231' )
        act = zabaputil_cl_util_util_context=>cal_add_months( date   = '99990131'
                                                              months = 11 ) ).

  ENDMETHOD.

  METHOD cal_add_months_off_calendar.

    " 10000031 and a day of the year 0000 are no dates: initial
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( '00000000' )
        act = zabaputil_cl_util_util_context=>cal_add_months( date   = '99991231'
                                                              months = 1 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( '00000000' )
        act = zabaputil_cl_util_util_context=>cal_add_months( date   = '00010115'
                                                              months = -1 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( '00010115' )
        act = zabaputil_cl_util_util_context=>cal_add_months( date   = '00010215'
                                                              months = -1 ) ).

  ENDMETHOD.

  METHOD cal_periods_december_9999.

    " the month of the date itself came back as 000000
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `999911` ) ( `999912` ) )
        act = zabaputil_cl_util_util_context=>cal_get_periods( date         = '99991231'
                                                               months       = 2
                                                               with_current = abap_true ) ).

  ENDMETHOD.

  METHOD cal_workdays_behind_9999.

    " the count went on from the 01.01.0001 and answered 00010103
    TRY.
        zabaputil_cl_util_util_context=>cal_add_workdays( date = '99991231'
                                                          days = 1 ).
        cl_abap_unit_assert=>fail( `there is no working day behind the 31.12.9999` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals(
            exp = `CAL_ADD_WORKDAYS: 1 working days from 99991231 leave the calendar`
            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD cal_workdays_before_0001.

    " the loop never ended
    TRY.
        zabaputil_cl_util_util_context=>cal_add_workdays( date = '00010101'
                                                          days = -1 ).
        cl_abap_unit_assert=>fail( `there is no working day before the 01.01.0001` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals(
            exp = `CAL_ADD_WORKDAYS: -1 working days from 00010101 leave the calendar`
            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD itab_count_by_table_field.

    " a table has no text: the string template ended the program
    TRY.
        zabaputil_cl_util_util_context=>itab_count_by( tab       = rows( )
                                                       fieldname = `tags` ).
        cl_abap_unit_assert=>fail( `a table column cannot be counted by` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals(
            exp = `ITAB_COUNT_BY: TAGS is a table, a reference or a deep structure`
            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD itab_distinct_ref_field.

    TRY.
        zabaputil_cl_util_util_context=>itab_distinct( tab       = rows( )
                                                       fieldname = `ref` ).
        cl_abap_unit_assert=>fail( `a reference has no value to list` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals(
            exp = `ITAB_DISTINCT: REF is a table, a reference or a deep structure`
            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD itab_sum_by_table_field.

    TRY.
        zabaputil_cl_util_util_context=>itab_sum_by( tab       = rows( )
                                                     fieldname = `tags` ).
        cl_abap_unit_assert=>fail( `a table column cannot be added up` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals(
            exp = `ITAB_SUM_BY: TAGS is a table, a reference or a structure`
            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD itab_group_sum_table_field.

    TRY.
        zabaputil_cl_util_util_context=>itab_group_sum_by( tab      = rows( )
                                                           group_by = `tags`
                                                           sum_by   = `num` ).
        cl_abap_unit_assert=>fail( `a table column forms no groups` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals(
            exp = `ITAB_GROUP_SUM_BY: TAGS or NUM is a table, a reference or a structure`
            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD itab_sort_by_table_field.

    " as for a field the rows do not have: the table stays as it is
    DATA(lt_row) = rows( ).

    zabaputil_cl_util_util_context=>itab_sort_by( EXPORTING fieldname = `tags`
                                                  CHANGING  tab       = lt_row ).

    cl_abap_unit_assert=>assert_equals( exp = `b`
                                        act = lt_row[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_row ) ).

  ENDMETHOD.

  METHOD itab_sort_by_name_in_blanks.

    " itab_sort_by_order takes ` num `, itab_sort_by left the table unsorted
    DATA(lt_row) = rows( ).

    zabaputil_cl_util_util_context=>itab_sort_by( EXPORTING fieldname = ` num `
                                                  CHANGING  tab       = lt_row ).

    cl_abap_unit_assert=>assert_equals( exp = `a`
                                        act = lt_row[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `c`
                                        act = lt_row[ 3 ]-name ).

  ENDMETHOD.

  METHOD itab_filter_lower_name.

    " the name as filter_get_multi_by_sql_where returns it for name = 'a'.
    " The transpiled runtime finds a component in any case, a system does
    " not - there this test is the proof
    DATA(lt_row) = rows( ).

    zabaputil_cl_util_util_context=>itab_filter_by_t_range(
      EXPORTING val = zabaputil_cl_util_util_context=>filter_get_multi_by_sql_where( `name = 'a'` )
      CHANGING  tab = lt_row ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_row ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lt_row[ 1 ]-num ).

  ENDMETHOD.

  METHOD itab_csv_table_of_refs.

    DATA lt_ref TYPE STANDARD TABLE OF REF TO data WITH EMPTY KEY.

    " CX_SY_MOVE_CAST_ERROR left the method
    INSERT INITIAL LINE INTO TABLE lt_ref.
    TRY.
        zabaputil_cl_util_util_context=>itab_get_csv_by_itab( lt_ref ).
        cl_abap_unit_assert=>fail( `a table of references has no cells` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals(
            exp = `ITAB_GET_CSV_BY_ITAB: a table of tables or references has no cells`
            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD itab_paginate_empty_size_0.

    DATA lt_row   TYPE ty_t_row.
    DATA lv_pages TYPE i.

    " an empty table has no page - with a page size of 0 it had one
    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab         = lt_row
                                                             page_size   = 0
                                                   IMPORTING total_pages = lv_pages ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = lv_pages ).

    lt_row = rows( ).
    zabaputil_cl_util_util_context=>itab_paginate( EXPORTING tab         = lt_row
                                                             page_size   = 0
                                                   IMPORTING total_pages = lv_pages ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lv_pages ).

  ENDMETHOD.

  METHOD data_set_by_path_table.

    DATA(ls_row) = VALUE ty_s_row( name = `a` ).

    " a text moved into a table ended the program
    TRY.
        zabaputil_cl_util_util_context=>data_set_by_path( EXPORTING path  = `tags`
                                                                    value = `x`
                                                          CHANGING  data  = ls_row ).
        cl_abap_unit_assert=>fail( `a table takes no text` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals(
            exp = `DATA_SET_BY_PATH: tags is a table, a reference or a deep structure`
            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD data_diff_new_no_structure.

    DATA(ls_row) = VALUE ty_s_row( name = `a` ).

    " no component of 5 could be read, and the empty result said that
    " nothing differs
    TRY.
        zabaputil_cl_util_util_context=>data_diff( old = ls_row
                                                   new = 5 ).
        cl_abap_unit_assert=>fail( `a structure and a number are not to be compared` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals( exp = `DATA_DIFF: old and new have to be structures`
                                            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD data_diff_old_is_table.

    DATA(lt_old) = rows( ).
    DATA(ls_new) = VALUE ty_s_row( name = `z` ).

    TRY.
        zabaputil_cl_util_util_context=>data_diff( old = lt_old
                                                   new = ls_new ).
        cl_abap_unit_assert=>fail( `a table and a structure are not to be compared` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals( exp = `DATA_DIFF: old and new have to be structures`
                                            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD data_diff_unlike_kinds.

    TYPES:
      BEGIN OF ty_s_new,
        name TYPE string,
        tags TYPE string,
      END OF ty_s_new.

    " TAGS is a table in old and a text in new: not comparable with an
    " operator, so they differ - the table has no text, the text has
    DATA(lt_diff) = zabaputil_cl_util_util_context=>data_diff( old = VALUE ty_s_row( name = `a` )
                                                               new = VALUE ty_s_new( name = `a` tags = `x` ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_t_field_diff( ( fieldname = `TAGS` new_value = `x` ) )
        act = lt_diff ).

  ENDMETHOD.

  METHOD gs1_get_value_empty_ai.

    DATA lt_gs1 TYPE zabaputil_cl_util_util_context=>ty_t_gs1.

    " every AI starts with an empty one: it answered A
    lt_gs1 = VALUE #( ( ai = `10` value = `A` ) ( ai = `3103` value = `000500` ) ).

    cl_abap_unit_assert=>assert_equals( exp = ``
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_get_value( t_gs1 = lt_gs1
                                                                                                     ai    = `` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `000500`
                                        act = zabaputil_cl_util_util_context=>barcode_gs1_get_value( t_gs1 = lt_gs1
                                                                                                     ai    = `310` ) ).

  ENDMETHOD.

  METHOD sel_tab_type_ref_to_struct.

    DATA(ls_row) = VALUE ty_s_row( name = `a` ).

    " the ASSIGN to a table-typed field symbol ended the program
    TRY.
        zabaputil_cl_util_util_context=>rtti_create_sel_tab_type( REF #( ls_row ) ).
        cl_abap_unit_assert=>fail( `a reference to a structure is no table reference` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals(
            exp = `RTTI_CREATE_SEL_TAB_TYPE: the reference points to no internal table`
            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.

"! texts: extract, pairs, words, templates, range rows from text
CLASS ltcl_text_ext DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS range_by_text            FOR TESTING.
    METHODS extract_between          FOR TESTING.
    METHODS extract_between_open     FOR TESTING.
    METHODS extract_all_between      FOR TESTING.
    METHODS split_pairs              FOR TESTING.
    METHODS split_pairs_value_sep    FOR TESTING.
    METHODS words                    FOR TESTING.
    METHODS title_case               FOR TESTING.
    METHODS template_render          FOR TESTING.
    METHODS template_missing         FOR TESTING.
    METHODS template_partial         FOR TESTING.

ENDCLASS.

CLASS ltcl_text_ext IMPLEMENTATION.

  METHOD range_by_text.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_t_range( ( sign = `I` option = `EQ` low = `A` )
                                                              ( sign = `I` option = `BT` low = `1` high = `5` )
                                                              ( sign = `E` option = `CP` low = `X*` ) )
        act = zabaputil_cl_util_util_context=>range_get_by_text( `A; I,BT,1,5 ;e,cp,X*;;` ) ).

  ENDMETHOD.

  METHOD extract_between.

    cl_abap_unit_assert=>assert_equals(
        exp = `bold`
        act = zabaputil_cl_util_util_context=>c_extract_between( val   = `a <b>bold</b> text`
                                                                 left  = `<b>`
                                                                 right = `</b>` ) ).
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>c_extract_between( val   = `a <b>bold</b> text`
                                                           left  = `<i>`
                                                           right = `</i>` ) ).

  ENDMETHOD.

  METHOD extract_between_open.

    " an empty left reads from the start, an empty right to the end
    cl_abap_unit_assert=>assert_equals(
        exp = `key`
        act = zabaputil_cl_util_util_context=>c_extract_between( val   = `key=value`
                                                                 left  = ``
                                                                 right = `=` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `value`
        act = zabaputil_cl_util_util_context=>c_extract_between( val   = `key=value`
                                                                 left  = `=`
                                                                 right = `` ) ).

  ENDMETHOD.

  METHOD extract_all_between.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `a` ) ( `` ) ( `c` ) )
        act = zabaputil_cl_util_util_context=>c_extract_all_between( val   = `[a] x [] [c] [d`
                                                                     left  = `[`
                                                                     right = `]` ) ).
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>c_extract_all_between( val   = `[a]`
                                                               left  = ``
                                                               right = `]` ) ).

  ENDMETHOD.

  METHOD split_pairs.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_t_name_value( ( n = `COLOR` v = `RED` )
                                                                   ( n = `SIZE` v = `L` )
                                                                   ( n = `FLAG` ) )
        act = zabaputil_cl_util_util_context=>c_split_pairs( `COLOR=RED; SIZE = L;;FLAG` ) ).

  ENDMETHOD.

  METHOD split_pairs_value_sep.

    " the first separator divides, the next one is part of the value
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_t_name_value( ( n = `url` v = `a=b` ) ( n = `x` v = `1` ) )
        act = zabaputil_cl_util_util_context=>c_split_pairs( val       = `url:a=b&x:1`
                                                             sep       = `&`
                                                             sep_value = `:` ) ).

  ENDMETHOD.

  METHOD words.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `http` ) ( `request` ) ( `id` ) )
        act = zabaputil_cl_util_util_context=>c_get_words( `HTTPRequestId` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>c_get_words( ` - _ ` ) ).

  ENDMETHOD.

  METHOD title_case.

    cl_abap_unit_assert=>assert_equals(
        exp = `Sales Order Item`
        act = zabaputil_cl_util_util_context=>c_to_title_case( `salesOrderItem` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `Order Item`
        act = zabaputil_cl_util_util_context=>c_to_title_case( `ORDER_ITEM` ) ).

  ENDMETHOD.

  METHOD template_render.

    cl_abap_unit_assert=>assert_equals(
        exp = `Dear Smith & Sons, {order} 4711 ships`
        act = zabaputil_cl_util_util_context=>text_template_render(
                  template = `Dear {customer}, {{order}} { Order_ID } ships`
                  t_value  = VALUE #( ( n = `customer` v = `Smith & Sons` )
                                      ( n = `ORDER_ID` v = `4711` ) ) ) ).

  ENDMETHOD.

  METHOD template_missing.

    TRY.
        zabaputil_cl_util_util_context=>text_template_render( template = `{a} {b} {a} {c}`
                                                              t_value  = VALUE #( ( n = `c` v = `1` ) ) ).
        cl_abap_unit_assert=>fail( `placeholders without a value` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_equals( exp = `TEXT_TEMPLATE_RENDER: no value for a, b`
                                            act = lx->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD template_partial.

    cl_abap_unit_assert=>assert_equals(
        exp = `1 {b} {`
        act = zabaputil_cl_util_util_context=>text_template_render( template = `{a} {b} {`
                                                                    t_value  = VALUE #( ( n = `a` v = `1` ) )
                                                                    partial  = abap_true ) ).

  ENDMETHOD.

ENDCLASS.

"! bytes: hex, constant-time comparison, CRC-32, GZIP files, UUID bytes
CLASS ltcl_bytes_ext DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS hex_to_bytes              FOR TESTING.
    METHODS hex_rejects               FOR TESTING.
    METHODS bytes_to_hex              FOR TESTING.
    METHODS equals                    FOR TESTING.
    METHODS crc32                     FOR TESTING.
    METHODS gzip_roundtrip            FOR TESTING.
    METHODS gzip_with_file_name       FOR TESTING.
    METHODS gzip_rejects              FOR TESTING.
    METHODS uuid_x16                  FOR TESTING.
    METHODS uuid_x16_rejects          FOR TESTING.

ENDCLASS.

CLASS ltcl_bytes_ext IMPLEMENTATION.

  METHOD hex_to_bytes.

    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `48656C6C6F` )
        act = zabaputil_cl_util_util_context=>conv_get_xstring_by_hex( `48656c6c6f` ) ).

  ENDMETHOD.

  METHOD hex_rejects.

    DATA lt_bad TYPE string_table.

    lt_bad = VALUE #( ( `ABC` ) ( `XY` ) ( `12 34` ) ).
    LOOP AT lt_bad INTO DATA(lv_bad).
      TRY.
          zabaputil_cl_util_util_context=>conv_get_xstring_by_hex( lv_bad ).
          cl_abap_unit_assert=>fail( |{ lv_bad } was read as bytes| ).
        CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD bytes_to_hex.

    cl_abap_unit_assert=>assert_equals(
        exp = `00FF7A`
        act = zabaputil_cl_util_util_context=>conv_get_hex_by_xstring( CONV xstring( `00FF7A` ) ) ).

  ENDMETHOD.

  METHOD equals.

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>hash_equals( a = `abc`
                                                                                   b = `abc` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>hash_equals( a = `abc`
                                                                                    b = `abd` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>hash_equals( a = `abc`
                                                                                    b = `abcd` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>hash_equals( a = `ABC`
                                                                                    b = `abc` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>hash_equals( a = ``
                                                                                   b = `` ) ).

  ENDMETHOD.

  METHOD crc32.

    " the check value of CRC-32: the bytes of 123456789
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `CBF43926` )
        act = zabaputil_cl_util_util_context=>hash_crc32( CONV xstring( `313233343536373839` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `00000000` )
        act = zabaputil_cl_util_util_context=>hash_crc32( CONV xstring( `` ) ) ).

  ENDMETHOD.

  METHOD gzip_roundtrip.

    DATA lv_head TYPE xstring.

    DATA(lv_data) = zabaputil_cl_util_util_context=>conv_get_xstring_by_string( `Hello Hello Hello Hello` ).
    DATA(lv_gzip) = zabaputil_cl_util_util_context=>gzip_stream_compress( lv_data ).

    lv_head = lv_gzip(3).
    cl_abap_unit_assert=>assert_equals( exp = CONV xstring( `1F8B08` )
                                        act = lv_head ).
    cl_abap_unit_assert=>assert_equals( exp = lv_data
                                        act = zabaputil_cl_util_util_context=>gzip_stream_decompress( lv_gzip ) ).

  ENDMETHOD.

  METHOD gzip_with_file_name.

    " written by another program: the file name hello.txt in the header
    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `68656C6C6F20776F726C64` )
        act = zabaputil_cl_util_util_context=>gzip_stream_decompress(
                  CONV xstring( `1F8B08080000000002FF68656C6C6F2E74787400CB48CDC9C95728CF2FCA49010085114A0D0B000000` ) ) ).

  ENDMETHOD.

  METHOD gzip_rejects.

    " the last byte of the CRC-32 changed
    TRY.
        zabaputil_cl_util_util_context=>gzip_stream_decompress(
            CONV xstring( `1F8B08080000000002FF68656C6C6F2E74787400CB48CDC9C95728CF2FCA49010085114A0E0B000000` ) ).
        cl_abap_unit_assert=>fail( `a wrong CRC-32 was accepted` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_crc).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_crc->get_text( ) CS `CRC-32` ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>gzip_stream_decompress( CONV xstring( `789C4B4C4A0600024D0127` ) ).
        cl_abap_unit_assert=>fail( `zlib data was read as a GZIP file` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD uuid_x16.

    cl_abap_unit_assert=>assert_equals(
        exp = CONV xstring( `0123456789ABCDEF0123456789ABCDEF` )
        act = zabaputil_cl_util_util_context=>uuid_conv_c32_to_x16( `01234567-89ab-cdef-0123-456789abcdef` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `0123456789ABCDEF0123456789ABCDEF`
        act = zabaputil_cl_util_util_context=>uuid_conv_x16_to_c32( CONV xstring( `0123456789ABCDEF0123456789ABCDEF` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 16
                                        act = xstrlen( zabaputil_cl_util_util_context=>uuid_get_x16( ) ) ).

  ENDMETHOD.

  METHOD uuid_x16_rejects.

    TRY.
        zabaputil_cl_util_util_context=>uuid_conv_c32_to_x16( `0123` ).
        cl_abap_unit_assert=>fail( `four digits are no UUID` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>uuid_conv_x16_to_c32( CONV xstring( `0123` ) ).
        cl_abap_unit_assert=>fail( `two bytes are no UUID` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.

"! calendar and time: quarters, years, ultimo, factory calendar, RFC 3339, UNIX time
CLASS ltcl_calendar_more DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS leap_year                FOR TESTING.
    METHODS quarter_borders          FOR TESTING.
    METHODS year_borders             FOR TESTING.
    METHODS add_years                FOR TESTING.
    METHODS add_months_ultimo        FOR TESTING.
    METHODS workday_calendar_rejects FOR TESTING.
    METHODS iso_utc                  FOR TESTING.
    METHODS iso_offset_fraction      FOR TESTING.
    METHODS iso_day_change           FOR TESTING.
    METHODS iso_rejects              FOR TESTING.
    METHODS unix_to_stamp            FOR TESTING.
    METHODS unix_roundtrip           FOR TESTING.
    METHODS utc_offset               FOR TESTING.

ENDCLASS.

CLASS ltcl_calendar_more IMPLEMENTATION.

  METHOD leap_year.

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>cal_is_leap_year( 2024 ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>cal_is_leap_year( 2000 ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>cal_is_leap_year( 1900 ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>cal_is_leap_year( 2023 ) ).

  ENDMETHOD.

  METHOD quarter_borders.

    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240701` )
        act = zabaputil_cl_util_util_context=>cal_get_first_day_of_quarter( CONV d( `20240815` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240930` )
        act = zabaputil_cl_util_util_context=>cal_get_last_day_of_quarter( CONV d( `20240815` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240331` )
        act = zabaputil_cl_util_util_context=>cal_get_last_day_of_quarter( CONV d( `20240101` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20241231` )
        act = zabaputil_cl_util_util_context=>cal_get_last_day_of_quarter( CONV d( `20241105` ) ) ).

  ENDMETHOD.

  METHOD year_borders.

    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240101` )
        act = zabaputil_cl_util_util_context=>cal_get_first_day_of_year( CONV d( `20240815` ) ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20241231` )
        act = zabaputil_cl_util_util_context=>cal_get_last_day_of_year( CONV d( `20240815` ) ) ).

  ENDMETHOD.

  METHOD add_years.

    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20250228` )
        act = zabaputil_cl_util_util_context=>cal_add_years( date  = CONV d( `20240229` )
                                                             years = 1 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240228` )
        act = zabaputil_cl_util_util_context=>cal_add_years( date  = CONV d( `20230228` )
                                                             years = 1 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240229` )
        act = zabaputil_cl_util_util_context=>cal_add_years( date   = CONV d( `20230228` )
                                                             years  = 1
                                                             ultimo = abap_true ) ).

  ENDMETHOD.

  METHOD add_months_ultimo.

    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240530` )
        act = zabaputil_cl_util_util_context=>cal_add_months( date   = CONV d( `20240430` )
                                                              months = 1 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240531` )
        act = zabaputil_cl_util_util_context=>cal_add_months( date   = CONV d( `20240430` )
                                                              months = 1
                                                              ultimo = abap_true ) ).
    " a day that is not the last of its month stays as it is
    cl_abap_unit_assert=>assert_equals(
        exp = CONV d( `20240529` )
        act = zabaputil_cl_util_util_context=>cal_add_months( date   = CONV d( `20240429` )
                                                              months = 1
                                                              ultimo = abap_true ) ).

  ENDMETHOD.

  METHOD workday_calendar_rejects.

    DATA lv_no_date TYPE d.

    " a real calendar is not read here: the transpiled runtime only has a stub
    TRY.
        zabaputil_cl_util_util_context=>cal_is_workday( date        = lv_no_date
                                                        calendar_id = `DE` ).
        cl_abap_unit_assert=>fail( `a working day without a date` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_date).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_date->get_text( ) CS `date is missing` ) ).
    ENDTRY.
    " a calendar of blanks is none
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>cal_is_workday( date        = CONV d( `20240106` )
                                                        calendar_id = `  ` ) ).

  ENDMETHOD.

  METHOD iso_utc.

    cl_abap_unit_assert=>assert_equals(
        exp = CONV timestampl( `20260329140509` )
        act = zabaputil_cl_util_util_context=>time_get_stampl_by_iso( `2026-03-29T14:05:09Z` ) ).

  ENDMETHOD.

  METHOD iso_offset_fraction.

    cl_abap_unit_assert=>assert_equals(
        exp = CONV timestampl( `20260329140509.25` )
        act = zabaputil_cl_util_util_context=>time_get_stampl_by_iso( `2026-03-29T16:05:09.25+02:00` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV timestampl( `20260329140509` )
        act = zabaputil_cl_util_util_context=>time_get_stampl_by_iso( `2026-03-29 09:05:09-05` ) ).

  ENDMETHOD.

  METHOD iso_day_change.

    cl_abap_unit_assert=>assert_equals(
        exp = CONV timestampl( `20251231230000` )
        act = zabaputil_cl_util_util_context=>time_get_stampl_by_iso( `2026-01-01T01:00:00+0200` ) ).

  ENDMETHOD.

  METHOD iso_rejects.

    DATA lt_bad TYPE string_table.

    lt_bad = VALUE #( ( `2026-03-29T14:05:09` )
                      ( `2026-02-30T14:05:09Z` )
                      ( `2026-03-29T24:05:09Z` )
                      ( `2026-03-29T14:05:09.Z` )
                      ( `2026-03-29T14:05:09+2:00` )
                      ( `20260329T140509Z` ) ).
    LOOP AT lt_bad INTO DATA(lv_bad).
      TRY.
          zabaputil_cl_util_util_context=>time_get_stampl_by_iso( lv_bad ).
          cl_abap_unit_assert=>fail( |{ lv_bad } was read as a point in time| ).
        CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD unix_to_stamp.

    cl_abap_unit_assert=>assert_equals(
        exp = CONV timestamp( `19700101000000` )
        act = zabaputil_cl_util_util_context=>time_get_stamp_by_unix( 0 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV timestamp( `20240101120000` )
        act = zabaputil_cl_util_util_context=>time_get_stamp_by_unix( 1704110400 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV timestamp( `19691231235959` )
        act = zabaputil_cl_util_util_context=>time_get_stamp_by_unix( -1 ) ).

  ENDMETHOD.

  METHOD unix_roundtrip.

    DATA(lv_stamp) = CONV timestamp( `20381231235959` ).
    cl_abap_unit_assert=>assert_equals(
        exp = lv_stamp
        act = zabaputil_cl_util_util_context=>time_get_stamp_by_unix(
                  zabaputil_cl_util_util_context=>time_get_unix_by_stamp( lv_stamp ) ) ).
    TRY.
        zabaputil_cl_util_util_context=>time_get_stamp_by_unix( CONV #( `300000000000` ) ).
        cl_abap_unit_assert=>fail( `a year behind 9999` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD utc_offset.

    cl_abap_unit_assert=>assert_equals(
        exp = 0
        act = zabaputil_cl_util_util_context=>time_get_utc_offset( val = CONV timestampl( `20260701120000` )
                                                                   tz  = `UTC` ) ).
    TRY.
        zabaputil_cl_util_util_context=>time_get_utc_offset( val = CONV timestampl( `20260701120000` )
                                                             tz  = `Europe/Berlin` ).
        cl_abap_unit_assert=>fail( `an IANA name is no SAP time zone key` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.

"! data: typed CSV, XML paths, regex helpers, data_diff options, control flags, JSON names
CLASS ltcl_data_ext DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_csv,
        id     TYPE i,
        name   TYPE c LENGTH 10,
        amount TYPE p LENGTH 8 DECIMALS 2,
        date   TYPE d,
        note   TYPE string,
      END OF ty_s_csv.
    TYPES ty_t_csv TYPE STANDARD TABLE OF ty_s_csv WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_address,
        city TYPE string,
        zip  TYPE string,
      END OF ty_s_address.
    TYPES:
      BEGIN OF ty_s_order,
        id         TYPE i,
        changed_at TYPE string,
        address    TYPE ty_s_address,
      END OF ty_s_order.
    TYPES:
      BEGIN OF ty_s_address_x,
        city TYPE c LENGTH 1,
        zip  TYPE c LENGTH 1,
      END OF ty_s_address_x.
    TYPES:
      BEGIN OF ty_s_control,
        id         TYPE x LENGTH 1,
        changed_at TYPE c LENGTH 1,
        address    TYPE ty_s_address_x,
      END OF ty_s_control.
    TYPES:
      BEGIN OF ty_s_json,
        order_id TYPE i,
      END OF ty_s_json.

    METHODS csv_header              FOR TESTING.
    METHODS csv_without_header      FOR TESTING.
    METHODS csv_too_long            FOR TESTING.
    METHODS csv_rounded             FOR TESTING.
    METHODS xml_path_text           FOR TESTING.
    METHODS xml_path_attribute      FOR TESTING.
    METHODS regex_split             FOR TESTING.
    METHODS regex_replace_first     FOR TESTING.
    METHODS regex_escape            FOR TESTING.
    METHODS regex_groups            FOR TESTING.
    METHODS diff_ignore_deep        FOR TESTING.
    METHODS diff_flat               FOR TESTING.
    METHODS diff_to_control         FOR TESTING.
    METHODS currency_round          FOR TESTING.
    METHODS json_camel_pascal       FOR TESTING.
    METHODS json_parse_camel        FOR TESTING.
    METHODS sql_where_with_null     FOR TESTING.
    METHODS http_headers            FOR TESTING.

ENDCLASS.

CLASS ltcl_data_ext IMPLEMENTATION.

  METHOD csv_header.

    DATA lt_tab TYPE ty_t_csv.

    zabaputil_cl_util_util_context=>csv_read_into(
      EXPORTING val = |Id;Name;Amount;Date;Extra\n1;Alpha;12.50;2024-03-31;x\n2; Beta;-3;31.12.2024;y|
      CHANGING  tab = lt_tab ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_csv( ( id = 1 name = `Alpha` amount = `12.50` date = `20240331` )
                              ( id = 2 name = ` Beta` amount = `-3` date = `20241231` ) )
        act = lt_tab ).

  ENDMETHOD.

  METHOD csv_without_header.

    DATA lt_tab TYPE ty_t_csv.

    zabaputil_cl_util_util_context=>csv_read_into(
      EXPORTING val         = |7,Gamma,1.5,20240101,a note|
                separator   = `,`
                with_header = abap_false
      CHANGING  tab         = lt_tab ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_t_csv( ( id = 7 name = `Gamma` amount = `1.5` date = `20240101` note = `a note` ) )
        act = lt_tab ).

  ENDMETHOD.

  METHOD csv_too_long.

    DATA lt_tab TYPE ty_t_csv.

    TRY.
        zabaputil_cl_util_util_context=>csv_read_into( EXPORTING val = |Id;Name\n1;Alpha\n2;Abcdefghijk|
                                                       CHANGING  tab = lt_tab ).
        cl_abap_unit_assert=>fail( `a name of 11 characters in a field of 10` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_true( xsdbool( lx->get_text( ) CS `row 3, column 2 (NAME)` ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD csv_rounded.

    DATA lt_tab TYPE ty_t_csv.

    DATA(lt_bad) = VALUE string_table( ( |Amount\n1.005| ) ( |Amount\n1,5| ) ( |Date\n2024-02-30| ) ( |Id\nabc| ) ).
    LOOP AT lt_bad INTO DATA(lv_bad).
      TRY.
          zabaputil_cl_util_util_context=>csv_read_into( EXPORTING val = lv_bad
                                                         CHANGING  tab = lt_tab ).
          cl_abap_unit_assert=>fail( |{ lv_bad } was read| ).
        CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD xml_path_text.

    DATA(lv_xml) = zabaputil_cl_util_util_context=>conv_get_xstring_by_string(
        `<order id="7"><items><item sku="A">Keyboard</item><item sku="B">Mouse<x>y</x></item></items></order>` ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `Keyboard` ) ( `Mouse` ) )
        act = zabaputil_cl_util_util_context=>xml_get_values_by_path( val  = lv_xml
                                                                      path = `order/items/item` ) ).
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>xml_get_values_by_path( val  = lv_xml
                                                                path = `order/item` ) ).

  ENDMETHOD.

  METHOD xml_path_attribute.

    DATA(lv_xml) = zabaputil_cl_util_util_context=>conv_get_xstring_by_string(
        `<order id="7"><items><item sku="A">Keyboard</item><item sku="B">Mouse</item></items></order>` ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `A` ) ( `B` ) )
        act = zabaputil_cl_util_util_context=>xml_get_values_by_path( val  = lv_xml
                                                                      path = `/order/items/item/@sku` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `7` ) )
        act = zabaputil_cl_util_util_context=>xml_get_values_by_path( val  = lv_xml
                                                                      path = `order/@id` ) ).

  ENDMETHOD.

  METHOD regex_split.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `a` ) ( `b` ) ( `c` ) )
        act = zabaputil_cl_util_util_context=>regex_split( val   = `a, b ;c`
                                                           regex = `\s*[;,]\s*` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `abc` ) )
        act = zabaputil_cl_util_util_context=>regex_split( val   = `abc`
                                                           regex = `[0-9]` ) ).

  ENDMETHOD.

  METHOD regex_replace_first.

    cl_abap_unit_assert=>assert_equals(
        exp = `a#b2`
        act = zabaputil_cl_util_util_context=>regex_replace_first( val     = `a1b2`
                                                                   regex   = `[0-9]`
                                                                   new_val = `#` ) ).

  ENDMETHOD.

  METHOD regex_escape.

    cl_abap_unit_assert=>assert_equals(
        exp = `a\.b\*\(c\)\[1\]`
        act = zabaputil_cl_util_util_context=>regex_escape( `a.b*(c)[1]` ) ).
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>regex_match(
            val   = `1+1=2?`
            regex = zabaputil_cl_util_util_context=>regex_escape( `1+1=2?` ) ) ).

  ENDMETHOD.

  METHOD regex_groups.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `DE` ) ( `4711` ) )
        act = zabaputil_cl_util_util_context=>regex_get_groups( val   = `Order DE-4711 and FR-0815`
                                                                regex = `([A-Z]{2})-([0-9]{4})` ) ).
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>regex_get_groups( val   = `no match`
                                                          regex = `([0-9]+)` ) ).

  ENDMETHOD.

  METHOD diff_ignore_deep.

    DATA(ls_old) = VALUE ty_s_order( id = 1 changed_at = `1` address = VALUE #( city = `Berlin` zip = `10115` ) ).
    DATA(ls_new) = VALUE ty_s_order( id = 1 changed_at = `2` address = VALUE #( city = `Hamburg` zip = `10115` ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_t_field_diff( ( fieldname = `ADDRESS-CITY`
                                                                       old_value = `Berlin`
                                                                       new_value = `Hamburg` ) )
        act = zabaputil_cl_util_util_context=>data_diff( old      = ls_old
                                                         new      = ls_new
                                                         t_ignore = VALUE #( ( `changed_at` ) )
                                                         deep     = abap_true ) ).
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_util_context=>data_diff( old      = ls_old
                                                   new      = ls_new
                                                   t_ignore = VALUE #( ( `CHANGED_AT` ) ( `ADDRESS-CITY` ) )
                                                   deep     = abap_true ) ).

  ENDMETHOD.

  METHOD diff_flat.

    DATA(ls_old) = VALUE ty_s_order( id = 1 changed_at = `1` address = VALUE #( city = `Berlin` ) ).
    DATA(ls_new) = VALUE ty_s_order( id = 1 changed_at = `1` address = VALUE #( city = `Hamburg` ) ).

    " without deep the nested structure is one component, without a text
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_t_field_diff( ( fieldname = `ADDRESS` ) )
        act = zabaputil_cl_util_util_context=>data_diff( old = ls_old
                                                         new = ls_new ) ).

  ENDMETHOD.

  METHOD diff_to_control.

    DATA ls_control TYPE ty_s_control.

    zabaputil_cl_util_util_context=>data_diff_to_control(
      EXPORTING t_diff  = VALUE #( ( fieldname = `ADDRESS-CITY` ) ( fieldname = `id` ) ( fieldname = `UNKNOWN` ) )
      CHANGING  control = ls_control ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_s_control( id = `01` address = VALUE #( city = `X` ) )
        act = ls_control ).

    " a nested structure as a whole marks every flag below it
    CLEAR ls_control.
    zabaputil_cl_util_util_context=>data_diff_to_control(
      EXPORTING t_diff  = VALUE #( ( fieldname = `ADDRESS` ) )
      CHANGING  control = ls_control ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE ty_s_control( address = VALUE #( city = `X` zip = `X` ) )
        act = ls_control ).

  ENDMETHOD.

  METHOD currency_round.

    cl_abap_unit_assert=>assert_equals(
        exp = CONV decfloat34( `12.35` )
        act = zabaputil_cl_util_util_context=>currency_round( val      = CONV decfloat34( `12.345` )
                                                              currency = `EUR` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = CONV decfloat34( `1235` )
        act = zabaputil_cl_util_util_context=>currency_round( val      = CONV decfloat34( `1234.5` )
                                                              currency = `JPY` ) ).

  ENDMETHOD.

  METHOD json_camel_pascal.

    DATA(ls_data) = VALUE ty_s_json( order_id = 1 ).

    cl_abap_unit_assert=>assert_equals(
        exp = `{"orderId":1}`
        act = zabaputil_cl_util_util_context=>json_stringify( any       = ls_data
                                                              name_case = `CAMEL` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `{"OrderId":1}`
        act = zabaputil_cl_util_util_context=>json_stringify( any       = ls_data
                                                              name_case = `pascal` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `{"order_id":1}`
        act = zabaputil_cl_util_util_context=>json_stringify( ls_data ) ).
    TRY.
        zabaputil_cl_util_util_context=>json_stringify( any       = ls_data
                                                        name_case = `KEBAB` ).
        cl_abap_unit_assert=>fail( `KEBAB is no name case` ).
      CATCH zabaputil_cx_util_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD json_parse_camel.

    DATA ls_data TYPE ty_s_json.

    zabaputil_cl_util_util_context=>json_parse( EXPORTING val       = `{"orderId":7}`
                                                          name_case = `CAMEL`
                                                CHANGING  data      = ls_data ).
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = ls_data-order_id ).

    zabaputil_cl_util_util_context=>json_parse( EXPORTING val       = `{"OrderId":8}`
                                                          name_case = `PASCAL`
                                                CHANGING  data      = ls_data ).
    cl_abap_unit_assert=>assert_equals( exp = 8
                                        act = ls_data-order_id ).

  ENDMETHOD.

  METHOD sql_where_with_null.

    DATA(lt_filter) = VALUE zabaputil_cl_util_util_context=>ty_t_filter_multi(
        ( name    = `CARRID`
          t_range = VALUE #( ( sign = `I` option = `EQ` low = `` )
                             ( sign = `E` option = `EQ` low = `` ) ) ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = `( ( ( CARRID = '' OR CARRID IS NULL ) ) AND CARRID <> '' )`
        act = zabaputil_cl_util_util_context=>filter_get_sql_where( val       = lt_filter
                                                                    with_null = abap_true ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `( ( CARRID = '' ) AND CARRID <> '' )`
        act = zabaputil_cl_util_util_context=>filter_get_sql_where( lt_filter ) ).

  ENDMETHOD.

  METHOD http_headers.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_s_name_value( n = `Authorization` v = `Bearer abc.def` )
        act = zabaputil_cl_util_util_context=>http_header_bearer( `abc.def` ) ).
    " the example of RFC 7617
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_util_context=>ty_s_name_value( n = `Authorization`
                                                                     v = `Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==` )
        act = zabaputil_cl_util_util_context=>http_header_basic( user     = `Aladdin`
                                                                 password = `open sesame` ) ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_utk_sync_back DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " synced back from ui-toolkit (z2ui5_cl_utk_util_context, 2026-12)
    METHODS check_classes_srtti_pair       FOR TESTING RAISING cx_static_check.
    METHODS check_classes_foreign_class    FOR TESTING RAISING cx_static_check.
    METHODS check_classes_original_srtti   FOR TESTING RAISING cx_static_check.
    METHODS check_classes_dtd_and_entity   FOR TESTING RAISING cx_static_check.
    METHODS check_classes_default_ns       FOR TESTING RAISING cx_static_check.
    METHODS check_classes_char_reference   FOR TESTING RAISING cx_static_check.
    METHODS table_name_ddic_table          FOR TESTING RAISING cx_static_check.
    METHODS table_name_refuses_the_rest    FOR TESTING RAISING cx_static_check.

    "! an asXML document whose heap holds one object of the class named
    CLASS-METHODS doc_with_object
      IMPORTING
        class_name    TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS ltcl_utk_sync_back IMPLEMENTATION.

  METHOD doc_with_object.

    result = |<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">|
          && |<asx:values><OBJ href="#o1"/></asx:values>|
          && |<asx:heap xmlns:cls="http://www.sap.com/abapxml/classes/global">|
          && |<cls:{ class_name } id="o1"/>|
          && |</asx:heap></asx:abap>|.

  ENDMETHOD.

  METHOD check_classes_srtti_pair.

    " what xml_srtti_stringify_pair writes passes, the type and the data
    DATA lv_type TYPE string.
    DATA lv_data TYPE string.
    DATA(lt_tab) = VALUE string_table( ( `a` ) ( `b` ) ).

    zabaputil_cl_util_util_context=>xml_srtti_stringify_pair( EXPORTING data    = lt_tab
                                                              IMPORTING ev_type = lv_type
                                                                        ev_data = lv_data ).

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>xml_srtti_check_classes( lv_type ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>xml_srtti_check_classes( lv_data ) ).

  ENDMETHOD.

  METHOD check_classes_foreign_class.

    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>xml_srtti_check_classes( doc_with_object( `CL_ANY_OTHER_CLASS` ) ) ).
    " a class whose name only starts like an S-RTTI prefix part
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_util_context=>xml_srtti_check_classes( doc_with_object( `ZCL_SRTTI` ) ) ).

  ENDMETHOD.

  METHOD check_classes_original_srtti.

    " the classes of the original project, in any case
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>xml_srtti_check_classes( doc_with_object( `ZCL_SRTTI_TYPEDESCR` ) ) ).
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_util_context=>xml_srtti_check_classes( doc_with_object( `zcl_srtti_structdescr` ) ) ).

  ENDMETHOD.

  METHOD check_classes_dtd_and_entity.

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>xml_srtti_check_classes(
        `<!DOCTYPE x [<!ENTITY ns "http://www.sap.com/abapxml/classes/global">]>` && doc_with_object( `ZCL_SRTTI_TYPEDESCR` ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>xml_srtti_check_classes(
        `<!ENTITY x "y">` && doc_with_object( `ZCL_SRTTI_TYPEDESCR` ) ) ).

  ENDMETHOD.

  METHOD check_classes_default_ns.

    " a class namespace as the default one would name classes without a prefix
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>xml_srtti_check_classes(
        `<heap xmlns="http://www.sap.com/abapxml/classes/global"><CL_ANY id="o1"/></heap>` ) ).

  ENDMETHOD.

  METHOD check_classes_char_reference.

    " &#x68; is h - the namespace would be a class namespace once resolved
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>xml_srtti_check_classes(
        `<heap xmlns:c='&#x68;ttp://www.sap.com/abapxml/classes/global'><c:CL_ANY id="o1"/></heap>` ) ).
    " a document without any class namespace passes
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>xml_srtti_check_classes(
        `<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0"><asx:values><V>1</V></asx:values></asx:abap>` ) ).

  ENDMETHOD.

  METHOD table_name_ddic_table.

    cl_abap_unit_assert=>assert_equals( exp = `ZABAPUTIL_T_91`
                                        act = zabaputil_cl_util_util_context=>db_get_table_name( `zabaputil_t_91` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ZABAPUTIL_T_91`
                                        act = zabaputil_cl_util_util_context=>db_get_table_name( `  ZABAPUTIL_T_91 ` ) ).

  ENDMETHOD.

  METHOD table_name_refuses_the_rest.

    " a further clause, an unknown name, an elementary type, nothing
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>db_get_table_name( `ZABAPUTIL_T_91 AS t` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>db_get_table_name( `ZABAPUTIL_T_91,T000` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>db_get_table_name( `ZNO_SUCH_TABLE` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>db_get_table_name( `STRING` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>db_get_table_name( `` ) ).

  ENDMETHOD.

ENDCLASS.


" the review of abap2UI5's copy (2026-12): the class lookup without
" read_description and with one answer for a failed lookup on both targets,
" the one describe_by_data_ref, the message check per row type
CLASS ltcl_review_a DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_context DEFINITION LOCAL FRIENDS ltcl_review_a.

CLASS ltcl_review_a DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_order,
        order_id TYPE c LENGTH 10,
        customer TYPE string,
        amount   TYPE p LENGTH 8 DECIMALS 2,
        t_item   TYPE string_table,
      END OF ty_s_order.
    TYPES ty_t_order TYPE STANDARD TABLE OF ty_s_order WITH EMPTY KEY.
    TYPES:
      BEGIN OF ty_s_return,
        type    TYPE c LENGTH 1,
        id      TYPE c LENGTH 20,
        number  TYPE n LENGTH 3,
        message TYPE c LENGTH 220,
      END OF ty_s_return.
    TYPES ty_t_return TYPE STANDARD TABLE OF ty_s_return WITH EMPTY KEY.
    " TEXT is a message component by its name and not by its kind
    TYPES:
      BEGIN OF ty_s_text_tab,
        order_id TYPE c LENGTH 10,
        text     TYPE string_table,
      END OF ty_s_text_tab.
    TYPES ty_t_text_tab TYPE STANDARD TABLE OF ty_s_text_tab WITH EMPTY KEY.
    " a business row with a column that happens to be called TYPE
    TYPES:
      BEGIN OF ty_s_typed,
        order_id TYPE c LENGTH 10,
        type     TYPE c LENGTH 4,
      END OF ty_s_typed.
    TYPES ty_t_typed TYPE STANDARD TABLE OF ty_s_typed WITH EMPTY KEY.
    TYPES:
      BEGIN OF ty_s_envelope,
        position TYPE i,
        item     TYPE ty_t_return,
      END OF ty_s_envelope.
    TYPES ty_t_envelope TYPE STANDARD TABLE OF ty_s_envelope WITH EMPTY KEY.

    METHODS classes_intf_std_error       FOR TESTING.
    METHODS classes_intf_same_on_both    FOR TESTING.
    METHODS classes_intf_no_description  FOR TESTING.
    METHODS describe_by_data_ref_bound   FOR TESTING.
    METHODS describe_by_data_ref_unbound FOR TESTING.
    METHODS describe_callers_unbound     FOR TESTING.
    METHODS msg_map_target_names         FOR TESTING.
    METHODS msg_check_struct_shapes      FOR TESTING.
    METHODS msg_tab_business_rows        FOR TESTING.
    METHODS msg_tab_message_rows         FOR TESTING.
    METHODS msg_tab_named_like_a_message FOR TESTING.
    METHODS msg_tab_envelope_rows        FOR TESTING.
    METHODS msg_tab_fallback_and_bapi    FOR TESTING.

ENDCLASS.

CLASS ltcl_review_a IMPLEMENTATION.

  METHOD classes_intf_std_error.
    " the lookup of Standard ABAP: where it fails - as in a runtime without
    " SEO_INTERFACE_IMPLEM_GET_ALL - the exception is the one of this
    " catalog with its cause, never an empty list and never an exception of
    " the runtime; where the function module is there, an interface the
    " repository does not know has no classes
    TRY.
        cl_abap_unit_assert=>assert_initial(
            zabaputil_cl_util_util_context=>rtti_get_classes_intf_std( `ZABAPUTIL_IF_DOES_NOT_EXIST` ) ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_bound( lx_error->previous ).
        cl_abap_unit_assert=>assert_char_cp( act = lx_error->get_text( )
                                             exp = `*RTTI_GET_CLASSES_IMPL_INTF: ZABAPUTIL_IF_DOES_NOT_EXIST cannot be read*` ).
      CATCH cx_root.
        cl_abap_unit_assert=>fail( `expected zabaputil_cx_util_util_error` ).
    ENDTRY.
  ENDMETHOD.

  METHOD classes_intf_same_on_both.
    " one answer for a lookup that failed, whichever branch made it: the
    " same exception with the same text. Asked of both branches directly -
    " each fails in a runtime that has neither the function module nor XCO,
    " and each answers an empty list where its repository is there
    DATA lt_text TYPE string_table.

    TRY.
        zabaputil_cl_util_util_context=>rtti_get_classes_intf_std( `ZABAPUTIL_IF_DOES_NOT_EXIST` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_std).
        INSERT lx_std->get_text( ) INTO TABLE lt_text.
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>rtti_get_classes_intf_cloud( `ZABAPUTIL_IF_DOES_NOT_EXIST` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_cloud).
        INSERT lx_cloud->get_text( ) INTO TABLE lt_text.
    ENDTRY.

    IF lines( lt_text ) = 2.
      cl_abap_unit_assert=>assert_equals( exp = lt_text[ 1 ]
                                          act = lt_text[ 2 ] ).
    ENDIF.
  ENDMETHOD.

  METHOD classes_intf_no_description.
    " the row keeps its two components - a dynamic caller declares them -
    " and the description is filled by nobody
    DATA ls_class TYPE zabaputil_cl_util_util_context=>ty_s_class_descr.

    TRY.
        DATA(lt_class) = zabaputil_cl_util_util_context=>rtti_get_classes_impl_intf( `IF_SERIALIZABLE_OBJECT` ).
      CATCH zabaputil_cx_util_util_error.
        RETURN.
    ENDTRY.
    LOOP AT lt_class INTO ls_class.
      cl_abap_unit_assert=>assert_not_initial( ls_class-classname ).
      cl_abap_unit_assert=>assert_initial( ls_class-description ).
    ENDLOOP.
  ENDMETHOD.

  METHOD describe_by_data_ref_bound.
    DATA lt_order TYPE ty_t_order.
    DATA ls_order TYPE ty_s_order.
    DATA lv_text  TYPE string.

    " the description of the data object behind the reference
    cl_abap_unit_assert=>assert_equals(
        exp = cl_abap_typedescr=>kind_table
        act = zabaputil_cl_util_util_context=>rtti_describe_by_data_ref( REF #( lt_order ) )->kind ).
    cl_abap_unit_assert=>assert_equals(
        exp = cl_abap_typedescr=>kind_struct
        act = zabaputil_cl_util_util_context=>rtti_describe_by_data_ref( REF #( ls_order ) )->kind ).
    cl_abap_unit_assert=>assert_equals(
        exp = cl_abap_typedescr=>typekind_string
        act = zabaputil_cl_util_util_context=>rtti_describe_by_data_ref( REF #( lv_text ) )->type_kind ).

    " the same object describe_by_data gives - descriptions are singletons
    cl_abap_unit_assert=>assert_true( xsdbool(
        zabaputil_cl_util_util_context=>rtti_describe_by_data_ref( REF #( ls_order ) )
        = cl_abap_typedescr=>describe_by_data( ls_order ) ) ).
  ENDMETHOD.

  METHOD describe_by_data_ref_unbound.
    " an unbound reference is an unbound answer - no runtime error, no
    " exception
    DATA lr_data TYPE REF TO data.

    cl_abap_unit_assert=>assert_not_bound( zabaputil_cl_util_util_context=>rtti_describe_by_data_ref( lr_data ) ).
  ENDMETHOD.

  METHOD describe_callers_unbound.
    " what each caller of the one describe makes of an unbound reference:
    " an empty answer where every failure means "no", an exception of this
    " catalog where a result is owed
    DATA lr_data TYPE REF TO data.

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_table_standard( lr_data ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_namespaced( lr_data ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>rtti_check_wide_numbers( lr_data ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>rtti_get_flat_components( lr_data ) ).
    TRY.
        zabaputil_cl_util_util_context=>rtti_get_typedescr_by_data_ref( lr_data ).
        cl_abap_unit_assert=>fail( `an unbound reference must raise` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( act = lx_error->get_text( )
                                             exp = `*RTTI_REFERENCE_IS_INITIAL*` ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_util_context=>rtti_get_t_attri_by_any( lr_data ).
        cl_abap_unit_assert=>fail( `an unbound reference must raise` ).
      CATCH zabaputil_cx_util_util_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( act = lx_error->get_text( )
                                             exp = `*RTTI_REFERENCE_IS_INITIAL*` ).
    ENDTRY.
  ENDMETHOD.

  METHOD msg_map_target_names.
    cl_abap_unit_assert=>assert_equals( exp = `ID`
                                        act = zabaputil_cl_util_util_context=>msg_map_target( `MSGID` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `NO`
                                        act = zabaputil_cl_util_util_context=>msg_map_target( `NUMBER` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `TEXT`
                                        act = zabaputil_cl_util_util_context=>msg_map_target( `MESSAGE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `TYPE`
                                        act = zabaputil_cl_util_util_context=>msg_map_target( `M_SEVERITY` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `V3`
                                        act = zabaputil_cl_util_util_context=>msg_map_target( `MESSAGE_V3` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `TIMESTAMPL`
                                        act = zabaputil_cl_util_util_context=>msg_map_target( `TIME_STMP` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>msg_map_target( `ORDER_ID` ) ).
    " ITEM is the envelope of msg_get_internal, no component of a message
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>msg_map_target( `ITEM` ) ).

    " msg_map sets by the same list: every name it maps has a target
    DATA(ls_msg) = zabaputil_cl_util_util_context=>msg_map( name = `ARBGB`
                                                       val  = `ZMSG`
                                                       msg  = VALUE #( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMSG`
                                        act = ls_msg-id ).
    ls_msg = zabaputil_cl_util_util_context=>msg_map( name = `TXTNR`
                                                 val  = `007`
                                                 msg  = ls_msg ).
    cl_abap_unit_assert=>assert_equals( exp = `007`
                                        act = ls_msg-no ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMSG`
                                        act = ls_msg-id ).
    ls_msg = zabaputil_cl_util_util_context=>msg_map( name = `ORDER_ID`
                                                 val  = `4711`
                                                 msg  = VALUE #( ) ).
    cl_abap_unit_assert=>assert_initial( ls_msg ).
  ENDMETHOD.

  METHOD msg_check_struct_shapes.
    DATA ls_order    TYPE ty_s_order.
    DATA ls_return   TYPE ty_s_return.
    DATA ls_text_tab TYPE ty_s_text_tab.
    DATA ls_typed    TYPE ty_s_typed.
    DATA ls_envelope TYPE ty_s_envelope.

    " no component of a message: cannot carry one
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>msg_check_struct( ls_order ) ).
    " a component with the name of one that is a table: msg_map skips it
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_util_context=>msg_check_struct( ls_text_tab ) ).
    " a message row, a row with one column named like a message component,
    " an envelope whose ITEM holds the messages
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>msg_check_struct( ls_return ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>msg_check_struct( ls_typed ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>msg_check_struct( ls_envelope ) ).
  ENDMETHOD.

  METHOD msg_tab_business_rows.
    DATA lt_order    TYPE ty_t_order.
    DATA lt_text_tab TYPE ty_t_text_tab.

    " a business table has no messages - none of its rows is mapped, where
    " every filled row used to come back as an entry with nothing in it
    DO 2000 TIMES.
      INSERT VALUE #( order_id = sy-index
                      customer = `ACME`
                      amount   = sy-index ) INTO TABLE lt_order.
    ENDDO.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>msg_get_t( lt_order ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>msg_get_internal_tab( lt_order ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>ui5_msg_box_format( lt_order )-skip ).

    INSERT VALUE #( order_id = `1`
                    text     = VALUE #( ( `a` ) ) ) INTO TABLE lt_text_tab.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_util_context=>msg_get_t( lt_text_tab ) ).

    " the one structure keeps its documented row without a text
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( zabaputil_cl_util_util_context=>msg_get_t( lt_order[ 1 ] ) ) ).
  ENDMETHOD.

  METHOD msg_tab_message_rows.
    DATA lt_return TYPE ty_t_return.

    " a message table is read as before: one entry per filled row
    INSERT VALUE #( type    = `E`
                    id      = `ZMSG`
                    number  = `001`
                    message = `first` ) INTO TABLE lt_return.
    INSERT VALUE #( ) INTO TABLE lt_return.
    INSERT VALUE #( type    = `W`
                    message = `second` ) INTO TABLE lt_return.

    DATA(lt_msg) = zabaputil_cl_util_util_context=>msg_get_t( lt_return ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_msg ) ).
    cl_abap_unit_assert=>assert_equals( exp = `first`
                                        act = lt_msg[ 1 ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = lt_msg[ 1 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMSG`
                                        act = lt_msg[ 1 ]-id ).
    cl_abap_unit_assert=>assert_equals( exp = `second`
                                        act = lt_msg[ 2 ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = `W`
                                        act = lt_msg[ 2 ]-type ).
  ENDMETHOD.

  METHOD msg_tab_named_like_a_message.
    DATA lt_typed TYPE ty_t_typed.

    " a row type with one column named like a message component is still
    " mapped row by row - what such an entry is, its readers decide, as
    " before (an entry without a text is dropped by the message box)
    INSERT VALUE #( order_id = `1`
                    type     = `ZOR` ) INTO TABLE lt_typed.
    INSERT VALUE #( order_id = `2`
                    type     = `ZRE` ) INTO TABLE lt_typed.

    DATA(lt_msg) = zabaputil_cl_util_util_context=>msg_get_t( lt_typed ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_msg ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ZRE`
                                        act = lt_msg[ 2 ]-type ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_util_context=>ui5_msg_box_format( lt_typed )-skip ).
  ENDMETHOD.

  METHOD msg_tab_envelope_rows.
    DATA lt_envelope TYPE ty_t_envelope.

    " rows whose ITEM holds the messages: the envelope has no message
    " component of its own and is read all the same
    INSERT VALUE #( position = 1
                    item     = VALUE #( ( type = `E` message = `in the item` ) ) ) INTO TABLE lt_envelope.
    INSERT VALUE #( position = 2
                    item     = VALUE #( ( type = `S` message = `and one more` ) ) ) INTO TABLE lt_envelope.

    DATA(lt_msg) = zabaputil_cl_util_util_context=>msg_get_t( lt_envelope ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_msg ) ).
    cl_abap_unit_assert=>assert_equals( exp = `in the item`
                                        act = lt_msg[ 1 ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = `and one more`
                                        act = lt_msg[ 2 ]-text ).
  ENDMETHOD.

  METHOD msg_tab_fallback_and_bapi.
    DATA lt_order  TYPE ty_t_order.
    DATA lt_return TYPE ty_t_return.

    INSERT VALUE #( order_id = `1`
                    customer = `ACME` ) INTO TABLE lt_order.

    " a table without messages gives way to val2, as initial data does -
    " its empty entries used to keep the fallback from ever being read
    cl_abap_unit_assert=>assert_equals( exp = `nothing was posted`
                                        act = zabaputil_cl_util_util_context=>msg_get_text( val  = lt_order
                                                                                       val2 = `nothing was posted` ) ).

    " and a BAPI return table gets no row from it
    zabaputil_cl_util_util_context=>bapi_msg_add_table( EXPORTING it_table   = lt_order
                                                   CHANGING  ct_bapiret = lt_return ).
    cl_abap_unit_assert=>assert_initial( lt_return ).
  ENDMETHOD.

ENDCLASS.
