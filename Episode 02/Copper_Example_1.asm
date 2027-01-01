; $VER: copper_example_1.asm 1.0 (07.12.26)
;
; Copper_Example_1.asm
; This example shows a basic Copperlist, how to activate Copper DMA and how to
; make the Copper execute a Copperlist.
;
; The example Copperlist creates a simple display that shows a black top & 
; bottom border and a red center section. It will run until the user presses
; the left mouse button.
;
; The startup/exit code was written by Photon of Scoopex.
; The joystick/mouse reading code is based on code found on eab.abime.net.
; Remaining code was written by me, Jeroen Knoester.
;
; Author: Jeroen Knoester
; Version: 1.0
; Revision: 20261207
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
		; This example focusses on the Copper, which is a small co-processor 
		; that is part of the Amiga custom chipset. It notably only has three
		; instructions: move, wait and skip.
		;
		; Using the Copper means writing a program using these three 
		; instructions. These programs are called Copperlists and can set
		; custom chip registers at very precise moments in time, allowing 
		; (amongst other things) for the ability to achieve all sorts of 
		; interesting visual effects.
		;
		;
		; For this example, we will be using the following new registers*:
		; DMACON ($dff096)	- this register changes which DMA channels are 
		;					  active. DMA Channels include sprites, bitplanes,
		;					  the Copper, the Blitter, etc.
		;
		; COP1LCH ($dff080) &
		; COP1LCL ($dff082)	- these two registers contain the location in 
		;					  memory where the main Copperlist is stored.
		; COP1LC  ($dff080)	- denotes the 32 bit pointer contained in COP1LCH
		;					  & COP1LCL.
		; 
		; COPJMP1 ($dff088)	- writing to this register notifies the Copper
		;					  that the main Copperlist address has changed. To
		;					  successfully update the Copperlist address, 
		;					  first write to COP1LCH/COP1LCL, then write to 
		;					  COPJMP1.
		;
		;					  Note: at the start of every new frame, the Copper
		;					  will automatically run from whatever address is
		;					  stored in COP1LCH/COP1LCL. This means no write to
		;					  COPJMP1 is needed to simply update the address 
		;					  for use in the next frame. 
		;
		;					  The write to COPJMP1 is only needed to have the
		;					  Copper jump to the address in COP1LCH/COP1LCL 
		;					  immediately.
		;
		; *) Only registers not explained in prior examples are listed.

		; Main code starts here
_main	lea.l	custombase,a6		; A6 points to custombase ($dff000)

		; Enable the Copper
		move.w	#DMAF_SETCLR|DMAF_MASTER|DMAF_COPPER,dmacon(a6)	; DMACON set to enable Copper
	
		; Set the Copper
		lea.l	copperlist,a0		; A0 points to the Copperlist
		move.l	a0,cop1lc(a6)		; Write pointer to Copperlist into Copperlist 1 location
		move.w	#$1,copjmp1(a6)		; Enables the Copperlist - you can also just wait one frame

		; The main loop
.mainloop
		jsr		WaitEOF				; Wait for the end of the current frame
		bsr		ReadInput			; Read the joystick & mouse buttons

		btst	#10,d7				; Test if the left mouse button is pressed
		beq		.mainloop
		
		; Mouse button was pressed, deactivate Copper DMA and exit the program
		move.l	#DMAF_MASTER|DMAF_COPPER,dmacon(a6)
		rts
		
		; The Amiga chipset can only access some of the potential total
		; memory the system can address. This memory is called chip memory and
		; it always starts at address $0. Depending on the version of the 
		; Agnus/Alice chip in the Amiga, maximum total size of chipmemory is 
		; limited to either 512KB, 1024KB or 2048KB.
		;
		; Any other memory is called fast memory* and cannot be accessed by the
		; custom chips.
		;
		; As the Copper is part of the Amiga chipset, it too is limited to 
		; accessing chip memory. This means any Copperlist must be stored in
		; chip memory. To do so, the assembler must be instructed to put it 
		; there. This is done using a special type of section.
		;
		; The assembler used for making these examples is VASM and for this
		; particular assembler, the section type to define an area of 
		; chipmemory is data_c. Other assemblers might require a different
		; section type or directive (as found in their documentation). 
		;
		; *) there is a third type of memory called slow memory. For the
		;    purposes of this series, this type of memory will be considered to
		;    be fast memory because it too cannot be accessed by the custom 
		;    chips. 
		;
		;    Do note that this is merely done to not overcomplicate things as 
		;    A500 trapdoor/slow memory and real fast memory are very different 
		;    things.
		

		; Define a chipmemory section called gfxdata
		section	gfxdata,data_c
		cnop	0,2
		
		; The Copperlist
