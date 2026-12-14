CLASS ltcl_unit_test DEFINITION DEFERRED.
CLASS zabaputil_cl_util_util_log DEFINITION LOCAL FRIENDS ltcl_unit_test.

CLASS ltcl_unit_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS test_info              FOR TESTING RAISING cx_static_check.
    METHODS test_error             FOR TESTING RAISING cx_static_check.
    METHODS test_warning           FOR TESTING RAISING cx_static_check.
    METHODS test_success           FOR TESTING RAISING cx_static_check.
    METHODS test_chaining          FOR TESTING RAISING cx_static_check.
    METHODS test_has_error         FOR TESTING RAISING cx_static_check.
    METHODS test_has_no_error      FOR TESTING RAISING cx_static_check.
    METHODS test_type_lower_case   FOR TESTING RAISING cx_static_check.
    METHODS test_count             FOR TESTING RAISING cx_static_check.
    METHODS test_clear             FOR TESTING RAISING cx_static_check.
    METHODS test_to_msg            FOR TESTING RAISING cx_static_check.
    METHODS test_to_string         FOR TESTING RAISING cx_static_check.
    METHODS test_to_xlsx           FOR TESTING RAISING cx_static_check.
    METHODS test_add_cx            FOR TESTING RAISING cx_static_check.
    METHODS test_has_warning       FOR TESTING RAISING cx_static_check.
    METHODS test_has_message       FOR TESTING RAISING cx_static_check.
    METHODS test_merge             FOR TESTING RAISING cx_static_check.
    METHODS test_to_bapiret        FOR TESTING RAISING cx_static_check.
    METHODS test_to_otlp           FOR TESTING RAISING cx_static_check.
    METHODS test_to_otlp_empty     FOR TESTING RAISING cx_static_check.
    METHODS test_to_prometheus     FOR TESTING RAISING cx_static_check.
    METHODS test_prometheus_names  FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_unit_test IMPLEMENTATION.

  METHOD test_has_warning.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->info( `OK` )->success( `Done` ).
    cl_abap_unit_assert=>assert_false( lo_log->has_warning( ) ).
    lo_log->warning( `Careful` ).
    cl_abap_unit_assert=>assert_true( lo_log->has_warning( ) ).
    cl_abap_unit_assert=>assert_false( lo_log->has_error( ) ).
    " an error is worse than a warning
    cl_abap_unit_assert=>assert_true( NEW zabaputil_cl_util_util_log( )->error( `Fail` )->has_warning( ) ).

  ENDMETHOD.

  METHOD test_has_message.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->add( VALUE zabaputil_cl_util_util_context=>ty_s_msg( type = `E` id = `ZTEST` no = `001` text = `x` ) ).
    cl_abap_unit_assert=>assert_true( lo_log->has_message( id = `ztest`
                                                           no = `1` ) ).
    cl_abap_unit_assert=>assert_false( lo_log->has_message( id = `ZTEST`
                                                            no = `002` ) ).

  ENDMETHOD.

  METHOD test_merge.

    DATA(lo_a) = NEW zabaputil_cl_util_util_log( ).
    lo_a->info( `a` ).
    DATA(lo_b) = NEW zabaputil_cl_util_util_log( ).
    lo_b->error( `b` )->warning( `c` ).
    lo_a->merge( lo_b )->merge( lo_a ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lo_a->count( ) ).
    cl_abap_unit_assert=>assert_true( lo_a->has_error( ) ).

  ENDMETHOD.

  METHOD test_to_bapiret.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->add( VALUE zabaputil_cl_util_util_context=>ty_s_msg( type = `E` id = `ZTEST` no = `7` text = `Seven` v1 = `A` ) ).
    lo_log->info( `free` ).
    DATA(lt_ret) = lo_log->to_bapiret( ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_ret ) ).
    cl_abap_unit_assert=>assert_equals( exp = `007`
                                        act = lt_ret[ 1 ]-number ).
    cl_abap_unit_assert=>assert_equals( exp = `ZTEST`
                                        act = lt_ret[ 1 ]-id ).
    cl_abap_unit_assert=>assert_equals( exp = `A`
                                        act = lt_ret[ 1 ]-message_v1 ).
    cl_abap_unit_assert=>assert_equals( exp = `free`
                                        act = lt_ret[ 2 ]-message ).

  ENDMETHOD.

  METHOD test_info.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->info( `Test info` ).

    DATA(lt_msg) = lo_log->to_msg( ).

    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_msg ) ).
    cl_abap_unit_assert=>assert_equals( exp = `I` act = lt_msg[ 1 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `Test info` act = lt_msg[ 1 ]-text ).

  ENDMETHOD.

  METHOD test_error.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->error( `Something failed` ).

    DATA(lt_msg) = lo_log->to_msg( ).

    cl_abap_unit_assert=>assert_equals( exp = `E` act = lt_msg[ 1 ]-type ).

  ENDMETHOD.

  METHOD test_warning.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->warning( `Be careful` ).

    DATA(lt_msg) = lo_log->to_msg( ).

    cl_abap_unit_assert=>assert_equals( exp = `W` act = lt_msg[ 1 ]-type ).

  ENDMETHOD.

  METHOD test_success.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->success( `All good` ).

    DATA(lt_msg) = lo_log->to_msg( ).

    cl_abap_unit_assert=>assert_equals( exp = `S` act = lt_msg[ 1 ]-type ).

  ENDMETHOD.

  METHOD test_chaining.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->info( `Step 1`
      )->info( `Step 2`
      )->error( `Step 3` ).

    cl_abap_unit_assert=>assert_equals( exp = 3 act = lo_log->count( ) ).

  ENDMETHOD.

  METHOD test_has_error.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->info( `OK` )->error( `Fail` ).

    cl_abap_unit_assert=>assert_true( lo_log->has_error( ) ).

    " an abort or exit message is an error too
    DATA(lo_abort) = NEW zabaputil_cl_util_util_log( ).
    lo_abort->add( VALUE zabaputil_cl_util_util_context=>ty_s_msg( type = `A` text = `Abort` ) ).
    cl_abap_unit_assert=>assert_true( lo_abort->has_error( ) ).
    DATA(lo_exit) = NEW zabaputil_cl_util_util_log( ).
    lo_exit->add( VALUE zabaputil_cl_util_util_context=>ty_s_msg( type = `X` text = `Exit` ) ).
    cl_abap_unit_assert=>assert_true( lo_exit->has_error( ) ).

  ENDMETHOD.

  METHOD test_type_lower_case.

    " a type in lower case counts as in to_otlp( ) and to_prometheus( ):
    " the same message was an error there and none here
    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    INSERT VALUE #( type = `w` text = `Careful` ) INTO TABLE lo_log->mt_log.
    cl_abap_unit_assert=>assert_true( lo_log->has_warning( ) ).
    cl_abap_unit_assert=>assert_false( lo_log->has_error( ) ).

    INSERT VALUE #( type = `e` text = `Fail` ) INTO TABLE lo_log->mt_log.
    cl_abap_unit_assert=>assert_true( lo_log->has_error( ) ).
    cl_abap_unit_assert=>assert_true( lo_log->has_warning( ) ).

    DATA(lo_abort) = NEW zabaputil_cl_util_util_log( ).
    INSERT VALUE #( type = `a` text = `Abort` ) INTO TABLE lo_abort->mt_log.
    cl_abap_unit_assert=>assert_true( lo_abort->has_error( ) ).

    " an information and an unknown type are neither
    DATA(lo_info) = NEW zabaputil_cl_util_util_log( ).
    INSERT VALUE #( type = `i` text = `OK` ) INTO TABLE lo_info->mt_log.
    INSERT VALUE #( type = `` text = `OK` ) INTO TABLE lo_info->mt_log.
    cl_abap_unit_assert=>assert_false( lo_info->has_warning( ) ).

  ENDMETHOD.

  METHOD test_has_no_error.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->info( `OK` )->success( `Done` ).

    cl_abap_unit_assert=>assert_false( lo_log->has_error( ) ).

  ENDMETHOD.

  METHOD test_count.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).

    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_log->count( ) ).

    lo_log->info( `One` )->info( `Two` ).

    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_log->count( ) ).

  ENDMETHOD.

  METHOD test_clear.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->info( `One` )->info( `Two` )->clear( ).

    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_log->count( ) ).

  ENDMETHOD.

  METHOD test_to_msg.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->info( `A` )->error( `B` ).

    DATA(lt_msg) = lo_log->to_msg( ).

    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_msg ) ).
    cl_abap_unit_assert=>assert_equals( exp = `A` act = lt_msg[ 1 ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = `B` act = lt_msg[ 2 ]-text ).

  ENDMETHOD.

  METHOD test_to_string.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->info( `Hello` )->error( `World` ).

    DATA(lv_str) = lo_log->to_string( ).

    cl_abap_unit_assert=>assert_true( xsdbool( lv_str CS `[I] Hello` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_str CS `[E] World` ) ).

  ENDMETHOD.

  METHOD test_to_xlsx.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->info( `Hello` )->error( `World` ).

    DATA(lt_files) = zabaputil_cl_util_util_context=>zip_unpack( lo_log->to_xlsx( ) ).
    DATA(lv_sheet) = zabaputil_cl_util_util_context=>conv_get_string_by_xstring(
                         lt_files[ name = `xl/worksheets/sheet1.xml` ]-content ).

    cl_abap_unit_assert=>assert_true( xsdbool( lv_sheet CS `>Hello<` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_sheet CS `>World<` ) ).

  ENDMETHOD.

  METHOD test_add_cx.

    TRY.
        DATA(lv_val) = 1 / 0 ##NEEDED.
      CATCH cx_root INTO DATA(lx).
        DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
        lo_log->add( lx ).
    ENDTRY.

    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_log->count( ) ).
    cl_abap_unit_assert=>assert_true( lo_log->has_error( ) ).

  ENDMETHOD.

  METHOD test_to_otlp.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    " a message as an application log hands it over, with its time stamp
    " and meta data
    INSERT VALUE #( text       = `Order "4711" failed`
                    id         = `ZMSG`
                    no         = `012`
                    type       = `E`
                    v1         = `4711`
                    timestampl = '20240101120000.1234567'
                    t_meta     = VALUE #( ( n = `plant` v = `1000` ) ) ) INTO TABLE lo_log->mt_log.

    cl_abap_unit_assert=>assert_equals(
        exp = `{"resourceLogs":[{"resource":{"attributes":[` &&
              `{"key":"service.name","value":{"stringValue":"orders"}}]},` &&
              `"scopeLogs":[{"scope":{"name":"log"},"logRecords":[` &&
              `{"timeUnixNano":"1704110400123456700","severityNumber":17,"severityText":"ERROR",` &&
              `"body":{"stringValue":"Order \"4711\" failed"},"attributes":[` &&
              `{"key":"message.type","value":{"stringValue":"E"}},` &&
              `{"key":"message.id","value":{"stringValue":"ZMSG"}},` &&
              `{"key":"message.number","value":{"stringValue":"012"}},` &&
              `{"key":"message.v1","value":{"stringValue":"4711"}},` &&
              `{"key":"plant","value":{"stringValue":"1000"}}]}]}]}]}`
        act = lo_log->to_otlp( service_name = `orders` ) ).

  ENDMETHOD.

  METHOD test_to_otlp_empty.

    " an empty log is a valid payload without records
    cl_abap_unit_assert=>assert_equals(
        exp = `{"resourceLogs":[{"resource":{"attributes":[` &&
              `{"key":"service.name","value":{"stringValue":"abap"}}]},` &&
              `"scopeLogs":[{"scope":{"name":"log"},"logRecords":[]}]}]}`
        act = NEW zabaputil_cl_util_util_log( )->to_otlp( ) ).

    " every severity, and a time for a message that has none
    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->info( `i` )->success( `s` )->warning( `w` )->error( `e` ).
    DATA(lv_json) = lo_log->to_otlp( ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_json CS `"severityNumber":9,"severityText":"INFO"` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_json CS `"severityNumber":13,"severityText":"WARN"` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_json CS `"severityNumber":17,"severityText":"ERROR"` ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( lv_json CS `"timeUnixNano":"0"` ) ).

  ENDMETHOD.

  METHOD test_to_prometheus.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).
    lo_log->info( `a` )->error( `b` )->error( `c` )->warning( `d` ).

    cl_abap_unit_assert=>assert_equals(
        exp = |# HELP abap_log_messages Messages of the log by message type\n| &&
              |# TYPE abap_log_messages gauge\n| &&
              |abap_log_messages\{type="S"\} 0\n| &&
              |abap_log_messages\{type="I"\} 1\n| &&
              |abap_log_messages\{type="W"\} 1\n| &&
              |abap_log_messages\{type="E"\} 2\n| &&
              |abap_log_messages\{type="A"\} 0\n| &&
              |abap_log_messages\{type="X"\} 0\n|
        act = lo_log->to_prometheus( ) ).

    " labels on every sample, the value escaped
    DATA(lv_text) = lo_log->to_prometheus( metric  = `job:messages`
                                           t_label = VALUE #( ( n = `job` v = `nightly "run"` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_text CS `job:messages{type="E",job="nightly \"run\""} 2` ) ).

  ENDMETHOD.

  METHOD test_prometheus_names.

    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).

    TRY.
        lo_log->to_prometheus( metric = `1st-metric` ).
        cl_abap_unit_assert=>fail( `a name starting with a digit passed` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_metric).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_metric->get_text( ) CS `no metric name` ) ).
    ENDTRY.

    TRY.
        lo_log->to_prometheus( t_label = VALUE #( ( n = `type` v = `x` ) ) ).
        cl_abap_unit_assert=>fail( `the label type was taken twice` ).
      CATCH zabaputil_cx_util_util_error INTO DATA(lx_label).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_label->get_text( ) CS `no label name` ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.


" one call per method with literal arguments and the value it returns:
" the API pages take the call of a method from here
CLASS ltcl_hunt_f DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS to_csv FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_hunt_f IMPLEMENTATION.

  METHOD to_csv.

    " an empty log is the header row alone, a message one more row
    DATA(lo_log) = NEW zabaputil_cl_util_util_log( ).

    cl_abap_unit_assert=>assert_equals( exp = `TEXT;ID;NO;TYPE;V1;V2;V3;V4;TIMESTAMPL;T_META`
                                        act = lo_log->to_csv( ) ).

    lo_log->info( `Saved` ).

    cl_abap_unit_assert=>assert_true( xsdbool( lo_log->to_csv( ) CS `Saved;;;I;` ) ).

  ENDMETHOD.

ENDCLASS.
