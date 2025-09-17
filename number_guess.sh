#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
SECRET=$(( $RANDOM % 1000 + 1 ))

GET_USERNAME(){
  echo -e "\nEnter your username:"
  read USERNAME

  USERNAME_CHARS=$(echo $USERNAME | wc -c)
  if [[ $USERNAME_CHARS -gt 22 ]]
  then
    echo -e "Username is too long, maximal length is 22 characters. Try again:"
    GET_USERNAME 
  fi
}


TRIES=1
GUESS=0

GUESSING_GAME(){

  read GUESS

  while [[ $GUESS =~ ^[+-]?[0-9]+$ && ! $GUESS -eq $SECRET ]]
  do
    TRIES=$(expr $TRIES + 1)
    if [[ $GUESS -gt $SECRET ]]
    then
      echo -e "\nIt's lower than that, guess again:"
      read GUESS
    elif [[ $GUESS -lt $SECRET ]]
    then
      echo -e "\nIt's higher than that, guess again:"
      read GUESS
    fi
  done

  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
      echo -e "\nThat is not an integer, guess again:"
      TRIES=$(expr $TRIES + 1)
      GUESSING_GAME
  fi

}



GET_USERNAME

USER=$($PSQL "SELECT username FROM users WHERE username = '$USERNAME'")

if [[ -z $USER ]]
then
  RESULT_INSERT_USER=$($PSQL "INSERT INTO users (username) VALUES ('$USERNAME')")
  echo -e "\nWelcome, $USERNAME! It looks like this is your first time here."

else
  PLAYED=$($PSQL "SELECT COUNT(*) FROM games INNER JOIN users USING(user_id) WHERE username = '$USERNAME'")
  BEST=$($PSQL "SELECT MIN(guessnr) FROM games INNER JOIN users USING(user_id) WHERE username = '$USERNAME'")
  echo -e "\nWelcome back, $USERNAME! You have played $PLAYED games, and your best game took $BEST guesses."
fi

echo -e "\nGuess the secret number between 1 and 1000:"
GUESSING_GAME

USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME'")
RESULT_INSERT_GAME=$($PSQL "INSERT INTO games (user_id, guessnr) VALUES ($USER_ID, $TRIES)")

echo -e "\nYou guessed it in $TRIES tries. The secret number was $SECRET. Nice job!"