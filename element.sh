#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# \d

if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
else

  if [[ "$1" =~ ^[0-9]+$ ]]
  then
    ELEMENTS=$($PSQL "
    SELECT E.atomic_number, E.symbol, E.name,
          P.atomic_mass, P.melting_point_celsius,
          P.boiling_point_celsius,
          T.type
    FROM elements E
    INNER JOIN properties P
    USING (atomic_number)
    INNER JOIN types T
    USING (type_id)
    WHERE E.atomic_number = $1
    ")
  else
    ELEMENTS=$($PSQL "
    SELECT E.atomic_number, E.symbol, E.name,
          P.atomic_mass, P.melting_point_celsius,
          P.boiling_point_celsius,
          T.type
    FROM elements E
    INNER JOIN properties P
    USING (atomic_number)
    INNER JOIN types T
    USING (type_id)
    WHERE E.symbol = '$1'
    OR E.name = '$1';
    ")
  fi
  

  ELEMENTS_SPACED=$(echo "$ELEMENTS" | sed 's/|/ /g')
  # echo $ELEMENTS_SPACED
  read ATOMIC_NUMBER SYMBOL NAME ATOMIC_MASS MELTING_POINT BOILING_POINT TYPE <<< "$ELEMENTS_SPACED"

  if [[ $ATOMIC_NUMBER ]]
  then
    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
  else
    echo "I could not find that element in the database."
  fi
fi
