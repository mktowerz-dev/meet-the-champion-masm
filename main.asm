; ============================================================
; Program:     Meet the Champion
; Author:      Miguel Torrez
; Instructor:  Ramiro Santos
; Course:      COSC 2425
; Date:        12/6/2026
; Description: A choose-your-path chess story. Win two blitz
;              rounds to earn a game against Magnus Carlsen.
; ============================================================

.386
.model stdcall,flat
.stack 4096
ExitProcess proto,dwExitCode:dword

include Irvine32.inc

.data
; ----- story variables -----
myTime          SDWORD 300     ; clock in seconds, reset to 300 each game
inGame          DWORD 0        ; 1 while a game is being played (shows the clock)
wins            DWORD 0        ; winner stamps: 0, 1 or 2
studiedTheo     DWORD 0        ; Box 4  (Analysis Room) visited
sawTrap         DWORD 0        ; Box 15 (Analysis Room) visited or Box 16 choice 2
studiedMagnus   DWORD 0        ; Box 26 (Analysis Room) visited

; ----- shared messages -----
promptChoice    BYTE "Enter your choice: ",0
timeLeftMsg     BYTE "Time left on your clock: ",0
secondsMsg      BYTE " seconds",0dh,0ah,0
nothingNewMsg   BYTE "Nothing new to study here.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Head back to the lobby",0dh,0ah,0

; ----- Box 1 -----
box1Text        BYTE "MEET THE CHAMPION",0dh,0ah
                BYTE 0dh,0ah
                BYTE "A chess event called Meet the Champion comes to your city. The deal: win two",0dh,0ah
                BYTE "blitz games in a row and you earn a game against five-time world champion",0dh,0ah
                BYTE "Magnus Carlsen (rated 2800+). Lose once and you're out. Each round you only",0dh,0ah
                BYTE "face players who won their last game, so every opponent is tougher than the",0dh,0ah
                BYTE "one before. Nobody expects to beat Magnus, but everyone wants to make him work",0dh,0ah
                BYTE "for it. Every game is 5 minutes per player. You're rated 1450 elo.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Enter the lobby",0dh,0ah,0

; ----- Box 2 -----
box2Text        BYTE "THE LOBBY (NO WINS YET)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "The hotel ballroom is packed with players hoping for a game against Magnus.",0dh,0ah
                BYTE "Signs point to three rooms: Room A (Round 1), Room B (Round 2, winners only)",0dh,0ah
                BYTE "and a roped-off VIP room. Every winner gets a stamp on their wristband. Yours",0dh,0ah
                BYTE "is still blank.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Enter Room A: Round 1",0dh,0ah
                BYTE "2) Try the Room B door",0dh,0ah
                BYTE "3) Try the VIP door",0dh,0ah
                BYTE "4) Visit the analysis room",0dh,0ah
                BYTE "5) Talk to your friend Jordan",0dh,0ah,0

; ----- Box 3 -----
box3Text        BYTE "YOUR FRIEND JORDAN (BEFORE ROUND 1)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Your friend Jordan, a 2100-rated chess nerd who never misses a tournament,",0dh,0ah
                BYTE "hands you a water bottle. ""Remember the rule: simple threats get simple",0dh,0ah
                BYTE "answers. Don't let a speed player rush you. Keep at least 3:00 on your",0dh,0ah
                BYTE "clock for the endgame, or you'll never finish it.""",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Head back to the lobby",0dh,0ah,0

; ----- Box 4 -----
box4Text        BYTE "ANALYSIS ROOM (ROUND 1)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "A screen shows your Round 1 opponent: Theo Lang, rated 1600. Theo's games all",0dh,0ah
                BYTE "look the same: instant moves and small, simple threats, hoping opponents burn",0dh,0ah
                BYTE "their clock worrying about them. Most of Theo's wins come on time, not by",0dh,0ah
                BYTE "checkmate.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Head back to the lobby",0dh,0ah,0

; ----- Box 5 -----
box5Open        BYTE "THE ROOM B DOOR",0dh,0ah
                BYTE 0dh,0ah
                BYTE "A staff member with a clipboard guards Room B. ""Round 2 is for Round 1 winners",0dh,0ah
                BYTE "only."" They check your wristband for a stamp.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "The staff member sees your winner stamp and opens the door.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Enter Room B",0dh,0ah,0
box5Locked      BYTE "THE ROOM B DOOR",0dh,0ah
                BYTE 0dh,0ah
                BYTE "A staff member with a clipboard guards Room B. ""Round 2 is for Round 1 winners",0dh,0ah
                BYTE "only."" They check your wristband for a stamp.",0dh,0ah
                BYTE 0dh,0ah
                BYTE """Not yet. Come back with a win.""",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Back to the lobby",0dh,0ah,0

; ----- Box 6 -----
box6Open        BYTE "THE VIP DOOR",0dh,0ah
                BYTE 0dh,0ah
                BYTE "A velvet rope and a security guard stand in front of the VIP room where Magnus",0dh,0ah
                BYTE "Carlsen is waiting. The guard checks your wristband for two winner stamps.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "The guard sees two winner stamps, unhooks the velvet rope and lets you in.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Enter the VIP room",0dh,0ah,0
box6OneWin      BYTE "THE VIP DOOR",0dh,0ah
                BYTE 0dh,0ah
                BYTE "A velvet rope and a security guard stand in front of the VIP room where Magnus",0dh,0ah
                BYTE "Carlsen is waiting. The guard checks your wristband for two winner stamps.",0dh,0ah
                BYTE 0dh,0ah
                BYTE """One more win.""",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Back to the lobby",0dh,0ah,0
box6NoWins      BYTE "THE VIP DOOR",0dh,0ah
                BYTE 0dh,0ah
                BYTE "A velvet rope and a security guard stand in front of the VIP room where Magnus",0dh,0ah
                BYTE "Carlsen is waiting. The guard checks your wristband for two winner stamps.",0dh,0ah
                BYTE 0dh,0ah
                BYTE """Two wins, then come back.""",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Back to the lobby",0dh,0ah,0

; ----- Box 7 -----
box7Text        BYTE "ROOM A: ROUND 1 vs THEO LANG (1600)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "A staff member points you to your board. Theo is rated 150 points above you",0dh,0ah
                BYTE "and is already tapping the table. The clocks start and Theo slams out moves",0dh,0ah
                BYTE "instantly. A few moves in, Theo attacks one of your knights. It's a simple",0dh,0ah
                BYTE "threat with an obvious answer, the kind you've seen a hundred times.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Move the knight and keep playing (10s)",0dh,0ah
                BYTE "2) Look for the very best square (30s)",0dh,0ah
                BYTE "3) Stop and calculate every possibility (90s)",0dh,0ah,0

