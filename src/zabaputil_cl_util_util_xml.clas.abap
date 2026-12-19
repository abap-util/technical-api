CLASS zabaputil_cl_util_util_xml DEFINITION
  PUBLIC FINAL
  CREATE PROTECTED.

  PUBLIC SECTION.

    "! Creates the root node of a new XML document
    "! @parameter result | the root node: it has no name and is not written itself, only the elements added below it
    CLASS-METHODS factory
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_util_xml.

    "! Creates a node; use factory for a document
    METHODS constructor.

    " One node below this one. Its attributes are p, then a = v; an
    " attribute name set twice (in p, by a, or by a later p( )) keeps the
    " last value - XML allows each name once per element. Attributes are
    " written in the order of their names, not in the order they were set,
    " and one with an empty value is left out. The value `X` (abap_true) is
    " written as `true`: the builder targets UI5 XML views, where a flag is
    " a boolean - a literal `X` cannot be written through it
    "! Adds a child element and returns the child.
    "! Never raises. An attribute name set twice keeps the last value;
    "! attributes are written in the order of their names, not as they
    "! were set. Values are escaped for XML, names are written as given.
    "! An element has attributes and children, no text of its own.
    "! @parameter n      | the name of the element, without the namespace prefix; written as given, not checked
    "! @parameter ns     | the namespace prefix, written as ns:name; empty: no prefix
    "! @parameter a      | the name of one attribute, set after those of p; empty: no attribute of its own, v is ignored
    "! @parameter v      | the value of the attribute a; an empty value leaves the attribute out, X is written as true
    "! @parameter p      | more attributes, one per row with the name in n and the value in v; set before a
    "! @parameter result | the new child, to go on below it
    METHODS __
      IMPORTING
        n             TYPE clike
        ns            TYPE clike                           OPTIONAL
        a             TYPE clike                           OPTIONAL
        v             TYPE clike                           OPTIONAL
        p             TYPE zabaputil_cl_util_util_context=>ty_t_name_value OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_util_xml.

    "! Adds a child element and returns the current node.
    "! Never raises. An attribute name set twice keeps the last value;
    "! attributes are written in the order of their names. The child
    "! itself is reached with n_prev( ).
    "! @parameter n      | the name of the element, without the namespace prefix; written as given, not checked
    "! @parameter ns     | the namespace prefix, written as ns:name; empty: no prefix
    "! @parameter a      | the name of one attribute, set after those of p; empty: no attribute of its own, v is ignored
    "! @parameter v      | the value of the attribute a; an empty value leaves the attribute out, X is written as true
    "! @parameter p      | more attributes, one per row with the name in n and the value in v; set before a
    "! @parameter result | the current node, not the new child - the next call adds a sibling of the child
    METHODS _
      IMPORTING
        n             TYPE clike
        ns            TYPE clike                           OPTIONAL
        a             TYPE clike                           OPTIONAL
        v             TYPE clike                           OPTIONAL
        p             TYPE zabaputil_cl_util_util_context=>ty_t_name_value OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_util_xml.

    "! Adds a child element if the condition is true and returns the current node.
    "! Never raises.
    "! @parameter when   | abap_true adds the child; every other value adds nothing
    "! @parameter n      | the name of the element, without the namespace prefix; written as given, not checked
    "! @parameter ns     | the namespace prefix, written as ns:name; empty: no prefix
    "! @parameter a      | the name of one attribute, set after those of p; empty: no attribute of its own, v is ignored
    "! @parameter v      | the value of the attribute a; an empty value leaves the attribute out, X is written as true
    "! @parameter p      | more attributes, one per row with the name in n and the value in v; set before a
    "! @parameter result | the current node, whether the child was added or not
    METHODS _if
      IMPORTING
        when          TYPE abap_bool
        n             TYPE clike
        ns            TYPE clike                           OPTIONAL
        a             TYPE clike                           OPTIONAL
        v             TYPE clike                           OPTIONAL
        p             TYPE zabaputil_cl_util_util_context=>ty_t_name_value OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_util_xml.

    "! Adds a child element if the condition is true and returns the child, else the current node.
    "! Never raises.
    "! @parameter when   | abap_true adds the child; every other value adds nothing
    "! @parameter n      | the name of the element, without the namespace prefix; written as given, not checked
    "! @parameter ns     | the namespace prefix, written as ns:name; empty: no prefix
    "! @parameter a      | the name of one attribute, set after those of p; empty: no attribute of its own, v is ignored
    "! @parameter v      | the value of the attribute a; an empty value leaves the attribute out, X is written as true
    "! @parameter p      | more attributes, one per row with the name in n and the value in v; set before a
    "! @parameter result | the new child when it was added, else the current node - the chain goes on one level deeper or not
    METHODS __if
      IMPORTING
        when          TYPE abap_bool
        n             TYPE clike
        ns            TYPE clike                           OPTIONAL
        a             TYPE clike                           OPTIONAL
        v             TYPE clike                           OPTIONAL
        p             TYPE zabaputil_cl_util_util_context=>ty_t_name_value OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_util_xml.

    "! Sets an attribute of the current node.
    "! Never raises: the name is written as given, the value is escaped
    "! for XML.
    "! @parameter n      | the name of the attribute; a name the node has already gets the new value
    "! @parameter v      | the value; an empty value leaves the attribute out when the node is written, X is written as true
    "! @parameter result | the current node, to chain the next call
    METHODS p
      IMPORTING
        n             TYPE clike
        v             TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_util_xml.

    "! Returns the parent node, or the ancestor with the name given.
    "! Never raises: a name no ancestor has ends at the root node.
    "! @parameter name   | the element name of an ancestor, without prefix and in its exact case; empty: the direct parent
    "! @parameter result | the nearest ancestor of that name - the root node when none has it, and for the root node itself
    METHODS n
      IMPORTING
        name          TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_util_xml.

    "! Returns the node that was added last
    "! @parameter result | the element added last anywhere in the document, by whatever node; not bound when none was added yet
    METHODS n_prev
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_util_xml.

    "! Returns the root node
    "! @parameter result | the root node factory( ) made, from every node of the document
    METHODS n_root
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_util_xml.

    "! Renders the node, or the whole document, as XML text.
    "! Never raises. An attribute with an empty value is left out and the
    "! value X is written as true; an element without children is closed
    "! in its own tag. Without indent every opening tag has a blank in
    "! front.
    "! @parameter from_root | abap_true renders the whole document, abap_false only this node with what is below it
    "! @parameter indent    | abap_true puts every tag on a line of its own, two blanks per level; abap_false gives one line
    "! @parameter result    | the XML text, without an XML declaration; empty when there is no element to write
    METHODS stringify
      IMPORTING
        from_root     TYPE abap_bool DEFAULT abap_true
        indent        TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

    DATA mv_name   TYPE string.
    DATA mv_ns     TYPE string.
    DATA mt_prop   TYPE SORTED TABLE OF zabaputil_cl_util_util_context=>ty_s_name_value WITH NON-UNIQUE KEY n.

    DATA mo_root   TYPE REF TO zabaputil_cl_util_util_xml.
    DATA mo_previous TYPE REF TO zabaputil_cl_util_util_xml.
    DATA mo_parent TYPE REF TO zabaputil_cl_util_util_xml.
    DATA mt_child  TYPE STANDARD TABLE OF REF TO zabaputil_cl_util_util_xml WITH DEFAULT KEY.

    METHODS xml_get_parts
      CHANGING
        ct_parts TYPE string_table.

    METHODS xml_get_parts_indent
      IMPORTING
        iv_depth TYPE i DEFAULT 0
      CHANGING
        ct_parts TYPE string_table.

  PRIVATE SECTION.

    " sets an attribute: a name that is there already gets the new value
    " instead of a second entry - two of them made the element invalid XML,
    " and the XMLView parser refused the whole view
    METHODS prop_set
      IMPORTING
        n TYPE clike
        v TYPE clike.

