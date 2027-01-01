; $VER: colour_example.asm 1.0 (08.12.26)
;
; Colour_Example_1.asm
; This example shows changing colour 0 using the CPU.
;
; The example simple display that changes colour 0 to purple. It will run 
; until the user presses the left mouse button.
;
; The startup/exit code was written by Photon of Scoopex.
; The joystick/mouse reading code is based on code found on eab.abime.net.
; Remaining code was written by me, Jeroen Knoester.
;
; Author: Jeroen Knoester
; Version: 1.0
; Revision: 20261208
;
; Assembled using VASM in Amiga-link mode.
; TAB size = 4 spaces

; Includes (OS includes assume at least NDK 1.3) 
	include exec/types.i
	include	exec/exec.i
	include hardware/custom.i
	include hardware/dmabits.i
	include hardware/intbits.i
	include hardware/cia.i

	include	debug.i
	include Copper_Example.i
	include Support.i

; External references
	XREF	WaitEOF
	XREF	WaitRaster
	
; Constants
custombase	EQU	$dff000

; Start of code
		section code,code
		
		; Background information:
		; 
		; The Amiga custom chipset is accessed/used by writing values to
		; specific addresses in memory (i.e. it is memory mapped). These 
		; addresses are called registers and each has it's own specific
		; function (such as changing a colour on screen, starting the Blitter,
		; setting where in memory a sample is located, etc).
		;
		; The chipset registers start at address $dff000
		;
		; This example focusses on colour selection via color 0.		;
		;
		; For this example, we will be using the following new registers*:
		;
		; COLOR00 ($dff180)	- the first entry into the color palette. Colour 0
		;					  is used for the background. There are a total of
		;					  32 colour palette entries (COLOR00 to COLOR31).
		;					  These colours are stored in order, with each 
		;					  colour taking up 2 bytes.
		;
		; In custom.i, colours start at offset <color>, which refers to 
		; colour 0. Each colour takes two bytes, so to get colour 1 the offset
		; would be color+2. Colour 2 is color+4, etc.
		;
		; *) Only registers not explained in prior examples are listed.

		; Main code starts here
_main	lea		custombase,a6		; A6 points to custombase ($dff000)

		move.w	#$ff0,color(a6)		; Write $f00 to $dff000 + colour = $dff000 + $180 = $dff180

.mainloop
		jsr		WaitEOF				; Wait for the end of the current frame
		bsr		ReadInput			; Read the joystick & mouse buttons

		btst	#10,d7				; Test if the left mouse button is pressed
		beq		.mainloop
		
		; Mouse button was pressed, exit the program
		rts
		
		; Colours on the Amiga are defined as RGB (Red, Green, Blue) values.
		; Each colour component can run from 0-15, where 15 denotes the
		; maximum value a compontent can have. This means the Amiga can 
		; display up to 16*16*16=4096 unique colours.
		;
		; The colour registers use the bottom 12 bits to contain a colour
		; value: the least significant four bits contain the blue value,
		;        the next four bits contain the green value,
		;        the next four bits contain the red value,
		;        the most significant four bits should always contain zero.
		;
		; It is generally more convenient to use hexadecimal notation for
		; colour codes (as this shows the separate components better).
		;
		; Example colours:
		; Pure black	-	$000
		; Pure white	-	$fff
		; Medium grey	-	$777
		; Pure red		-	$f00
		; Pure green	-	$0f0
		; Pure blue		-	$00f
		; Murky yellow	-	$990
		; Deep purple	-	$202
		; etc.

colour_purple	dc.w	$202

; End of File