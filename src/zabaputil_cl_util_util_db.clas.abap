CLASS zabaputil_cl_util_util_db DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "! Deletes the entries stored for a user and up to three handles.
    "! Never raises: nothing is deleted when no entry matches. All four
    "! keys are compared exactly, a key that is not supplied as empty.
    "! @parameter uname        | the user name the entries were saved under; not supplied is compared as empty, it does not mean every user
    "! @parameter handle       | the first handle, compared exactly; not supplied matches only entries saved with an empty handle
    "! @parameter handle2      | the second handle, compared exactly; not supplied is compared as empty
    "! @parameter handle3      | the third handle, compared exactly; not supplied is compared as empty
    "! @parameter check_commit | COMMIT WORK AND WAIT at the end - abap_false for a caller that must not commit
    CLASS-METHODS delete_by_handle
      IMPORTING
        uname        TYPE clike OPTIONAL
        handle       TYPE clike OPTIONAL
        handle2      TYPE clike OPTIONAL
        handle3      TYPE clike OPTIONAL
        check_commit TYPE abap_bool DEFAULT abap_true.

    "! Stores any data as XML under a user and up to three handles and returns the id of the entry.
    "! An entry with the same user and handles is overwritten and keeps
    "! its id. Raises when the data cannot be serialized or the database
    "! write fails.
    "! @parameter uname        | the user name to store under, at most 32 characters; not supplied is stored as empty
    "! @parameter handle       | the first handle, a free text of at most 32 characters that names the entry; not supplied is stored as empty
    "! @parameter handle2      | the second handle, at most 32 characters; not supplied is stored as empty
    "! @parameter handle3      | the third handle, at most 32 characters; not supplied is stored as empty
    "! @parameter data         | any data the transformation ID can serialize - an elementary value, a structure or an internal table
    "! @parameter check_commit | COMMIT WORK AND WAIT at the end - abap_false for a caller that must not commit
    "! @parameter result       | the id of the entry, 32 characters; the id it had before when an entry for these keys existed
    CLASS-METHODS save
      IMPORTING
        uname         TYPE clike OPTIONAL
        handle        TYPE clike OPTIONAL
        handle2       TYPE clike OPTIONAL
        handle3       TYPE clike OPTIONAL
        data          TYPE any
        check_commit  TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE string.

    "! Reads one entry by its id.
    "! Raises when no entry has this id and when the stored XML does not
    "! fit the type of result.
    "! @parameter id     | the id that save returned
    "! @parameter result | a variable of the type that was saved; cleared when the entry holds no data
    CLASS-METHODS load_by_id
      IMPORTING
        id            TYPE clike OPTIONAL
      EXPORTING
        VALUE(result) TYPE any.

    "! Reads the entry stored for a user and up to three handles.
    "! All four keys are compared exactly, a key that is not supplied as
    "! empty. Raises when no entry matches and when the stored XML does
    "! not fit the type of result.
    "! @parameter uname   | the user name the entry was saved under; not supplied is compared as empty
    "! @parameter handle  | the first handle, compared exactly; not supplied is compared as empty
    "! @parameter handle2 | the second handle, compared exactly; not supplied is compared as empty
    "! @parameter handle3 | the third handle, compared exactly; not supplied is compared as empty
    "! @parameter result  | a variable of the type that was saved; cleared when the entry holds no data
    CLASS-METHODS load_by_handle
      IMPORTING
        uname         TYPE clike OPTIONAL
        handle        TYPE clike OPTIONAL
        handle2       TYPE clike OPTIONAL
        handle3       TYPE clike OPTIONAL
      EXPORTING
        VALUE(result) TYPE any.

    TYPES ty_s_db TYPE zabaputil_t_91.
    TYPES ty_t_db TYPE STANDARD TABLE OF ty_s_db WITH DEFAULT KEY.

    " only supplied parameters filter the selection, initial values of
    " unsupplied parameters do not restrict the result
    "! Reads all entries that match a user and the handles given.
    "! Never raises. Without any parameter all entries of the table are
    "! read.
    "! @parameter uname   | the user name; filters only when supplied, then also with an empty value - not supplied reads every user
    "! @parameter handle  | the first handle, compared exactly; filters only when supplied
    "! @parameter handle2 | the second handle, compared exactly; filters only when supplied
    "! @parameter handle3 | the third handle, compared exactly; filters only when supplied
    "! @parameter result  | the rows as stored, with id, user and handles - data holds the XML, not the parsed data; empty when nothing matches
    CLASS-METHODS load_multi_by_handle
      IMPORTING
        uname         TYPE clike OPTIONAL
        handle        TYPE clike OPTIONAL
        handle2       TYPE clike OPTIONAL
        handle3       TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_db.

  PROTECTED SECTION.
  PRIVATE SECTION.

    " The id of a new row, derived from its handles - see save
    CLASS-METHODS get_id_by_handle
      IMPORTING
        is_db         TYPE ty_s_db
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.



