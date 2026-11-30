# Atari800Pong
A pong clone written in 6502 asm for the Atari 800

I wrote this to gain an understanding of how the Atari 800 works. 
I learned a lot about the hardware and how the software interacts with it. (Such as the hardware registers on the CTIA chip being completely different variables based on if you are reading or writing from the address)

This was written to be compiled with ca65, and tested on the Atari800 emulator. 

No AI was used in the development of this software.

I don't recommend playing this, it's not a good version of pong, but that wasn't the point of me developing this software.



Known Issues:

-Score increments through the entire font after 0-9

-Game has no win condition
