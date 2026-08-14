#! /bin/bash
# Salon Appointment Scheduler Menu system

readonly PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"
readonly PSQL_NO_ALIGN="$(echo $PSQL | sed -e "s/-c$/--no-align -c/")"
# echo $PSQL_NO_ALIGN

readonly SALON_NAME="MY SALON"

echo -e "\n~~~~~ $SALON_NAME ~~~~~\n"

############################################################################
# Display Salon's Main Services Menu for customer input
# Arguments:
#   MESSAGE: Optional message to display when redisplaying menu to customer
############################################################################
function main_menu() {
  MAIN_MESSAGE="Welcome to My Salon, how can I help you?"
  if [[ $1 ]]; then
    MAIN_MESSAGE="$1"
  fi

  echo -e "$MAIN_MESSAGE\n"

  # get and display services menu
  generate_services_menu

  # get selection from user
  read SERVICE_ID_SELECTED

  # determine selection choice path
  case $SERVICE_ID_SELECTED in
    # [1-$NUM_OF_SERVICES] ) echo "Selected: $SERVICE_ID_SELECTED";;
    [1-$NUM_OF_SERVICES] ) make_appointment $SERVICE_ID_SELECTED;;
    * ) main_menu "I could not find that service. What would you like today?"
    ;;
  esac
}


############################################################################
# Attempt to generate menu items list from available Services for Main Menu
############################################################################
function generate_services_menu() {
  # build menu from existing services
  # SERVICES=""
  SERVICES="$($PSQL_NO_ALIGN "SELECT service_id, name FROM services;" | sed -e "s/|/,/")"  # ~~Need to somehow get rid of BAR~~
  # echo "${SERVICES[@]}"
  if [[ -z $SERVICES ]]; then
    echo -e "\nNo services available... Sorry!\n"
    exit
  fi

  NUM_OF_SERVICES=0

  # ISSUE: NUM_SERVICES update not available after loop due to while being in a subshell
  # echo "$SERVICES" | while IFS="," read S_ID S_NAME; do
  #   echo -e "$S_ID) $S_NAME"
  #   ((NUM_OF_SERVICES++))
  #   echo $NUM_OF_SERVICES
  # done

  # loop through the services and generate menu selection list, ie. "<id>) <name>"
  while IFS="," read S_ID S_NAME; do
    echo -e "$S_ID) $S_NAME"
    ((NUM_OF_SERVICES++))
    # echo $NUM_OF_SERVICES
  done <<< "$SERVICES"  # here-string operator
  # echo "Number of services: $NUM_OF_SERVICES"
  # MENU_MAX=$(($NUM_OF_SERVICES - 1))
}


##############################################################################################
# Attempt to make an appointment based on customer provided information for requested service
# Arguments:
#   SERVICE_ID_SELECTED: ID of selected Service
##############################################################################################
function make_appointment() {
  local SERVICE_ID_SELECTED=$1
  SERVICE_NAME="$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED;" | sed -e "s/^ *//" )"

  # echo "init appt menu..."
  # get phone number
  # CUSTOMER_PHONE=$(get_CUSTOMER_PHONE)
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  # echo "$CUSTOMER_PHONE"
  # check existing customer
  CUSTOMER="$($PSQL_NO_ALIGN "SELECT customer_id, name FROM customers WHERE phone = '$CUSTOMER_PHONE';" | sed -e "s/|/,/")"
  # if not existing, get customer name
  if [[ -z $CUSTOMER ]]; then
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME
    # add customer
    INSERT_CUSTOMER_RESULT="$($PSQL "INSERT INTO customers(phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME');")"
    # get customer id
    CUSTOMER_ID="$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE';")"
  else
    # echo "${CUSTOMER[@]}"
    # break out customer info to variables by creating an array -- Probably better way to handle this
    IFS=$"," read -r -a CUSTOMER <<< "${CUSTOMER[0]}"
    CUSTOMER_ID=${CUSTOMER[0]}
    # echo "Customer ID: $CUSTOMER_ID"
    CUSTOMER_NAME="${CUSTOMER[1]}"
    # echo "Customer Name: $CUSTOMER_NAME"
  fi
  # get appointment time
  echo -e "\nWhat time would you like your cut, $CUSTOMER_NAME?"
  read SERVICE_TIME
  # echo "$SERVICE_TIME"
  # check existing time
  # if exists, request new time

  # insert appointment
  INSERT_APPOINTMENT_RESULT="$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');")"

  # report successful appointment
  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
}

main_menu


# TODO: revisit handling for possible design refactor
# function ask_customer() {
#   QUESTION=$1

#   echo -e "\n$QUESTION"
#   read RESPONSE

#   echo "$RESPONSE"
# }

# function get_CUSTOMER_PHONE() {
#   CUSTOMER_PHONE
#   echo "prepping..."
#   ask_customer "What's your phone number?"
# }

# function make_appointment() {
#   local SERVICE_ID_SELECTED=$1

#   make_appointment $SERVICE_ID_SELECTED
# }
