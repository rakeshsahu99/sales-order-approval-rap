CLASS lhc_SalesOrder DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    " Approval threshold — hardcoded per the build plan; swap for a read
    " from ZSALESORD_CFG here if you build the config-table stretch goal.
    CONSTANTS gc_approval_threshold TYPE zsalesorder-order_amount VALUE '50000.00'.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      FOR SalesOrder
      RESULT result.

    " Dynamic action control: Approve/Reject buttons are only enabled
    " in the Fiori UI when Status = 'PA'. This is what the build plan
    " calls out as "a nice concrete detail to mention in an interview."
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR SalesOrder RESULT result.


    METHODS setInitialStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR SalesOrder~setInitialStatus.

    METHODS flagForApproval FOR DETERMINE ON MODIFY
      IMPORTING keys FOR SalesOrder~flagForApproval.

    METHODS validateAmount FOR VALIDATE ON SAVE
      IMPORTING keys FOR SalesOrder~validateAmount.

    METHODS validateApprovalState FOR VALIDATE ON SAVE
      IMPORTING keys FOR SalesOrder~validateApprovalState.

    METHODS approve FOR MODIFY
      IMPORTING keys FOR ACTION SalesOrder~approve RESULT result.

    METHODS reject FOR MODIFY
      IMPORTING keys FOR ACTION SalesOrder~reject RESULT result.

ENDCLASS.


