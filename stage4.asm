// 
// configuration
//
// r0 is player name
// NOT TO BE MODIFIED r1 is the max. number of matches to be chosen
// r2 will store the remaining matches
// NOT TO BE MODIFIED r3 will store the pre-processor value for "red"
// NOT TO BE MODIFIED r4 will store the pre-processor value for "yellow"
// r12 is a temporary storage unit for anything
// ...

// for this assignment, only up to 7 matches may be removed
// matches are red and yellow 
      mov r1, #7
      mov r3, #.red
      mov r4, #.yellow

startgame: mov r12, #entername
      str r12, .WriteString
      mov r0, #playername
      str r0, .ReadString
      b entermatchsticks

// 
// strings 
// 
entername: .ASCIZ "Please enter your name: "
playername: .BLOCK 128
entermatchsticksprompt: .ASCIZ "Enter the initial number of matchsticks (10 - 100): \n"
entermatchsticks:
      mov r12, #entermatchsticksprompt
      str r12, .WriteString
      ldr r2, .InputNum
      cmp r2, #10
      blt entermatchsticks
      cmp r2, #100
      bgt entermatchsticks
printstartup:
      mov r12, #player1is
      str r12, .WriteString
      mov r12, r0
      str r12, .WriteString
      mov r12, #newline
      str r12, .WriteString
      mov r12, #matchesremaining
      str r12, .WriteString
      str r2, .WriteUnsignedNum
      mov r12, #newline
      str r12, .WriteString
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
      str r9, .ClearScreen
      mov r12, #itsadrawstring
      str r12, .WriteString
      b endgame
playerwins:
      mov r12, r0
      str r12, .WriteString
      mov r12, #youwinstring
      str r12, .WriteString
      b endgame
playerloses:
      mov r12, r0
      str r12, .WriteString
      mov r12, #youlosestring
      str r12, .WriteString
      b endgame
playagainstring: .ASCIZ "Play again ( y / n )? \n"

// 
// from here is less strings and more logic
// 
handlehumanturn:
      mov r12, r0
      str r12, .WriteString
      mov r12, #comma
      str r12, .WriteString
      mov r12, #matchesremaining
      str r12, .WriteString
      mov r12, r2
      str r12, .WriteUnsignedNum
      mov r12, #newline
      str r12, .WriteString
      mov r12, #removehowmany
      str r12, .WriteString
// r1 stores the max. num. to remove in most cases
// r2 stores the remaining matches, which will eventually be less 
// than what's in r1
      cmp r1, r2
      beq setR11toR1 // bl probably can't be used here because we are using cmp
      cmp r1, r2
      blt setR11toR1 // bl probably can't be used here because we are using cmp
      cmp r1, r2
      bgt setR11toR2 // bl probably can't be used here because we are using cmp
setR11toR1:
      mov r11, r1
      b handlehumanturn2
setR11toR2:
      mov r11, r2
handlehumanturn2:
      mov r12, r11
      str r12, .WriteUnsignedNum
      mov r12, #removehowmany2
      str r12, .WriteString
      ldr r10, .InputNum
      cmp r10, #1
      blt handlehumanturn
      cmp r10, r11
      bgt handlehumanturn
// by now r10 holds a valid value to be subtracted
      sub r2, r2, r10
      cmp r2, #0
      beq itsadraw
      // draw_matches assumes AT LEAST ONE match!
      // so this must be after comparison to zero!
      bl draw_matches
      cmp r2, #1
      beq playerwins
handlecomputerturn:
      mov r12, #computerturnstring
      str r12, .WriteString
// r2 stores the max. num. to remove in most cases
// r1 stores the remaining matches, which will eventually be less 
// than what's in r2
      cmp r1, r2
      beq setR11toR1c // bl probably can't be used here because we are using cmp
      cmp r1, r2
      blt setR11toR1c // bl probably can't be used here because we are using cmp
      cmp r1, r2
      bgt setR11toR2c // bl probably can't be used here because we are using cmp
setR11toR1c:
      mov r11, r1
      b handlecomputerturn2
setR11toR2c:
      mov r11, r2
handlecomputerturn2:
// generate a random number between 0 and r11-1, then add 1
      ldr r12, .Random
      sub r11, r11, #1
      and r11, r12, r11
      add r11, r11, #1
      sub r2, r2, r11
      cmp r2, #0
      beq itsadraw
      // draw_matches assumes AT LEAST ONE match!
      // so this must be after comparison to zero!
      bl draw_matches
      cmp r2, #1
      beq playerloses
      b handlehumanturn
endgame:
      mov r12, #playagainstring
      str r12, .WriteString
getkey: ldr r12, .LastKey
      cmp r12, #0
      beq getkey
      cmp r12, #89
      beq startgame
      cmp r12, #121
      beq startgame
      cmp r12, #78
      beq halte
      cmp r12, #110
      beq halte
// this doesn't ask again, but it leaves the question hanging
// until a valid key is pressed
      b getkey
halte: halt

// 
// graphics
// 
draw_matches:
      str r9, .ClearScreen
      mov r9, #.PixelScreen
      mov r8, #0
      mov r7, #0 // every 20th match, modify r9 (originally .PixelScreen), 
      // to "draw a new line"
      mov r6, #0 // every 10th match, modify r9 (originally .PixelScreen), 
      // to draw a space between the next 10 matches
loop:
      str r3, [r9]
      add r9, r9, #256
      str r4, [r9]
      add r9, r9, #256
      str r4, [r9]
      sub r9, r9, #504 // 256 x 2 - 8
      add r6, r6, #1
      add r7, r7, #1
      add r8, r8, #1
      // after 20 matches, start the next line
      cmp r7, #20
      beq loop20matches
      // draw 10 matches before creating a space
      cmp r6, #5
      beq loop5matches
loop2:
      cmp r8, r2
      blt loop
      b retrn 
loop5matches:
      add r9, r9, #8
      mov r6, #0
      b loop2
loop20matches:
      add r9, r9, #840
      mov r7, #0
      // 20 is divisible by 5
      mov r6, #0
      b loop2 
retrn: ret 