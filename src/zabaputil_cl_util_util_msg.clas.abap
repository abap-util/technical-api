CLASS zabaputil_cl_util_util_msg DEFINITION PUBLIC
  FINAL CREATE PUBLIC.
  PUBLIC SECTION.

    "! Text of the first message in any data
    "! @parameter val    | an exception object, a BAPIRET, SYMSG, BAL or T100 structure, a table of them or a text; initial or unbound holds no message
    "! @parameter val2   | read only when val gives no message at all
    "! @parameter result | empty when there is no message or the first one has no text
    CLASS-METHODS msg_get_text
      IMPORTING
        val           TYPE any
        val2          TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! Sets one message component by its name in a message structure.
    "! Never raises: an unknown name, a name in lower case and a value
    "! that is neither character-like, numeric nor hex leave the message
    "! as it is.
    "! @parameter name   | upper case: ID/MSGID/ARBGB, NO/NUMBER/MSGNO/TXTNR, TEXT/MESSAGE, TYPE/MSGTY/M_SEVERITY, V1/MSGV1/MESSAGE_V1 (to 4), TIME_STMP
    "! @parameter val    | the value of the component; a table, a structure or a reference is skipped
    "! @parameter is_msg | the message to start from; it is not changed
    "! @parameter result | is_msg with the one component set; equal to is_msg for an unknown name or a skipped value
    CLASS-METHODS msg_map
      IMPORTING
        name          TYPE clike
        val           TYPE data
        is_msg        TYPE zabaputil_cl_util_util_context=>ty_s_msg
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_util_context=>ty_s_msg.

    "! Reads the messages out of any data - exception, BAPIRET, SYMSG, BAL or T100 structure, table of them.
    "! An exception gives one message of type E with its text. A
    "! structure that is not initial gives one line even when none of its
    "! components is a message part - the text of that line is empty.
    "! @parameter val    | an exception object, a message structure, a table of them or a text; initial or unbound holds no message
    "! @parameter val2   | read only when val gives no message at all
    "! @parameter result | one line per message; empty when neither val nor val2 holds one
    CLASS-METHODS msg_get
      IMPORTING
        val           TYPE any
        val2          TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_util_context=>ty_t_msg.

    "! The message in the sy-msg fields
    "! @parameter result | one line with id, no, type and v1 to v4 from sy; its text is built only when sy-msgid and sy-msgno are set
    CLASS-METHODS msg_get_by_sy
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_util_context=>ty_t_msg.

    "! Reads all messages out of any data as one text, one line per message
    "! @parameter val    | an exception object, a message structure, a table of them or a text; initial or unbound holds no message
    "! @parameter val2   | read only when val gives no message at all
    "! @parameter result | each line is a hyphen, a blank and the text of one message; lines separated by a line feed; empty without a message
    CLASS-METHODS msg_get_collect
      IMPORTING
        val           TYPE any
        val2          TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.


" Every method hands over to the message methods of
" zabaputil_cl_util_util_context. This class used to carry a fork of them that had
" fallen behind: the RAP fail causes as a running number (1..11) instead of
" the codes IF_ABAP_BEHV=>T_FAIL_CAUSE holds (401, 404, 409, 423, ...), a
" structured value moved into a text without a check, %ELEMENT- that never
" matched - one implementation is kept, the one every consumer copies.
CLASS zabaputil_cl_util_util_msg IMPLEMENTATION.

  METHOD msg_get_text.

    result = zabaputil_cl_util_util_context=>msg_get_text( val  = val
                                                      val2 = val2 ).

  ENDMETHOD.

  METHOD msg_map.

    result = zabaputil_cl_util_util_context=>msg_map( name = name
                                                 val  = val
                                                 msg  = is_msg ).

  ENDMETHOD.

  METHOD msg_get.

    " a table of messages - zabaputil_cl_util_util_context=>msg_get returns one
    result = zabaputil_cl_util_util_context=>msg_get_t( val  = val
                                                   val2 = val2 ).

  ENDMETHOD.

  METHOD msg_get_by_sy.

    result = zabaputil_cl_util_util_context=>msg_get_by_sy( ).

  ENDMETHOD.

  METHOD msg_get_collect.

    result = zabaputil_cl_util_util_context=>msg_get_collect( val  = val
                                                         val2 = val2 ).

  ENDMETHOD.

ENDCLASS.