; ----- Box 8 -----
box8Text        BYTE "ROUND 1: THE SAME TRICK AGAIN",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Theo is still playing instantly. Now your bishop is attacked, in exactly the",0dh,0ah
                BYTE "same way as before. Nothing else on the board has changed.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Answer quickly (10s)",0dh,0ah
                BYTE "2) Take a careful look (30s)",0dh,0ah
                BYTE "3) Think it through deeply (90s)",0dh,0ah,0

; ----- Box 9 -----
box9Text        BYTE "ROUND 1: FALLING BEHIND",0dh,0ah
                BYTE 0dh,0ah
                BYTE "You glance at the clocks. Theo has barely used any time and you're way behind.",0dh,0ah
                BYTE "Theo grins; the plan is working. You need to decide how to play the rest of",0dh,0ah
                BYTE "this game.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Speed up and keep it simple (10s)",0dh,0ah
                BYTE "2) Keep thinking deeply on every move (90s)",0dh,0ah,0

; ----- Box 10 -----
box10Text       BYTE "ROUND 1: CLOCK CHECK (no choice)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "The game reaches an endgame with equal pieces. Now it all comes down to the",0dh,0ah
                BYTE "clocks.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Continue",0dh,0ah,0

; ----- Box 11 -----
box11Text       BYTE "ROUND 1 WON!",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Theo keeps moving instantly but runs out of simple tricks, and you have enough",0dh,0ah
                BYTE "time to outplay the endgame. Theo's clock runs out first. ""You didn't fall for",0dh,0ah
                BYTE "it. Nice,"" Theo says. A staff member stamps your wristband: one win.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Back to the lobby",0dh,0ah,0

; ----- Box 12 -----
box12Text       BYTE "KNOCKED OUT IN ROUND 1",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Your clock hits zero while Theo still has plenty left. You found good moves,",0dh,0ah
                BYTE "but you spent too long on the easy ones. Jordan pats your shoulder: ""Simple",0dh,0ah
                BYTE "threats, simple answers. I told you.""",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Continue",0dh,0ah,0

; ----- Box 13 -----
box13Text       BYTE "YOUR FRIEND JORDAN (BEFORE ROUND 2)",0dh,0ah
                BYTE 0dh,0ah
                BYTE """Victoria is rated 1850 and she won her first game too,"" Jordan says,",0dh,0ah
                BYTE "scrolling through her games on a phone. ""She plays slowly and makes things",0dh,0ah
                BYTE "look simple when they aren't. If something seems too good to be true, it",0dh,0ah
                BYTE "probably is. And if you get ahead, finish fast. You'll want 2:00 left.""",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Head back to the lobby",0dh,0ah,0

; ----- Box 14 -----
box14Text       BYTE "THE LOBBY (ONE WIN)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Half the players have gone home with blank wristbands. Yours has one stamp. A",0dh,0ah
                BYTE "board outside Room B shows your next opponent: Victoria Marsh, rated 1850, who",0dh,0ah
                BYTE "also won her Round 1 game.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Try the Room B door",0dh,0ah
                BYTE "2) Try the VIP door",0dh,0ah
                BYTE "3) Visit the analysis room",0dh,0ah
                BYTE "4) Talk to your friend Jordan",0dh,0ah,0

; ----- Box 15 -----
box15Text       BYTE "ANALYSIS ROOM (ROUND 2)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "You pull up Victoria's games and spot a pattern: she leaves a piece sitting",0dh,0ah
                BYTE "quietly in a corner, then offers a pawn that looks free. Everyone who grabs it",0dh,0ah
                BYTE "walks into a trap. You write it in your notebook.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Head back to the lobby",0dh,0ah,0

; ----- Box 16 -----
box16Text       BYTE "ROOM B: ROUND 2 vs VICTORIA MARSH (1850)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Room B is quieter. Only winners are here. Victoria is 400 points above you.",0dh,0ah
                BYTE "She plays slowly and calmly, and nothing is happening on the board. The only",0dh,0ah
                BYTE "odd thing is one of her bishops, tucked in a corner, that hasn't moved at all.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Keep developing your pieces (10s)",0dh,0ah
                BYTE "2) Figure out why that bishop is sitting there (30s)",0dh,0ah
                BYTE "3) Calculate deeply even though nothing is happening (90s)",0dh,0ah,0

; ----- Box 17 -----
box17Text       BYTE "ROUND 2: TRAP CHECK (no choice)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Victoria pushes a pawn forward and leaves it hanging. It looks completely",0dh,0ah
                BYTE "free.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Continue",0dh,0ah,0

; ----- Box 18 -----
box18Text       BYTE "ROUND 2: A FREE PAWN?",0dh,0ah
                BYTE 0dh,0ah
                BYTE "A whole pawn, free for the taking. It almost seems too easy. Victoria sits",0dh,0ah
                BYTE "perfectly still, watching you.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Grab it quickly (10s)",0dh,0ah
                BYTE "2) Take a careful look before deciding (30s)",0dh,0ah,0

; ----- Box 19 -----
box19Text       BYTE "ROUND 2: YOU KNOW THIS TRICK",0dh,0ah
                BYTE 0dh,0ah
                BYTE "You recognize this from your notes. That ""free"" pawn is the bait, and the",0dh,0ah
                BYTE "quiet bishop is waiting to spring the trap. Victoria is watching you closely.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Leave the pawn and strike back instead (10s)",0dh,0ah
                BYTE "2) Take the pawn anyway (10s)",0dh,0ah,0

; ----- Box 20 -----
box20Text       BYTE "ROUND 2: THE TRAP SPRINGS",0dh,0ah
                BYTE 0dh,0ah
                BYTE "The moment you take the pawn, the quiet bishop flies across the board and",0dh,0ah
                BYTE "attacks two of your pieces at once. You lose a piece, and soon the game.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Continue",0dh,0ah,0

; ----- Box 21 -----
box21Text       BYTE "ROUND 2: TRAP DODGED",0dh,0ah
                BYTE 0dh,0ah
                BYTE "You avoid the trap and Victoria's face falls. She spent a lot of time setting",0dh,0ah
                BYTE "it up and is now low on time. You're clearly better.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Keep it simple: safe, quick moves (10s)",0dh,0ah
                BYTE "2) Hunt for a brilliant finish (90s)",0dh,0ah,0