ENDCLASS.


CLASS zabaputil_cl_util_util_xml IMPLEMENTATION.

  METHOD constructor.

  ENDMETHOD.

  METHOD factory.

    CREATE OBJECT result.

    result->mo_root   = result.
    result->mo_parent = result.

  ENDMETHOD.

  METHOD __.

    DATA lo_child TYPE REF TO zabaputil_cl_util_util_xml.
    DATA temp29 LIKE LINE OF p.
    DATA lr_prop LIKE REF TO temp29.
    CREATE OBJECT lo_child TYPE zabaputil_cl_util_util_xml.
    lo_child->mv_name   = n.
    lo_child->mv_ns     = ns.
    LOOP AT p REFERENCE INTO lr_prop.
      lo_child->prop_set( n = lr_prop->n
                          v = lr_prop->v ).
    ENDLOOP.
    IF a IS NOT INITIAL.
      lo_child->prop_set( n = a
                          v = v ).
    ENDIF.
    lo_child->mo_parent = me.
    lo_child->mo_root   = mo_root.
    INSERT lo_child INTO TABLE mt_child.

    mo_root->mo_previous = lo_child.
    result = lo_child.

  ENDMETHOD.

  METHOD _.

    result = me.
    __( n  = n
        ns = ns
        a  = a
        v  = v
        p  = p ).

  ENDMETHOD.

  METHOD _if.

    IF when = abap_true.
      __( n  = n
          ns = ns
          a  = a
          v  = v
          p  = p ).
    ENDIF.
    result = me.

  ENDMETHOD.

  METHOD __if.

    IF when = abap_true.
      result = __( n  = n
                   ns = ns
                   a  = a
                   v  = v
                   p  = p ).
    ELSE.
      result = me.
    ENDIF.

  ENDMETHOD.

  METHOD p.

    prop_set( n = n
              v = v ).
    result = me.

  ENDMETHOD.

  METHOD prop_set.

    " typed like the key component, so the DELETE uses the sorted key
    DATA temp30 TYPE string.
    DATA lv_n LIKE temp30.
    DATA temp31 TYPE zabaputil_cl_util_util_context=>ty_s_name_value.
    temp30 = n.
    lv_n = temp30.

    DELETE mt_prop WHERE n = lv_n.
    CLEAR temp31.
    temp31-n = lv_n.
    temp31-v = v.
    INSERT temp31 INTO TABLE mt_prop.

  ENDMETHOD.

  METHOD n.

    IF name IS INITIAL.
      result = mo_parent.
      RETURN.
    ENDIF.

    IF mo_parent->mv_name = name.
      result = mo_parent.
    ELSEIF me = mo_root.
      result = me.
    ELSE.
      result = mo_parent->n( name ).
    ENDIF.

  ENDMETHOD.

  METHOD n_prev.

    result = mo_root->mo_previous.

  ENDMETHOD.

  METHOD n_root.

    result = mo_root.

  ENDMETHOD.

  METHOD stringify.

    DATA lt_parts TYPE string_table.
    IF indent = abap_true.
      IF from_root = abap_true.
        mo_root->xml_get_parts_indent( CHANGING ct_parts = lt_parts ).
      ELSE.
        xml_get_parts_indent( CHANGING ct_parts = lt_parts ).
      ENDIF.
      result = concat_lines_of( table = lt_parts sep = |\n| ).
    ELSE.
      IF from_root = abap_true.
        mo_root->xml_get_parts( CHANGING ct_parts = lt_parts ).
      ELSE.
        xml_get_parts( CHANGING ct_parts = lt_parts ).
      ENDIF.
      result = concat_lines_of( lt_parts ).
    ENDIF.

  ENDMETHOD.

  METHOD xml_get_parts.
      DATA lr_root LIKE LINE OF mt_child.
    DATA temp32 TYPE string.
    DATA lv_tmp2 LIKE temp32.
    DATA temp33 TYPE string.
    DATA val TYPE string.
    DATA row LIKE LINE OF mt_prop.
      DATA temp1 TYPE string.
    DATA lv_tmp3 LIKE temp33.
      DATA temp34 LIKE LINE OF ct_parts.
    DATA temp35 LIKE LINE OF ct_parts.
    DATA lr_child LIKE LINE OF mt_child.
    DATA temp36 LIKE LINE OF ct_parts.

    IF mv_name IS INITIAL.
      LOOP AT mt_child INTO lr_root.
        lr_root->xml_get_parts( CHANGING ct_parts = ct_parts ).
      ENDLOOP.
      RETURN.
    ENDIF.

    IF mv_ns <> ``.
      temp32 = |{ mv_ns }:|.
    ELSE.
      CLEAR temp32.
    ENDIF.
    lv_tmp2 = temp32.
    val = ``.
    LOOP AT mt_prop INTO row WHERE v <> ``.
      IF row-v = abap_true.
        temp1 = `true`.
      ELSE.
        temp1 = row-v.
      ENDIF.
      val = |{ val } { row-n }="{ escape( val = temp1 format = zabaputil_cl_util_util_context=>cv_format_e_xml_attr ) }"|.
    ENDLOOP.
    temp33 = val.
    lv_tmp3 = temp33.

    IF mt_child IS INITIAL.
      temp34 = | <{ lv_tmp2 }{ mv_name }{ lv_tmp3 }/>|.
      INSERT temp34 INTO TABLE ct_parts.
      RETURN.
    ENDIF.

    temp35 = | <{ lv_tmp2 }{ mv_name }{ lv_tmp3 }>|.
    INSERT temp35 INTO TABLE ct_parts.

    LOOP AT mt_child INTO lr_child.
      lr_child->xml_get_parts( CHANGING ct_parts = ct_parts ).
    ENDLOOP.

    temp36 = |</{ lv_tmp2 }{ mv_name }>|.
    INSERT temp36 INTO TABLE ct_parts.

  ENDMETHOD.

  METHOD xml_get_parts_indent.
      DATA lr_root LIKE LINE OF mt_child.
    DATA lv_pad TYPE string.
    DATA temp37 TYPE string.
    DATA lv_ns LIKE temp37.
    DATA temp38 TYPE string.
    DATA val TYPE string.
    DATA row LIKE LINE OF mt_prop.
      DATA temp2 TYPE string.
    DATA lv_attr LIKE temp38.
      DATA temp39 LIKE LINE OF ct_parts.
    DATA temp40 LIKE LINE OF ct_parts.
    DATA lr_child LIKE LINE OF mt_child.
    DATA temp41 LIKE LINE OF ct_parts.

    IF mv_name IS INITIAL.
      LOOP AT mt_child INTO lr_root.
        lr_root->xml_get_parts_indent( EXPORTING iv_depth = iv_depth
                                       CHANGING  ct_parts = ct_parts ).
      ENDLOOP.
      RETURN.
    ENDIF.

    lv_pad  = repeat( val = ` ` occ = iv_depth * 2 ).
    IF mv_ns <> ``.
      temp37 = |{ mv_ns }:|.
    ELSE.
      CLEAR temp37.
    ENDIF.
    lv_ns = temp37.
    val = ``.
    LOOP AT mt_prop INTO row WHERE v <> ``.
      IF row-v = abap_true.
        temp2 = `true`.
      ELSE.
        temp2 = row-v.
      ENDIF.
      val = |{ val } { row-n }="{ escape( val = temp2 format = zabaputil_cl_util_util_context=>cv_format_e_xml_attr ) }"|.
    ENDLOOP.
    temp38 = val.
    lv_attr = temp38.

    IF mt_child IS INITIAL.
      temp39 = |{ lv_pad }<{ lv_ns }{ mv_name }{ lv_attr }/>|.
      INSERT temp39 INTO TABLE ct_parts.
      RETURN.
    ENDIF.

    temp40 = |{ lv_pad }<{ lv_ns }{ mv_name }{ lv_attr }>|.
    INSERT temp40 INTO TABLE ct_parts.

    LOOP AT mt_child INTO lr_child.
      lr_child->xml_get_parts_indent( EXPORTING iv_depth = iv_depth + 1
                                      CHANGING  ct_parts = ct_parts ).
    ENDLOOP.

    temp41 = |{ lv_pad }</{ lv_ns }{ mv_name }>|.
    INSERT temp41 INTO TABLE ct_parts.

  ENDMETHOD.

ENDCLASS.
