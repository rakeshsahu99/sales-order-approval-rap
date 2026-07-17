REPORT zr_salesorder_bulk_approve.

*&---------------------------------------------------------------------*
*& Demonstrates consuming the ZI_SalesOrder RAP BO programmatically
*& via EML, outside the OData/Fiori layer entirely — bulk-approves
*& every order currently sitting in 'PA' (Pending Approval).
*&---------------------------------------------------------------------*

START-OF-SELECTION.

  " 1. Find every order pending approval.
  SELECT order_id
    FROM zsalesorder
    WHERE status = 'PA'
    INTO TABLE @DATA(pending_orders).

  IF pending_orders IS INITIAL.
    WRITE: / 'No orders pending approval.'.
    RETURN.
  ENDIF.

  " 2. Execute the approve action on all of them in one EML call.
  MODIFY ENTITIES OF zi_salesorder
    ENTITY SalesOrder
    EXECUTE approve
    FROM VALUE #( FOR order IN pending_orders ( %key-OrderId = order-order_id ) )
    MAPPED   DATA(mapped)
    FAILED   DATA(failed)
    REPORTED DATA(reported).

  COMMIT ENTITIES.

  " 3. Report results.
  WRITE: / |Attempted: { lines( pending_orders ) }|,
         / |Succeeded: { lines( pending_orders ) - lines( failed-salesorder ) }|,
         / |Failed:    { lines( failed-salesorder ) }|.

  LOOP AT reported-salesorder INTO DATA(msg) WHERE %msg IS NOT INITIAL.
    WRITE: / msg-%msg->get_text( ).
  ENDLOOP.