; ----- Box 22 -----
box22Text       BYTE "KNOCKED OUT IN ROUND 2",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Victoria stops the clock and shakes your hand. One win away from the VIP room!",0dh,0ah
                BYTE """Too good to be true usually is,"" Jordan reminds you.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Continue",0dh,0ah,0

; ----- Box 23 -----
box23Text       BYTE "ROUND 2: THE BRILLIANT FINISH (no choice)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "You dive deep, looking for the most beautiful win on the board.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Continue",0dh,0ah,0

; ----- Box 43 -----
box43Text       BYTE "OUT OF TIME IN ROUND 2",0dh,0ah
                BYTE 0dh,0ah
                BYTE "You find the brilliant finish, but your flag falls before you can play it.",0dh,0ah
                BYTE "Victoria shakes your hand, relieved. One win away from the VIP room!",0dh,0ah
                BYTE "Jordan sighs: ""The clock doesn't care how pretty the move is. If you want to",0dh,0ah
                BYTE "clipfarm that badly, make sure you're above 2:00 on the clock before you go",0dh,0ah
                BYTE "for it.""",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Continue",0dh,0ah,0

; ----- Box 24 -----
box24Text       BYTE "ROUND 2 WON!",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Victoria's clock runs out while she searches for a defense. You just beat a",0dh,0ah
                BYTE "player rated 400 points above you! A staff member adds a second stamp to your",0dh,0ah
                BYTE "wristband.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Back to the lobby",0dh,0ah,0

; ----- Box 25 -----
box25Text       BYTE "THE LOBBY (TWO WINS)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Your wristband has two stamps. People in the lobby start pointing at you. Out",0dh,0ah
                BYTE "of everyone who came today, only a handful have earned a game with Magnus, and",0dh,0ah
                BYTE "you're one of them.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Try the VIP door",0dh,0ah
                BYTE "2) Visit the analysis room",0dh,0ah
                BYTE "3) Talk to your friend Jordan",0dh,0ah,0

; ----- Box 26 -----
box26Text       BYTE "ANALYSIS ROOM (MAGNUS)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Magnus Carlsen, rated 2800+, more than 1,300 points above you. In his blitz",0dh,0ah
                BYTE "games he almost never falls for traps. He trades into long endgames and slowly",0dh,0ah
                BYTE "squeezes, while keeping more time on his clock. You note how his opponents",0dh,0ah
                BYTE "could have held on longer.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Head back to the lobby",0dh,0ah,0

; ----- Box 27 -----
box27Text       BYTE "YOUR FRIEND JORDAN (BEFORE MAGNUS)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Jordan can't stop grinning. ""Nobody beats Magnus. But if you make him fight",0dh,0ah
                BYTE "for every move, he'll notice. Spend your time where it matters, and keep 2:00",0dh,0ah
                BYTE "for the endgame. He'll punish you if you can't.""",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Head back to the lobby",0dh,0ah,0

; ----- Box 28 -----
box28Text       BYTE "THE VIP ROOM vs MAGNUS CARLSEN (2800+)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "The VIP room is small and quiet, with a few cameras and the other winners",0dh,0ah
                BYTE "watching. Magnus shakes your hand, nods and starts your clock. You have the",0dh,0ah
                BYTE "white pieces. Where do you want to play?",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Kingside: sharp and aggressive (5s)",0dh,0ah
                BYTE "2) Queenside: slow and solid (5s)",0dh,0ah,0

; ----- Box 29 -----
box29Text       BYTE "vs MAGNUS: KINGSIDE ATTACK",0dh,0ah
                BYTE 0dh,0ah
                BYTE "You go after Magnus's king. He calmly attacks one of your knights in the",0dh,0ah
                BYTE "middle of your attack. It's a simple threat, but if you ignore it you'll just",0dh,0ah
                BYTE "lose the piece.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Move the knight and continue (10s)",0dh,0ah
                BYTE "2) Recalculate your whole attack (90s)",0dh,0ah
                BYTE "3) Ignore it and keep attacking (10s)",0dh,0ah,0

; ----- Box 30 -----
box30Text       BYTE "vs MAGNUS: QUEENSIDE SQUEEZE",0dh,0ah
                BYTE 0dh,0ah
                BYTE "The position is quiet. Magnus shuffles his pieces patiently, waiting for you",0dh,0ah
                BYTE "to do something rash. There are no threats anywhere.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Make a useful waiting move (10s)",0dh,0ah
                BYTE "2) Search for a hidden plan (90s)",0dh,0ah
                BYTE "3) Lose patience and force the action (10s)",0dh,0ah,0

; ----- Box 31 -----
box31Text       BYTE "vs MAGNUS: THE CRITICAL MOMENT",0dh,0ah
                BYTE 0dh,0ah
                BYTE "The middlegame boils over. Pieces are attacked on both sides and one exact",0dh,0ah
                BYTE "sequence decides how long you can hold. The room goes silent.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Play the first move that looks good (10s)",0dh,0ah
                BYTE "2) Think it through (30s)",0dh,0ah
                BYTE "3) Calculate the whole sequence (90s)",0dh,0ah,0

; ----- Box 32 -----
box32Text       BYTE "vs MAGNUS: HE TAKES OVER",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Your position falls apart and Magnus smoothly takes control. You can still",0dh,0ah
                BYTE "make him work for it if you defend well.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Resign",0dh,0ah
                BYTE "2) Defend carefully (30s)",0dh,0ah
                BYTE "3) Defend quickly and hope (10s)",0dh,0ah,0

; ----- Box 33 -----
box33Text       BYTE "vs MAGNUS: CLOCK CHECK (no choice)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Pieces get traded and an endgame appears, exactly what Magnus likes. You check",0dh,0ah
                BYTE "your clock.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Continue",0dh,0ah,0

; ----- Box 34 -----
box34Text       BYTE "vs MAGNUS: TIME SCRAMBLE",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Under two minutes left, and Magnus has far more. He starts moving instantly to",0dh,0ah
                BYTE "pressure you. Only fast moves are possible now.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Play safe, instant moves (5s)",0dh,0ah
                BYTE "2) Try to calculate everything (uses the rest of your time)",0dh,0ah,0

; ----- Box 35 -----
box35Text       BYTE "vs MAGNUS: THE ENDGAME (YOU'RE PREPARED)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "You recognize this kind of endgame from Magnus's games in the analysis room.",0dh,0ah
                BYTE "You know what he's aiming for and how his opponents could have slowed him",0dh,0ah
                BYTE "down.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Follow the plan from your notes (30s)",0dh,0ah
                BYTE "2) Play on instinct (10s)",0dh,0ah
                BYTE "3) Calculate everything from scratch (90s)",0dh,0ah,0

; ----- Box 36 -----
box36Text       BYTE "vs MAGNUS: THE SQUEEZE",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Magnus slowly improves his pieces one by one. You're not sure what he's aiming",0dh,0ah
                BYTE "for, and every move feels like it matters.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Defend carefully (30s)",0dh,0ah
                BYTE "2) Play quickly to save time (10s)",0dh,0ah
                BYTE "3) Calculate everything (90s)",0dh,0ah,0

