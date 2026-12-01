#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -q -c"

MAIN_MENU() {
  echo -e "\nWelcome to My Salon!\n"
  echo "Here are the services we offer:"

  SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id;")

  while IFS='|' read -r ID NAME
  do
    if [[ -n $ID ]]
    then
      echo "$ID) $NAME"
    fi
  done <<< "$SERVICES"

  echo -e "\nWhich service would you like?"
  read SERVICE_ID_SELECTED

  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    echo -e "\nPlease select a valid service."
    MAIN_MENU
    return
  fi

  SERVICE_NAME=$($PSQL "
    SELECT name
    FROM services
    WHERE service_id = $SERVICE_ID_SELECTED;
  ")

  if [[ -z $SERVICE_NAME ]]
  then
    echo -e "\nPlease select a valid service."
    MAIN_MENU
    return
  fi

  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE

  CUSTOMER_PHONE_ESCAPED=${CUSTOMER_PHONE//\'/\'\'}

  CUSTOMER_ID=$($PSQL "
    SELECT customer_id
    FROM customers
    WHERE phone = '$CUSTOMER_PHONE_ESCAPED';
  ")

  if [[ -z $CUSTOMER_ID ]]
  then
    echo -e "\nI don't have a record for that phone number. What's your name?"
    read CUSTOMER_NAME

    CUSTOMER_NAME_ESCAPED=${CUSTOMER_NAME//\'/\'\'}

    CUSTOMER_ID=$($PSQL "
      INSERT INTO customers(name, phone)
      VALUES ('$CUSTOMER_NAME_ESCAPED', '$CUSTOMER_PHONE_ESCAPED')
      RETURNING customer_id;
    ")
  else
    CUSTOMER_NAME=$($PSQL "
      SELECT name
      FROM customers
      WHERE customer_id = $CUSTOMER_ID;
    ")
  fi

  echo -e "\nWhat time would you like your $SERVICE_NAME?"
  read SERVICE_TIME

  SERVICE_TIME_ESCAPED=${SERVICE_TIME//\'/\'\'}

  INSERT_RESULT=$($PSQL "
    INSERT INTO appointments(customer_id, service_id, time)
    VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME_ESCAPED')
    RETURNING appointment_id;
  ")

  if [[ -n $INSERT_RESULT ]]
  then
    echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
  else
    echo -e "\nSorry, your appointment could not be saved."
  fi
}

MAIN_MENU
