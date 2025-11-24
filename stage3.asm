// configuration
// r0 is player name
// r1 is a string such as "computer"
// NOT TO BE MODIFIED r2 is the max. number of matches to be chosen
// r3 will be whether the game is human-only or human vs. computer, 0 for human-only, 1 for human vs. computer
// r4 will store the remaining matches
// r9 is a temporary storage unit for anything
// ...
// for this assignment, only up to 7 matches may be removed
      mov r2, #7
// for stage 2 there is a computer player
//      mov r3, #1
startgame: mov r9, #entername
      str r9, .WriteString
      mov r0, #playername
      str r0, .ReadString
      b entermatchsticks

entername: .ASCIZ "Please enter your name: "
playername: .BLOCK 128
entermatchsticksprompt: .ASCIZ "Enter the initial number of matchsticks (10 - 100): \n"
entermatchsticks:
      mov r9, #entermatchsticksprompt
      str r9, .WriteString
      ldr r4, .InputNum
      cmp r4, #10
      blt entermatchsticks
      cmp r4, #100
      bgt entermatchsticks
printstartup:
      mov r9, #player1is
      str r9, .WriteString
      mov r9, r0
      str r9, .WriteString
      mov r9, #newline
      str r9, .WriteString
      mov r9, #matchesremaining
      str r9, .WriteString
      str r4, .WriteUnsignedNum
      mov r9, #newline
      str r9, .WriteString
      b handlehumanturn
player1is: .ASCIZ "player 1 is "
matchesremaining: .ASCIZ "Matches remaining: "
removehowmany: .ASCIZ "Remove how many ( 1 - "
removehowmany2: .ASCIZ ")? \n" 
comma: .ASCIZ ", "
newline: .ASCIZ "\n"
computerturnstring: .ASCIZ "Asu-chan's turn: \n"
itsadrawstring: .ASCIZ "It's a draw! \n"
youwinstring: .ASCIZ ", you win! You effing legend!! \n"
youlosestring: .ASCIZ ", you lose! You effing suck!! \n"
itsadraw:
      mov r9, #itsadrawstring
      str r9, .WriteString
      b endgame
playerwins:
      mov r9, r0
      str r9, .WriteString
      mov r9, #youwinstring
      str r9, .WriteString
      b endgame
playerloses:
      mov r9, r0
      str r9, .WriteString
      mov r9, #youlosestring
      str r9, .WriteString
      b endgame
playagainstring: .ASCIZ "Play again ( y / n )? \n"

// from here is less strings and more logic

handlehumanturn:
      mov r9, r0
      str r9, .WriteString
      mov r9, #comma
      str r9, .WriteString
      mov r9, #matchesremaining
      str r9, .WriteString
      mov r9, r4
      str r9, .WriteUnsignedNum
      mov r9, #newline
      str r9, .WriteString
      mov r9, #removehowmany
      str r9, .WriteString
// r4 stores the max. num. to remove in most cases
// r2 stores the remaining matches, which will eventually be less 
// than what's in r4
      cmp r2, r4
      beq setR8toR2
      cmp r2, r4
      blt setR8toR2
      cmp r2, r4
      bgt setR8toR4
setR8toR2:
      mov r8, r2
      b handlehumanturn2
setR8toR4:
      mov r8, r4
handlehumanturn2:
      mov r9, r8
      str r9, .WriteUnsignedNum
      mov r9, #removehowmany2
      str r9, .WriteString
      ldr r7, .InputNum
      cmp r7, #1
      blt handlehumanturn
      cmp r7, r8
      bgt handlehumanturn
// by now r7 holds a valid value to be subtracted
      sub r4, r4, r7
      cmp r4, #0
      beq itsadraw
      cmp r4, #1
      beq playerwins
handlecomputerturn:
      mov r9, #computerturnstring
      str r9, .WriteString
// r4 stores the max. num. to remove in most cases
// r2 stores the remaining matches, which will eventually be less 
// than what's in r4
      cmp r2, r4
      beq setR8toR2c
      cmp r2, r4
      blt setR8toR2c
      cmp r2, r4
      bgt setR8toR4c
setR8toR2c:
      mov r8, r2
      b handlecomputerturn2
setR8toR4c:
      mov r8, r4
handlecomputerturn2:
// generate a random number between 0 and r8-1, then add 1
      ldr r9, .Random
      sub r8, r8, #1
      and r8, r9, r8
      add r8, r8, #1
      sub r4, r4, r8
      cmp r4, #0
      beq itsadraw
      cmp r4, #1
      beq playerloses
      b handlehumanturn
endgame:
      mov r9, #playagainstring
      str r9, .WriteString
getkey: ldr r9, .LastKey
      cmp r9, #0
      beq getkey
      cmp r9, #89
      beq startgame
      cmp r9, #121
      beq startgame
      cmp r9, #78
      beq halte
      cmp r9, #110
      beq halte
// this doesn't ask again, but it leaves the question hanging
// until a valid key is pressed
      b getkey
halte: halt