; ----- Box 37 -----
box37Text       BYTE "MAGNUS'S RESPECT (BEST ENDING)",0dh,0ah
                BYTE 0dh,0ah
                BYTE "You steer the endgame exactly where your notes said, and Magnus has to fight",0dh,0ah
                BYTE "for every move. With seconds left on both clocks, he finally squeezes out the",0dh,0ah
                BYTE "win. Then he stands up, daps you up and pulls you into a bro hug. ""You almost",0dh,0ah
                BYTE "had me. Keep playing like that."" The whole room cheers.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Continue",0dh,0ah,0

; ----- Box 38 -----
box38Text       BYTE "A HARD-FOUGHT LOSS",0dh,0ah
                BYTE 0dh,0ah
                BYTE "You hold on for a long time, but Magnus slowly grinds out the win. He gives",0dh,0ah
                BYTE "you a firm handshake and a nod. ""Good fight. You made me work for that one.""",0dh,0ah
                BYTE "Jordan is jumping up and down in the crowd.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Continue",0dh,0ah,0

; ----- Box 39 -----
box39Text       BYTE "A QUICK HANDSHAKE",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Magnus converts his advantage without a single mistake. He gives you a quick",0dh,0ah
                BYTE "handshake, says ""Good game,"" and heads off to meet the next fan. Still, you",0dh,0ah
                BYTE "earned a game against the best player in the world.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Continue",0dh,0ah,0

; ----- Box 40 -----
box40Text       BYTE "YOUR FLAG FALLS",0dh,0ah
                BYTE 0dh,0ah
                BYTE "Your clock hits 0:00 in the middle of your calculation. Magnus taps the clock,",0dh,0ah
                BYTE "then leans over: ""You were playing well. Just watch the clock."" In blitz, the",0dh,0ah
                BYTE "clock is part of the game.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "1) Continue",0dh,0ah,0

; ----- Box 41 -----
box41Text       BYTE "THE EVENT ENDS",0dh,0ah
                BYTE 0dh,0ah
                BYTE "The lobby empties out and the staff start packing up the boards. You didn't",0dh,0ah
                BYTE "make it to the VIP room this time, but you know exactly what you'd do",0dh,0ah
                BYTE "differently. There's another Meet the Champion event next month.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "THE END",0dh,0ah,0

; ----- Box 42 -----
box42Text       BYTE "A PICTURE WITH MAGNUS",0dh,0ah
                BYTE 0dh,0ah
                BYTE "After the game, the other winners crowd into the VIP room. Magnus stops to",0dh,0ah
                BYTE "take a picture with you, and Jordan snaps a few extra just in case. By the",0dh,0ah
                BYTE "time you leave the hotel, it's already your lock screen. You'll be telling",0dh,0ah
                BYTE "people about this day for a long time.",0dh,0ah
                BYTE 0dh,0ah
                BYTE "THE END",0dh,0ah,0

.code
; ============================================================
;  MAIN
; ============================================================
main PROC

; ----- Start and Round 1 lobby -----
Box1:                               ; MEET THE CHAMPION
    call    box1f
    jmp     Box2                    ; continue -> Box 2

Box2:                               ; THE LOBBY (NO WINS YET)
    call    box2f
    cmp     eax, 1
    je      Box7                    ; 1 -> Box 7 (Room A)
    cmp     eax, 2
    je      Box5                    ; 2 -> Box 5 (Room B door)
    cmp     eax, 3
    je      Box6                    ; 3 -> Box 6 (VIP door)
    cmp     eax, 4
    je      Box4                    ; 4 -> Box 4 (analysis)
    jmp     Box3                    ; 5 -> Box 3 (Jordan)

Box3:                               ; YOUR FRIEND JORDAN (BEFORE ROUND 1)
    call    box3f
    jmp     Box2                    ; back to the lobby

Box4:                               ; ANALYSIS ROOM (ROUND 1)
    call    box4f
    jmp     Box2                    ; back to the lobby

; ----- Doors -----
Box5:                               ; THE ROOM B DOOR
    call    box5f                   ; eax: 1 = open, 2 = locked
    cmp     eax, 1
    je      Box16                   ; 1 -> Box 16 (Room B)
    jmp     Box2                    ; 2 -> Box 2 (lobby)

Box6:                               ; THE VIP DOOR
    call    box6f                   ; eax: 1 = open, 2 = one win, 3 = no wins
    cmp     eax, 2
    jb      Box28                   ; 1 -> Box 28 (VIP room)
    je      Box14                   ; 2 -> Box 14 (one-win lobby)
    jmp     Box2                    ; 3 -> Box 2 (no-win lobby)

; ----- Round 1 vs Theo -----
Box7:                               ; ROOM A: ROUND 1 vs THEO LANG (1600)
    call    box7f
    cmp     eax, 3
    je      Box9                    ; 3 -> Box 9
    jmp     Box8                    ; 1-2 -> Box 8

Box8:                               ; ROUND 1: THE SAME TRICK AGAIN
    call    box8f
    cmp     eax, 1
    je      Box10                   ; 1 -> Box 10
    cmp     eax, 2
    je      Box10                   ; 2 -> Box 10
    jmp     Box9                    ; 3 -> Box 9

Box9:                               ; ROUND 1: FALLING BEHIND
    call    box9f
    cmp     eax, 1
    je      Box10                   ; 1 -> Box 10
    jmp     Box12                   ; 2 -> Box 12

Box10:                              ; ROUND 1: CLOCK CHECK (no choice)
    call    box10f
    cmp     myTime, 180
    jge     Box11                   ; 3:00 or more -> Box 11
    jmp     Box12                   ; less than 3:00 -> Box 12

Box11:                              ; ROUND 1 WON!
    call    box11f
    jmp     Box14                   ; continue -> Box 14

Box12:                              ; KNOCKED OUT IN ROUND 1
    call    box12f
    jmp     Box41                   ; continue -> Box 41

; ----- One-win lobby -----
Box13:                              ; YOUR FRIEND JORDAN (BEFORE ROUND 2)
    call    box13f
    jmp     Box14                   ; back to the lobby

Box14:                              ; THE LOBBY (ONE WIN)
    call    box14f
    cmp     eax, 1
    je      Box5                    ; 1 -> Box 5 (Room B door)
    cmp     eax, 2
    je      Box6                    ; 2 -> Box 6 (VIP door)
    cmp     eax, 3
    je      Box15                   ; 3 -> Box 15 (analysis)
    jmp     Box13                   ; 4 -> Box 13 (Jordan)