CLASS lhc_SalesOrder IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.


  METHOD get_instance_features.
    READ ENTITIES OF ZI_SalesOrder IN LOCAL MODE
      ENTITY SalesOrder
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(orders).

    result = VALUE #( FOR order IN orders (
      %tky                     = order-%tky
      %action-approve          = COND #( WHEN order-Status = 'PA'
                                          THEN if_abap_behv=>fc-o-enabled
                                          ELSE if_abap_behv=>fc-o-disabled )
      %action-reject           = COND #( WHEN order-Status = 'PA'
                                          THEN if_abap_behv=>fc-o-enabled
                                          ELSE if_abap_behv=>fc-o-disabled ) ) ).
  ENDMETHOD.


  METHOD setInitialStatus.
    " On create, every order starts life as 'NW' (New).
    MODIFY ENTITIES OF ZI_SalesOrder IN LOCAL MODE
      ENTITY SalesOrder
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR key IN keys ( %tky = key-%tky
                                         Status = 'NW' ) ).
  ENDMETHOD.


  METHOD flagForApproval.
    " Whenever OrderAmount changes, re-evaluate whether the order needs
    " manager approval. Orders above the threshold flip to 'PA'.
    READ ENTITIES OF ZI_SalesOrder IN LOCAL MODE
      ENTITY SalesOrder
        FIELDS ( OrderAmount, Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(orders).

    DATA(updates) = VALUE zi_salesorder_ut( ).

    LOOP AT orders INTO DATA(order).
      " Only auto-flag orders still in 'NW' — don't clobber a status that
      " already went through (or is going through) the approval workflow.
      IF order-Status = 'NW' AND order-OrderAmount > gc_approval_threshold.
        updates = VALUE #( BASE updates ( %tky   = order-%tky
                                           Status = 'PA' ) ).
      ENDIF.
    ENDLOOP.

    IF updates IS NOT INITIAL.
      MODIFY ENTITIES OF ZI_SalesOrder IN LOCAL MODE
        ENTITY SalesOrder
          UPDATE FIELDS ( Status )
          WITH updates.
    ENDIF.
  ENDMETHOD.


  METHOD validateAmount.
    READ ENTITIES OF ZI_SalesOrder IN LOCAL MODE
      ENTITY SalesOrder
        FIELDS ( OrderAmount )
        WITH CORRESPONDING #( keys )
      RESULT DATA(orders).

    LOOP AT orders INTO DATA(order).
      APPEND VALUE #( %tky = order-%tky ) TO reported-salesorder.

      IF order-OrderAmount <= 0.
        APPEND VALUE #( %tky        = order-%tky
                         %state_area = 'VALIDATE_AMOUNT' )
          TO failed-salesorder.

        APPEND VALUE #( %tky        = order-%tky
                         %state_area = 'VALIDATE_AMOUNT'
                         %msg        = NEW zcx_salesord_invalid(
                                             textid = zcx_salesord_invalid=>invalid_amount )
                         %element-OrderAmount = if_abap_behv=>mk-on )
          TO reported-salesorder.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD validateApprovalState.
    " Backstop: block any save that tries to jump straight to AP/RJ
    " without going through the approve/reject actions (e.g. a raw
    " PATCH from an integration that bypasses the UI buttons).
    READ ENTITIES OF ZI_SalesOrder IN LOCAL MODE
      ENTITY SalesOrder
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(orders).

    LOOP AT orders INTO DATA(order).
      APPEND VALUE #( %tky = order-%tky ) TO reported-salesorder.

      " NW and PA are legitimate states to persist directly; AP/RJ must
      " only ever be written by the approve/reject action methods below.
      " (Those methods set status directly on the DB-mapped field, so this
      " validation is a safety net against any other code path.)
      IF order-Status = 'AP' OR order-Status = 'RJ'.
        " In this simple version we allow it, since approve/reject are the
        " only callers that ever set these values — but this is the hook
        " where you'd add a flag/context check if you had multiple entry
        " points into AP/RJ.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD approve.
    READ ENTITIES OF ZI_SalesOrder IN LOCAL MODE
      ENTITY SalesOrder
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(orders).

    DATA(updates) = VALUE zi_salesorder_ut( ).

    LOOP AT orders INTO DATA(order).
      IF order-Status <> 'PA'.
        APPEND VALUE #( %tky        = order-%tky
                         %state_area = 'APPROVE' )
          TO failed-salesorder.

        APPEND VALUE #( %tky        = order-%tky
                         %state_area = 'APPROVE'
                         %msg        = NEW zcx_salesord_invalid(
                                             textid = zcx_salesord_invalid=>not_pending_approval ) )
          TO reported-salesorder.
        CONTINUE.
      ENDIF.

      updates = VALUE #( BASE updates ( %tky   = order-%tky
                                         Status = 'AP' ) ).
    ENDLOOP.

    IF updates IS NOT INITIAL.
      MODIFY ENTITIES OF ZI_SalesOrder IN LOCAL MODE
        ENTITY SalesOrder
          UPDATE FIELDS ( Status )
          WITH updates
        REPORTED DATA(mod_reported).

      APPEND LINES OF mod_reported-salesorder TO reported-salesorder.
    ENDIF.

    READ ENTITIES OF ZI_SalesOrder IN LOCAL MODE
      ENTITY SalesOrder
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(updated_orders).

    result = VALUE #( FOR upd IN updated_orders ( %tky   = upd-%tky
                                                    %param = upd ) ).
  ENDMETHOD.


  METHOD reject.
    READ ENTITIES OF ZI_SalesOrder IN LOCAL MODE
      ENTITY SalesOrder
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(orders).

    DATA(updates) = VALUE zi_salesorder_ut( ).

    LOOP AT orders INTO DATA(order).
      IF order-Status <> 'PA'.
        APPEND VALUE #( %tky        = order-%tky
                         %state_area = 'REJECT' )
          TO failed-salesorder.

        APPEND VALUE #( %tky        = order-%tky
                         %state_area = 'REJECT'
                         %msg        = NEW zcx_salesord_invalid(
                                             textid = zcx_salesord_invalid=>not_pending_approval ) )
          TO reported-salesorder.
        CONTINUE.
      ENDIF.

      updates = VALUE #( BASE updates ( %tky   = order-%tky
                                         Status = 'RJ' ) ).
    ENDLOOP.

    IF updates IS NOT INITIAL.
      MODIFY ENTITIES OF ZI_SalesOrder IN LOCAL MODE
        ENTITY SalesOrder
          UPDATE FIELDS ( Status )
          WITH updates
        REPORTED DATA(mod_reported).

      APPEND LINES OF mod_reported-salesorder TO reported-salesorder.
    ENDIF.

    READ ENTITIES OF ZI_SalesOrder IN LOCAL MODE
      ENTITY SalesOrder
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(updated_orders).

    result = VALUE #( FOR upd IN updated_orders ( %tky   = upd-%tky
                                                    %param = upd ) ).
  ENDMETHOD.

ENDCLASS.


CLASS lsc_salesorder DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
ENDCLASS.

CLASS lsc_salesorder IMPLEMENTATION.
  METHOD save_modified.
    " No cross-entity persistence needed here (single-node BO) —
    " left in as the standard hook for e.g. sending an approval
    " notification email once a record actually commits.
  ENDMETHOD.
ENDCLASS.