CLASS zabaputil_cl_util_util_db IMPLEMENTATION.



  METHOD delete_by_handle.

    DATA temp13 TYPE string.
    DATA temp1 TYPE string.
    DATA temp2 TYPE string.
    DATA temp3 TYPE string.
    temp13 = handle3.
    temp1 = handle2.
    temp2 = handle.
    temp3 = uname.
    DELETE FROM zabaputil_t_91
        WHERE
           uname = temp3
            AND handle = temp2
            AND handle2 = temp1
            AND handle3 = temp13.

    IF check_commit = abap_true.
      COMMIT WORK AND WAIT.
    ENDIF.

  ENDMETHOD.


  METHOD load_by_handle.

    DATA lv_data TYPE zabaputil_t_91-data.
    DATA temp3 TYPE string.
    DATA temp4 TYPE string.
    DATA temp1 TYPE string.
    DATA temp2 TYPE string.
    temp3 = handle3.
    temp4 = handle2.
    temp1 = handle.
    temp2 = uname.
    SELECT SINGLE data
      FROM zabaputil_t_91 INTO lv_data
       WHERE
        uname = temp2
        AND handle = temp1
        AND handle2 = temp4
        AND handle3 = temp3                              "#EC WARNOK
      .                              "#EC CI_NOORDER
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_util_error
        EXPORTING
          val = `NO_ENTRY_FOR_HANDLE_EXISTS`.
    ENDIF.

    zabaputil_cl_util_util_context=>xml_parse(
      EXPORTING
        xml = lv_data
      IMPORTING
        any = result ).

  ENDMETHOD.


  METHOD load_multi_by_handle.

    DATA lr_uname   TYPE RANGE OF zabaputil_t_91-uname.
    DATA lr_handle  TYPE RANGE OF zabaputil_t_91-handle.
    DATA lr_handle2 TYPE RANGE OF zabaputil_t_91-handle2.
    DATA lr_handle3 TYPE RANGE OF zabaputil_t_91-handle3.
      DATA temp14 LIKE lr_uname.
      DATA temp15 LIKE LINE OF temp14.
      DATA temp16 LIKE lr_handle.
      DATA temp17 LIKE LINE OF temp16.
      DATA temp18 LIKE lr_handle2.
      DATA temp19 LIKE LINE OF temp18.
      DATA temp20 LIKE lr_handle3.
      DATA temp21 LIKE LINE OF temp20.

    IF uname IS SUPPLIED.
      CLEAR temp14.
      temp15-sign = `I`.
      temp15-option = `EQ`.
      temp15-low = uname.
      INSERT temp15 INTO TABLE temp14.
      lr_uname = temp14.
    ENDIF.
    IF handle IS SUPPLIED.
      CLEAR temp16.
      temp17-sign = `I`.
      temp17-option = `EQ`.
      temp17-low = handle.
      INSERT temp17 INTO TABLE temp16.
      lr_handle = temp16.
    ENDIF.
    IF handle2 IS SUPPLIED.
      CLEAR temp18.
      temp19-sign = `I`.
      temp19-option = `EQ`.
      temp19-low = handle2.
      INSERT temp19 INTO TABLE temp18.
      lr_handle2 = temp18.
    ENDIF.
    IF handle3 IS SUPPLIED.
      CLEAR temp20.
      temp21-sign = `I`.
      temp21-option = `EQ`.
      temp21-low = handle3.
      INSERT temp21 INTO TABLE temp20.
      lr_handle3 = temp20.
    ENDIF.

    SELECT * FROM zabaputil_t_91 INTO CORRESPONDING FIELDS OF TABLE result
      
      WHERE uname   IN lr_uname
        AND handle  IN lr_handle
        AND handle2 IN lr_handle2
        AND handle3 IN lr_handle3                          "#EC WARNOK
      ORDER BY PRIMARY KEY.

  ENDMETHOD.


  METHOD load_by_id.

    DATA lv_data TYPE zabaputil_t_91-data.
    DATA temp4 TYPE string.
    temp4 = id.
    SELECT SINGLE data
      FROM zabaputil_t_91 INTO lv_data
      WHERE id = temp4                                        "#EC WARNOK
      .
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_util_error
        EXPORTING
          val = |NO_ENTRY_FOR_ID_EXISTS: { id }|.
    ENDIF.

    zabaputil_cl_util_util_context=>xml_parse(
      EXPORTING
        xml = lv_data
      IMPORTING
        any = result ).

  ENDMETHOD.


  METHOD save.

    DATA lv_id TYPE zabaputil_t_91-id.
    DATA temp5 TYPE string.
    DATA temp6 TYPE string.
    DATA temp2 TYPE string.
    DATA temp3 TYPE string.
    DATA temp22 TYPE zabaputil_t_91.
    DATA ls_db LIKE temp22.
        DATA x TYPE REF TO cx_transformation_error.
    temp5 = handle3.
    temp6 = handle2.
    temp2 = handle.
    temp3 = uname.
    SELECT SINGLE id
      FROM zabaputil_t_91 INTO lv_id
       WHERE
        uname = temp3
        AND handle = temp2
        AND handle2 = temp6                              "#EC WARNOK
        AND handle3 = temp5 ##SUBRC_OK.                     "#EC CI_NOORDER

    CLEAR temp22.
    temp22-uname = uname.
    temp22-handle = handle.
    temp22-handle2 = handle2.
    temp22-handle3 = handle3.
    ls_db = temp22.
    " the declared static exception of xml_stringify (data it cannot
    " serialize) left save( ) as CX_SY_NO_HANDLER
    TRY.
        ls_db-data = zabaputil_cl_util_util_context=>xml_stringify( data ).
      CATCH cx_transformation_error INTO x.
        RAISE EXCEPTION TYPE zabaputil_cx_util_util_error
          EXPORTING val      = `DB_SAVE_FAILED - the data cannot be serialized`
                    previous = x.
    ENDTRY.

    " The table's key is the id alone, and nothing locks the handles: two
    " saves of the same handles running in parallel both found no row,
    " each inserted one under a random id, and from then on save and
    " load_by_handle picked either row - a lost update that looked like
    " random data. An id derived from the handles makes the second MODIFY
    " an update of the first. A row that already exists keeps its id
    IF lv_id IS NOT INITIAL.
      ls_db-id = lv_id.
    ELSE.
      ls_db-id = get_id_by_handle( ls_db ).
    ENDIF.

    MODIFY zabaputil_t_91 FROM ls_db.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_util_error
        EXPORTING
          val = `DB_SAVE_FAILED`.
    ENDIF.

    IF check_commit = abap_true.
      COMMIT WORK AND WAIT.
    ENDIF.

    result = ls_db-id.

  ENDMETHOD.


  METHOD get_id_by_handle.

    " each handle with its length in front, so that no two tuples give the
    " same text; SHA-256 in hex, its first 32 characters fill the id
    DATA lv_key TYPE string.
    DATA lv_hash TYPE string.
    lv_key = |{ strlen( is_db-uname ) }:{ is_db-uname }|
                && |{ strlen( is_db-handle ) }:{ is_db-handle }|
                && |{ strlen( is_db-handle2 ) }:{ is_db-handle2 }|
                && |{ strlen( is_db-handle3 ) }:{ is_db-handle3 }|.
    lv_hash = to_upper( zabaputil_cl_util_util_context=>hash_string( lv_key ) ).

    " no digest class answers: hash_string gives the text back - a random
    " id then, as before
    IF strlen( lv_hash ) = 64 AND lv_hash CO `0123456789ABCDEF`.
      result = lv_hash(32).
    ELSE.
      result = zabaputil_cl_util_util_context=>uuid_get_c32( ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