Box15:                              ; ANALYSIS ROOM (ROUND 2)
    call    box15f
    jmp     Box14                   ; back to the lobby

; ----- Round 2 vs Victoria -----
Box16:                              ; ROOM B: ROUND 2 vs VICTORIA MARSH (1850)
    call    box16f
    jmp     Box17                   ; 1-3 -> Box 17

Box17:                              ; ROUND 2: TRAP CHECK (no choice)
    call    box17f
    cmp     sawTrap, 1
    je      Box19                   ; knows the trap -> Box 19
    jmp     Box18                   ; does not -> Box 18

Box18:                              ; ROUND 2: A FREE PAWN?
    call    box18f
    cmp     eax, 1
    je      Box20                   ; 1 -> Box 20
    jmp     Box21                   ; 2 -> Box 21

Box19:                              ; ROUND 2: YOU KNOW THIS TRICK
    call    box19f
    cmp     eax, 1
    je      Box21                   ; 1 -> Box 21
    jmp     Box20                   ; 2 -> Box 20

Box20:                              ; ROUND 2: THE TRAP SPRINGS
    call    box20f
    jmp     Box22                   ; continue -> Box 22

Box21:                              ; ROUND 2: TRAP DODGED
    call    box21f
    cmp     eax, 1
    je      Box24                   ; 1 -> Box 24
    jmp     Box23                   ; 2 -> Box 23

Box22:                              ; KNOCKED OUT IN ROUND 2
    call    box22f
    jmp     Box41                   ; continue -> Box 41

Box23:                              ; ROUND 2: THE BRILLIANT FINISH (no choice)
    call    box23f
    cmp     myTime, 120
    jge     Box24                   ; 2:00 or more -> Box 24
    jmp     Box43                   ; less than 2:00 -> Box 43

Box43:                              ; OUT OF TIME IN ROUND 2
    call    box43f
    jmp     Box41                   ; continue -> Box 41

Box24:                              ; ROUND 2 WON!
    call    box24f
    jmp     Box25                   ; continue -> Box 25

; ----- Two-win lobby -----
Box25:                              ; THE LOBBY (TWO WINS)
    call    box25f
    cmp     eax, 1
    je      Box6                    ; 1 -> Box 6 (VIP door)
    cmp     eax, 2
    je      Box26                   ; 2 -> Box 26 (analysis)
    jmp     Box27                   ; 3 -> Box 27 (Jordan)

Box26:                              ; ANALYSIS ROOM (MAGNUS)
    call    box26f
    jmp     Box25                   ; back to the lobby

Box27:                              ; YOUR FRIEND JORDAN (BEFORE MAGNUS)
    call    box27f
    jmp     Box25                   ; back to the lobby

; ----- VIP game vs Magnus -----
Box28:                              ; THE VIP ROOM vs MAGNUS CARLSEN (2800+)
    call    box28f
    cmp     eax, 1
    je      Box29                   ; 1 -> Box 29
    jmp     Box30                   ; 2 -> Box 30

Box29:                              ; vs MAGNUS: KINGSIDE ATTACK
    call    box29f
    cmp     eax, 3
    jne     Box31                   ; 1-2 -> Box 31
    jmp     Box32                   ; 3 -> Box 32

Box30:                              ; vs MAGNUS: QUEENSIDE SQUEEZE
    call    box30f
    cmp     eax, 3
    jne     Box31                   ; 1-2 -> Box 31
    jmp     Box32                   ; 3 -> Box 32

Box31:                              ; vs MAGNUS: THE CRITICAL MOMENT
    call    box31f
    cmp     eax, 1
    je      Box32                   ; 1 -> Box 32
    jmp     Box33                   ; 2-3 -> Box 33

Box32:                              ; vs MAGNUS: HE TAKES OVER
    call    box32f
    cmp     eax, 2
    je      Box38                   ; 2 -> Box 38
    jmp     Box39                   ; 1 or 3 -> Box 39

Box33:                              ; vs MAGNUS: CLOCK CHECK (no choice)
    call    box33f
    cmp     myTime, 120
    jl      Box34                   ; less than 2:00 -> Box 34
    cmp     studiedMagnus, 1
    je      Box35                   ; 2:00+ and studied him -> Box 35
    jmp     Box36                   ; 2:00+ and did not -> Box 36

Box34:                              ; vs MAGNUS: TIME SCRAMBLE
    call    box34f
    cmp     eax, 1
    je      Box38                   ; 1 -> Box 38
    jmp     Box40                   ; 2 -> Box 40