copperlist	dc.w	$0180,$0000	; Change the background colour to black
			dc.w	$2c05,$fffe
			dc.w	$0180,$04a4	; Change the background colour to green
			dc.w	$ffdf,$fffe		; Wait until the last position of line 255 / PAL wait
			; copper internally counts from line 0 to ff and then wraps
			; after waiting for $ffdf,$fffe the next Copper line is 0
			dc.w	$2c05,$fffe ; equivalent to waiting for $2c + $100 = $12c = line 300.
			dc.w	$0180,$0000	; Change background colour back to black
			dc.w	$ffff,$fffe		; Wait forever
		; PAL Amiga's normally show screens that end at a vertical position 
		; that exceeds rasterline 255 (the top of a normal PAL screen is 
		; line 44, the bottom is line 299).
		;
		; The Copper can only count up to 255 vertical positions, after 
		; reaching line 255 it resets its vertical counter to zero.
		;
		; This can be a problem because the Copper WAIT instruction waits 
		; until the raster position is equal to *or greater than* the value
		; being waited for. This means that waiting on positions beyond 
		; vertical position 255 needs a bit of trickery. The solution is to 
		; wait for the end of rasterline 255.
		;
		; After this, waiting on the required line number minus 256 will work.
		; (i.e. to wait on line 260, first wait for the end of line 255 and 
		; then wait for line 4)
			

		; Copper instruction basics:
		;
		; Copper instructions are always in the form of two words. The least
		; significant bit of the first and/or second word determine which
		; instruction the two words refer to.
		;
		; MOVE	- Set a given register to the given value
		; Word 1: bit 0 must be set to 0
		;         sets which register to change
		; Word 2: what value to give the register
		;
		;		  Format:	REGISTER,VALUE
		;		  Example:	$0180,$0fff	; Set COLOR00 to white
		;
		;         The register is given as an offset to the starting address 
		;		  of the custom chipset. So, to set COLOR00 ($dff180), we set
		;		  word 1 to $0180.
		;
		; WAIT	- Wait until a specific time
		; Word 1: bit 0 must be set to 1
		;		  sets the desired vertical and horizontal position to wait
		;		  for.
		; Word 2: bit 0 must be set to 0
		;		  sets the mask to apply to the comparison value
		;
		;		  Format:	VERTICAL<<8|HORIZONTAL|1,MASK
		;		  Example:  $7050,$fffe	; Wait until reaching rasterline 112
		;								; and horizontal position 80
		;
		;		  The mask value is set to $fffe to compare both vertical and 
		;		  horizontal position, $ff00 to compare only vertical position
		;		  and $00fe to only compare horizontal position.
		;
		; SKIP	- Skip the next instruction if the condition is false
		;         (not used in example)
		; Word 1: bit 0 must be set to 1
		;		  sets the desired vertical and horizontal position to check
		;		  for. If the rasterposition is equal to or greater than the
		;		  given position, the next Copper instruction will be skipped
		; Word 2: bit 1 must be set to 1
		;		  sets the mask to apply to the comparison value
		;
		;		  Format:	VERTICAL<<8|HORIZONTAL|1,MASK|1
		;		  Example:  $6076,$ffff	; Skip if raster position greater than
		;								; or equal to rasterline 90
		;								; and horizontal position 118
		;
		;		  The mask value is set to $ffff to compare both vertical and 
		;		  horizontal position, $ff00 to compare only vertical position
		;		  and $00ff to only compare horizontal position.
; End of File