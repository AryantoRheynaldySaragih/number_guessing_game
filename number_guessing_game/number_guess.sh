#!/bin/bash
# Number Guessing Game by Aryanto Rheynaldy Saragih

# PSQL variable untuk query database
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Prompt username (maks 22 karakter)
echo "Enter your username:"
read USERNAME
USERNAME=${USERNAME:0:22}  # Batasi username max 22 karakter

# Cek apakah user sudah ada di database
USER_DATA=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME';")

if [[ -z $USER_DATA ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Tambahkan user baru ke database
  $PSQL "INSERT INTO users(username) VALUES('$USERNAME');"
else
  IFS="|" read USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_DATA"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Generate secret number antara 1 dan 1000
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
GUESS_COUNT=0
echo "Guess the secret number between 1 and 1000:"

# Loop untuk menebak angka
while true
do
  read GUESS
  ((GUESS_COUNT++))

  # Validasi input integer
  if ! [[ $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  # Bandingkan tebakan dengan secret number
  if (( GUESS < SECRET_NUMBER )); then
    echo "It's higher than that, guess again:"
  elif (( GUESS > SECRET_NUMBER )); then
    echo "It's lower than that, guess again:"
  else
    echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"

    # Update statistik user
    if [[ -z $USER_ID ]]; then
      USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")
      $PSQL "UPDATE users SET games_played=1, best_game=$GUESS_COUNT WHERE user_id=$USER_ID;"
    else
      ((GAMES_PLAYED++))
      if [[ -z $BEST_GAME || $GUESS_COUNT -lt $BEST_GAME ]]; then
        BEST_GAME=$GUESS_COUNT
      fi
      $PSQL "UPDATE users SET games_played=$GAMES_PLAYED, best_game=$BEST_GAME WHERE user_id=$USER_ID;"
    fi

    break
  fi
done

# commit tambahan 1 untuk freeCodeCamp
# commit tambahan 2 untuk freeCodeCamp
# commit tambahan 3 untuk freeCodeCamp