Box35:                              ; vs MAGNUS: THE ENDGAME (YOU'RE PREPARED)
    call    box35f
    cmp     eax, 1
    je      Box37                   ; 1 -> Box 37
    jmp     Box38                   ; 2-3 -> Box 38

Box36:                              ; vs MAGNUS: THE SQUEEZE
    call    box36f
    cmp     eax, 2
    jne     Box38                   ; 1 or 3 -> Box 38
    jmp     Box39                   ; 2 -> Box 39

; ----- Endings -----
Box37:                              ; MAGNUS'S RESPECT (BEST ENDING)
    call    box37f
    jmp     Box42                   ; continue -> Box 42

Box38:                              ; A HARD-FOUGHT LOSS
    call    box38f
    jmp     Box42                   ; continue -> Box 42

Box39:                              ; A QUICK HANDSHAKE
    call    box39f
    jmp     Box42                   ; continue -> Box 42

Box40:                              ; YOUR FLAG FALLS
    call    box40f
    jmp     Box42                   ; continue -> Box 42

Box41:                              ; THE EVENT ENDS
    call    box41f
    jmp     EndGame                 ; THE END

Box42:                              ; A PICTURE WITH MAGNUS
    call    box42f
    jmp     EndGame                 ; THE END

EndGame:
    exit
main ENDP

; ============================================================
;  HELPERS
; ============================================================

;-----------------------------------------------------
; GetChoice
; Clears the screen, prints the box text (plus the clock
; during a game), then asks for a choice. Any bad input
; redraws the screen and asks again.
; Receives: esi = OFFSET of the box text
;           ebx = highest valid choice
; Returns:  eax = the choice (1 to ebx)
;-----------------------------------------------------
GetChoice PROC
gcShow:
    call    Clrscr
    mov     edx, esi
    call    WriteString
    cmp     inGame, 1
    jne     gcAsk                   ; not in a game: skip the clock
    call    ShowClock
gcAsk:
    mov     edx, OFFSET promptChoice
    call    WriteString
    call    ReadInt
    jo      gcShow                  ; not a number: redraw
    cmp     eax, 1
    jl      gcShow                  ; too small: redraw
    cmp     eax, ebx
    jg      gcShow                  ; too big: redraw
    ret
GetChoice ENDP

;-----------------------------------------------------
; ShowClock
; Prints "Time left on your clock: N seconds".
; Receives: nothing (reads myTime)
; Returns:  nothing (eax is preserved)
;-----------------------------------------------------
ShowClock PROC
    push    eax
    mov     edx, OFFSET timeLeftMsg
    call    WriteString
    mov     eax, myTime
    call    WriteDec
    mov     edx, OFFSET secondsMsg
    call    WriteString
    pop     eax
    ret
ShowClock ENDP

;-----------------------------------------------------
; ShowBox
; Clears the screen and prints one box's text.
; Receives: edx = OFFSET of the text
; Returns:  nothing
;-----------------------------------------------------
ShowBox PROC
    call    Clrscr
    call    WriteString
    ret
ShowBox ENDP

; ============================================================
;  BOXES
; ============================================================

;-----------------------------------------------------
; Box 1 - MEET THE CHAMPION
; Continue box: show text, wait for 1
;-----------------------------------------------------
box1f PROC
    mov     esi, OFFSET box1Text
    mov     ebx, 1
    call    GetChoice
    ret
box1f ENDP

;-----------------------------------------------------
; Box 2 - THE LOBBY (NO WINS YET)
; Choices: 1-5
;-----------------------------------------------------
box2f PROC
    mov     esi, OFFSET box2Text
    mov     ebx, 5
    call    GetChoice
    ret
box2f ENDP

;-----------------------------------------------------
; Box 3 - YOUR FRIEND JORDAN (BEFORE ROUND 1)
; Choices: 1
;-----------------------------------------------------
box3f PROC
    mov     esi, OFFSET box3Text
    mov     ebx, 1
    call    GetChoice
    ret
box3f ENDP

;-----------------------------------------------------
; Box 4 - ANALYSIS ROOM (ROUND 1)
; Choices: 1
; If studiedTheo was already 1, show nothingNewMsg
; Sets: studiedTheo = 1
;-----------------------------------------------------
box4f PROC
    mov     esi, OFFSET box4Text
    mov     ebx, 1
    cmp     studiedTheo, 1
    jne     b4Show
    mov     esi, OFFSET nothingNewMsg
b4Show:
    mov     studiedTheo, 1
    call    GetChoice
    ret
box4f ENDP

;-----------------------------------------------------
; Box 5 - THE ROOM B DOOR
; Door: checks wins, shows one outcome screen (ebx = 1)
;   wins >= 1 -> box5Open,   return eax = 1
;   else      -> box5Locked, return eax = 2
;-----------------------------------------------------
box5f PROC
    mov     esi, OFFSET box5Open
    mov     ebx, 1
    cmp     wins, 1
    jae     b5Show                  ; has a win: keep box5Open
    mov     esi, OFFSET box5Locked
b5Show:
    call    GetChoice
    cmp     wins, 1
    mov     eax, 1
    jae     b5Done
    mov     eax, 2
b5Done:
    ret
box5f ENDP

;-----------------------------------------------------
; Box 6 - THE VIP DOOR
; Door: checks wins, shows one outcome screen (ebx = 1)
;   wins = 2 -> box6Open,   return eax = 1
;   wins = 1 -> box6OneWin, return eax = 2
;   wins = 0 -> box6NoWins, return eax = 3
;-----------------------------------------------------
box6f PROC
    mov     esi, OFFSET box6Open
    mov     ebx, 1
    cmp     wins, 1
    ja      b6Show                  ; two wins: keep box6Open
    mov     esi, OFFSET box6OneWin
    je      b6Show                  ; one win
    mov     esi, OFFSET box6NoWins
b6Show:
    call    GetChoice
    cmp     wins, 1
    mov     eax, 1
    ja      b6Done
    mov     eax, 2
    je      b6Done
    mov     eax, 3
b6Done:
    ret
box6f ENDP

;-----------------------------------------------------
; Box 7 - ROOM A: ROUND 1 vs THEO LANG (1600)
; Choices: 1-3   Time: 1=10s, 2=30s, 3=90s
; Sets: myTime = 300, inGame = 1 (game starts)
;-----------------------------------------------------
box7f PROC
    mov     esi, OFFSET box7Text
    mov     ebx, 3
    mov     myTime, 300
    mov     inGame, 1
    call    GetChoice
    mov     ecx, 10
    cmp     eax, 1
    je      b7Spend
    mov     ecx, 30
    cmp     eax, 2
    je      b7Spend
    mov     ecx, 90
b7Spend:
    sub     myTime, ecx
    ret
box7f ENDP

;-----------------------------------------------------
; Box 8 - ROUND 1: THE SAME TRICK AGAIN
; Choices: 1-3   Time: 1=10s, 2=30s, 3=90s
;-----------------------------------------------------
box8f PROC
    mov     esi, OFFSET box8Text
    mov     ebx, 3
    call    GetChoice
    mov     ecx, 10
    cmp     eax, 1
    je      b8Spend
    mov     ecx, 30
    cmp     eax, 2
    je      b8Spend
    mov     ecx, 90
b8Spend:
    sub     myTime, ecx
    ret
box8f ENDP

;-----------------------------------------------------
; Box 9 - ROUND 1: FALLING BEHIND
; Choices: 1-2   Time: 1=10s, 2=90s
;-----------------------------------------------------
box9f PROC
    mov     esi, OFFSET box9Text
    mov     ebx, 2
    call    GetChoice
    mov     ecx, 10
    cmp     eax, 1
    je      b9Spend
    mov     ecx, 90
b9Spend:
    sub     myTime, ecx
    ret
box9f ENDP

;-----------------------------------------------------
; Box 10 - ROUND 1: CLOCK CHECK (no choice)
; Check box: show text, wait for 1; main decides
;-----------------------------------------------------
box10f PROC
    mov     esi, OFFSET box10Text
    mov     ebx, 1
    call    GetChoice
    ret
box10f ENDP

;-----------------------------------------------------
; Box 11 - ROUND 1 WON!
; Continue box: show text, wait for 1
; Sets: wins = 1, inGame = 0 (game ends)
;-----------------------------------------------------
box11f PROC
    mov     esi, OFFSET box11Text
    mov     ebx, 1
    mov     wins, 1
    mov     inGame, 0
    call    GetChoice
    ret
box11f ENDP

;-----------------------------------------------------
; Box 12 - KNOCKED OUT IN ROUND 1
; Continue box: show text, wait for 1
; Sets: inGame = 0 (game ends)
;-----------------------------------------------------
box12f PROC
    mov     esi, OFFSET box12Text
    mov     ebx, 1
    mov     inGame, 0
    call    GetChoice
    ret
box12f ENDP

;-----------------------------------------------------
; Box 13 - YOUR FRIEND JORDAN (BEFORE ROUND 2)
; Choices: 1
;-----------------------------------------------------
box13f PROC
    mov     esi, OFFSET box13Text
    mov     ebx, 1
    call    GetChoice
    ret
box13f ENDP

;-----------------------------------------------------
; Box 14 - THE LOBBY (ONE WIN)
; Choices: 1-4
;-----------------------------------------------------
box14f PROC
    mov     esi, OFFSET box14Text
    mov     ebx, 4
    call    GetChoice
    ret
box14f ENDP

;-----------------------------------------------------
; Box 15 - ANALYSIS ROOM (ROUND 2)
; Choices: 1
; If sawTrap was already 1, show nothingNewMsg
; Sets: sawTrap = 1
;-----------------------------------------------------
box15f PROC
    mov     esi, OFFSET box15Text
    mov     ebx, 1
    cmp     sawTrap, 0
    je      b15Show
    mov     esi, OFFSET nothingNewMsg
b15Show:
    mov     sawTrap, 1
    call    GetChoice
    ret
box15f ENDP

;-----------------------------------------------------
; Box 16 - ROOM B: ROUND 2 vs VICTORIA MARSH (1850)
; Choices: 1-3   Time: 1=10s, 2=30s, 3=90s
; Sets: myTime = 300, inGame = 1 (game starts)
; Sets: sawTrap = 1 if choice 2 (spotted the bishop)
;-----------------------------------------------------
box16f PROC
    mov     esi, OFFSET box16Text
    mov     ebx, 3
    mov     myTime, 300
    mov     inGame, 1
    call    GetChoice
    mov     ecx, 10
    cmp     eax, 1
    je      b16Spend
    mov     ecx, 90
    cmp     eax, 3
    je      b16Spend
    mov     ecx, 30                 ; only choice 2 gets here
    mov     sawTrap, 1              ; spotted the bishop
b16Spend:
    sub     myTime, ecx
    ret
box16f ENDP

;-----------------------------------------------------
; Box 17 - ROUND 2: TRAP CHECK (no choice)
; Check box: show text, wait for 1; main decides
;-----------------------------------------------------
box17f PROC
    mov     esi, OFFSET box17Text
    mov     ebx, 1
    call    GetChoice
    ret
box17f ENDP

;-----------------------------------------------------
; Box 18 - ROUND 2: A FREE PAWN?
; Choices: 1-2   Time: 1=10s, 2=30s
;-----------------------------------------------------
box18f PROC
    mov     esi, OFFSET box18Text
    mov     ebx, 2
    call    GetChoice
    mov     ecx, 10
    cmp     eax, 1
    je      b18Spend
    mov     ecx, 30
b18Spend:
    sub     myTime, ecx
    ret
box18f ENDP

;-----------------------------------------------------
; Box 19 - ROUND 2: YOU KNOW THIS TRICK
; Choices: 1-2   Time: 1=10s, 2=10s
;-----------------------------------------------------
box19f PROC
    mov     esi, OFFSET box19Text
    mov     ebx, 2
    call    GetChoice
    sub     myTime, 10              ; both choices cost 10s
    ret
box19f ENDP

;-----------------------------------------------------
; Box 20 - ROUND 2: THE TRAP SPRINGS
; Continue box: show text, wait for 1
;-----------------------------------------------------
box20f PROC
    mov     esi, OFFSET box20Text
    mov     ebx, 1
    call    GetChoice
    ret
box20f ENDP

;-----------------------------------------------------
; Box 21 - ROUND 2: TRAP DODGED
; Choices: 1-2   Time: 1=10s, 2=90s
;-----------------------------------------------------
box21f PROC
    mov     esi, OFFSET box21Text
    mov     ebx, 2
    call    GetChoice
    mov     ecx, 10
    cmp     eax, 1
    je      b21Spend
    mov     ecx, 90
b21Spend:
    sub     myTime, ecx
    ret
box21f ENDP

;-----------------------------------------------------
; Box 22 - KNOCKED OUT IN ROUND 2
; Continue box: show text, wait for 1
; Sets: inGame = 0 (game ends)
;-----------------------------------------------------
box22f PROC
    mov     esi, OFFSET box22Text
    mov     ebx, 1
    mov     inGame, 0
    call    GetChoice
    ret
box22f ENDP

;-----------------------------------------------------
; Box 23 - ROUND 2: THE BRILLIANT FINISH (no choice)
; Check box: show text, wait for 1; main decides
;-----------------------------------------------------
box23f PROC
    mov     esi, OFFSET box23Text
    mov     ebx, 1
    call    GetChoice
    ret
box23f ENDP

;-----------------------------------------------------
; Box 43 - OUT OF TIME IN ROUND 2
; Continue box: show text, wait for 1
; Sets: inGame = 0 (game ends)
;-----------------------------------------------------
box43f PROC
    mov     esi, OFFSET box43Text
    mov     ebx, 1
    mov     inGame, 0
    call    GetChoice
    ret
box43f ENDP

;-----------------------------------------------------
; Box 24 - ROUND 2 WON!
; Continue box: show text, wait for 1
; Sets: wins = 2, inGame = 0 (game ends)
;-----------------------------------------------------
box24f PROC
    mov     esi, OFFSET box24Text
    mov     ebx, 1
    mov     wins, 2
    mov     inGame, 0
    call    GetChoice
    ret
box24f ENDP

;-----------------------------------------------------
; Box 25 - THE LOBBY (TWO WINS)
; Choices: 1-3
;-----------------------------------------------------
box25f PROC
    mov     esi, OFFSET box25Text
    mov     ebx, 3
    call    GetChoice
    ret
box25f ENDP

;-----------------------------------------------------
; Box 26 - ANALYSIS ROOM (MAGNUS)
; Choices: 1
; If studiedMagnus was already 1, show nothingNewMsg
; Sets: studiedMagnus = 1
;-----------------------------------------------------
box26f PROC
    mov     esi, OFFSET box26Text
    mov     ebx, 1
    cmp     studiedMagnus, 1
    jne     b26Show
    mov     esi, OFFSET nothingNewMsg
b26Show:
    mov     studiedMagnus, 1
    call    GetChoice
    ret
box26f ENDP

;-----------------------------------------------------
; Box 27 - YOUR FRIEND JORDAN (BEFORE MAGNUS)
; Choices: 1
;-----------------------------------------------------
box27f PROC
    mov     esi, OFFSET box27Text
    mov     ebx, 1
    call    GetChoice
    ret
box27f ENDP

;-----------------------------------------------------
; Box 28 - THE VIP ROOM vs MAGNUS CARLSEN (2800+)
; Choices: 1-2   Time: 1=5s, 2=5s
; Sets: myTime = 300, inGame = 1 (game starts)
;-----------------------------------------------------
box28f PROC
    mov     esi, OFFSET box28Text
    mov     ebx, 2
    mov     myTime, 300
    mov     inGame, 1
    call    GetChoice
    sub     myTime, 5               ; both choices cost 5s
    ret
box28f ENDP

;-----------------------------------------------------
; Box 29 - vs MAGNUS: KINGSIDE ATTACK
; Choices: 1-3   Time: 1=10s, 2=90s, 3=10s
;-----------------------------------------------------
box29f PROC
    mov     esi, OFFSET box29Text
    mov     ebx, 3
    call    GetChoice
    mov     ecx, 90
    cmp     eax, 2
    je      b29Spend
    mov     ecx, 10                 ; choices 1 and 3
b29Spend:
    sub     myTime, ecx
    ret
box29f ENDP

;-----------------------------------------------------
; Box 30 - vs MAGNUS: QUEENSIDE SQUEEZE
; Choices: 1-3   Time: 1=10s, 2=90s, 3=10s
;-----------------------------------------------------
box30f PROC
    mov     esi, OFFSET box30Text
    mov     ebx, 3
    call    GetChoice
    mov     ecx, 90
    cmp     eax, 2
    je      b30Spend
    mov     ecx, 10                 ; choices 1 and 3
b30Spend:
    sub     myTime, ecx
    ret
box30f ENDP

;-----------------------------------------------------
; Box 31 - vs MAGNUS: THE CRITICAL MOMENT
; Choices: 1-3   Time: 1=10s, 2=30s, 3=90s
;-----------------------------------------------------
box31f PROC
    mov     esi, OFFSET box31Text
    mov     ebx, 3
    call    GetChoice
    mov     ecx, 10
    cmp     eax, 1
    je      b31Spend
    mov     ecx, 30
    cmp     eax, 2
    je      b31Spend
    mov     ecx, 90
b31Spend:
    sub     myTime, ecx
    ret
box31f ENDP

;-----------------------------------------------------
; Box 32 - vs MAGNUS: HE TAKES OVER
; Choices: 1-3   Time: 1=0s (resign), 2=30s, 3=10s
;-----------------------------------------------------
box32f PROC
    mov     esi, OFFSET box32Text
    mov     ebx, 3
    call    GetChoice
    mov     ecx, 30
    cmp     eax, 2
    je      b32Spend
    mov     ecx, 10
    cmp     eax, 3
    je      b32Spend
    mov     ecx, 0                  ; resign: no time used
b32Spend:
    sub     myTime, ecx
    ret
box32f ENDP

;-----------------------------------------------------
; Box 33 - vs MAGNUS: CLOCK CHECK (no choice)
; Check box: show text, wait for 1; main decides
;-----------------------------------------------------
box33f PROC
    mov     esi, OFFSET box33Text
    mov     ebx, 1
    call    GetChoice
    ret
box33f ENDP

;-----------------------------------------------------
; Box 34 - vs MAGNUS: TIME SCRAMBLE
; Choices: 1-2   Time: 1=5s, 2=all of it (myTime = 0)
;-----------------------------------------------------
box34f PROC
    mov     esi, OFFSET box34Text
    mov     ebx, 2
    call    GetChoice
    sub     myTime, 5
    cmp     eax, 1
    je      b34Done
    mov     myTime, 0               ; choice 2: flag falls
b34Done:
    ret
box34f ENDP

;-----------------------------------------------------
; Box 35 - vs MAGNUS: THE ENDGAME (YOU'RE PREPARED)
; Choices: 1-3   Time: 1=30s, 2=10s, 3=90s
;-----------------------------------------------------
box35f PROC
    mov     esi, OFFSET box35Text
    mov     ebx, 3
    call    GetChoice
    mov     ecx, 30
    cmp     eax, 1
    je      b35Spend
    mov     ecx, 10
    cmp     eax, 2
    je      b35Spend
    mov     ecx, 90
b35Spend:
    sub     myTime, ecx
    ret
box35f ENDP

;-----------------------------------------------------
; Box 36 - vs MAGNUS: THE SQUEEZE
; Choices: 1-3   Time: 1=30s, 2=10s, 3=90s
;-----------------------------------------------------
box36f PROC
    mov     esi, OFFSET box36Text
    mov     ebx, 3
    call    GetChoice
    mov     ecx, 30
    cmp     eax, 1
    je      b36Spend
    mov     ecx, 10
    cmp     eax, 2
    je      b36Spend
    mov     ecx, 90
b36Spend:
    sub     myTime, ecx
    ret
box36f ENDP

;-----------------------------------------------------
; Box 37 - MAGNUS'S RESPECT (BEST ENDING)
; Continue box: show text, wait for 1
; Sets: inGame = 0 (game ends)
;-----------------------------------------------------
box37f PROC
    mov     esi, OFFSET box37Text
    mov     ebx, 1
    mov     inGame, 0
    call    GetChoice
    ret
box37f ENDP

;-----------------------------------------------------
; Box 38 - A HARD-FOUGHT LOSS
; Continue box: show text, wait for 1
; Sets: inGame = 0 (game ends)
;-----------------------------------------------------
box38f PROC
    mov     esi, OFFSET box38Text
    mov     ebx, 1
    mov     inGame, 0
    call    GetChoice
    ret
box38f ENDP

;-----------------------------------------------------
; Box 39 - A QUICK HANDSHAKE
; Continue box: show text, wait for 1
; Sets: inGame = 0 (game ends)
;-----------------------------------------------------
box39f PROC
    mov     esi, OFFSET box39Text
    mov     ebx, 1
    mov     inGame, 0
    call    GetChoice
    ret
box39f ENDP

;-----------------------------------------------------
; Box 40 - YOUR FLAG FALLS
; Continue box: show text, wait for 1
; Sets: inGame = 0 (game ends)
;-----------------------------------------------------
box40f PROC
    mov     esi, OFFSET box40Text
    mov     ebx, 1
    mov     inGame, 0
    call    GetChoice
    ret
box40f ENDP

;-----------------------------------------------------
; Box 41 - THE EVENT ENDS
; Ending: show text, wait for any key, then THE END
;-----------------------------------------------------
box41f PROC
    mov     edx, OFFSET box41Text
    call    ShowBox
    call    WaitMsg
    ret
box41f ENDP

;-----------------------------------------------------
; Box 42 - A PICTURE WITH MAGNUS
; Ending: show text, wait for any key, then THE END
;-----------------------------------------------------
box42f PROC
    mov     edx, OFFSET box42Text
    call    ShowBox
    call    WaitMsg
    ret
box42f ENDP

END main