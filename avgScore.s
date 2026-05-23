.data 

orig: .space 100	# In terms of bytes (25 elements * 4 bytes each)
sorted: .space 100

str0: .asciiz "Enter the number of assignments (between 1 and 25): "
str1: .asciiz "Enter score: "
str2: .asciiz "Original scores: "
str3: .asciiz "Sorted scores (in descending order): "
str4: .asciiz "Enter the number of (lowest) scores to drop: "
str5: .asciiz "Average (rounded down) with dropped scores removed: "
space: .asciiz " "
newline: .asciiz "\n"
str6: .asciiz "All scores dropped!"

.text 

# This is the main program.
# It first asks user to enter the number of assignments.
# It then asks user to input the scores, one at a time.
# It then calls selSort to perform selection sort.
# It then calls printArray twice to print out contents of the original and sorted scores.
# It then asks user to enter the number of (lowest) scores to drop.
# It then calls calcSum on the sorted array with the adjusted length (to account for dropped scores).
# It then prints out average score with the specified number of (lowest) scores dropped from the calculation.
main: 
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	la $a0, str0 
	li $v0, 4 
	syscall 
	li $v0, 5	# Read the number of scores from user
	syscall
	
	# Your code here to handle invalid number of scores (can't be less than 1 or greater than 25)
	# DONE (EC)
	check:
		slti $t0, $v0, 26
		beq $t0, $zero, notAllowed # the case where numScores >= 26 ($t0 = 0)
	
		slti $t0, $v0, 1
		bne $t0, $zero, notAllowed # the case where numScores < 1 ($t0 = 1)
	
		j cnt	# move on to cnt if $v0 is within range
	
	notAllowed:
		li $v0, 4
		la $a0, str0
		syscall
		
		li $v0, 5
		syscall
		
		j check
#*******************************************************************************

cnt:
	move $s0, $v0	# $s0 = numScores
	move $t0, $0
	la $s1, orig	# $s1 = orig
	la $s2, sorted	# $s2 = sorted
loop_in:
	li $v0, 4 
	la $a0, str1 
	syscall 
	sll $t1, $t0, 2
	add $t1, $t1, $s1 # $t1 HOLDS THE ADDRESS OF ARRAY S1 + $t1... REMEMBER FOR FINAL
	li $v0, 5	# Read elements from user
	syscall
	sw $v0, 0($t1)
	addi $t0, $t0, 1
	bne $t0, $s0, loop_in
	
	move $a0, $s0
	jal selSort	# Call selSort to perform selection sort in original array
	
	li $v0, 4 
	la $a0, str2 
	syscall
	move $a0, $s1	# More efficient than la $a0, orig
	move $a1, $s0
	jal printArray	# Print original scores
	li $v0, 4 
	la $a0, str3 
	syscall 
	move $a0, $s2	# More efficient than la $a0, sorted
	jal printArray	# Print sorted scores
	
	li $v0, 4 
	la $a0, str4 
	syscall 
	li $v0, 5	# Read the number of (lowest) scores to drop
	syscall
	
	# Your code here to handle invalid number of (lowest) scores to drop (can't be less than 0, or 
	# greater than the number of scores). Also, handle the case when number of (lowest) scores to drop 
	# equals the number of scores. 
	
	# DONE (EC)
	
	dropLoop:
		beq $v0, $s0, dropEmAll
		
		slti $t1, $v0, 0
		bne $t1, $zero, fail
		
		slt $t1, $s0, $v0
		bne $t1, $zero, fail
		
		j cont
	fail:
		li $v0, 4
		la $a0, str4
		syscall
		
		li $v0, 5
		syscall
		
		j dropLoop 
		
	dropEmAll:
		li $v0, 4
		la $a0, str6
		syscall
		
		j end
#*******************************************************************************

cont:	
	
	move $a1, $v0
	sub $a1, $s0, $a1	# numScores - drop
	move $a0, $s2
	jal calcSum	# Call calcSum to RECURSIVELY compute the sum of scores that are not dropped
	
	# Your code here to compute average and print it (you may also end up having some code here to help 
	# handle the case when number of (lowest) scores to drop equals the number of scores
	
	# DONE (MANDITORY)
	
	div $v0, $a1
	mflo $s3
	
	li $v0, 4
	la $a0, str5
	syscall
	
	li $v0, 1
	add $a0, $s3, $zero
	syscall
#*******************************************************************************

end:	lw $ra, 0($sp)
	addi $sp, $sp, 4
	li $v0, 10 
	syscall
	
	
# printList takes in an array and its size as arguments. 
# It prints all the elements in one line with a newline at the end.
printArray:
	# Your implementation of printList here
	addi $t0, $zero, 0	# i = 0
	move $t3, $a0	# syscall is gonna manipulate $a0, so we store it in $t3
	printLoop:
		sll $t1, $t0, 2
		add $t1, $t1, $t3
		lw $t2, 0($t1)
		
		li $v0, 1
		add $a0, $t2, $zero
		syscall
		
		li $v0, 4
		la $a0, space
		syscall
		
		addi $t0, $t0, 1	# i++
		bne $t0, $a1, printLoop	# while i < length
		
	li $v0, 4
	la $a0, newline
	syscall
	
	jr $ra
	
# selSort takes in the number of scores as argument. 
# It performs SELECTION sort in descending order and populates the sorted array
selSort:
addiu $t0, $zero, 0 	# array index = 0
	
	Insertloop:	
		sll $t1, $t0, 2		# Shift logical left to get next mem location (4 byters)
		add $t1, $t1, $s1	# $t1 = memory shift + base Address
		lw $t2, 0($t1)		# load the word from orgi[i] into $t2
	
		sll $t3, $t0, 2
		add $t3, $t3, $s2
		sw $t2, 0($t3)
	
		addi $t0, $t0, 1
		bne $t0, $a0, Insertloop
		
		# prepare for selection sort
		# $t0 = i, #t1 = j, $t7 = maxIndex
		
	
	prep:
		addiu $t8, $a0, -1	# outer for loop range is to len -1
		addiu $t0, $zero, 0 	# outer for loop starts at i = 0
		
	outerLoop:
		slt $t9, $t0, $t8	# $t9 = 1 if i < len - 1
		beq $t9, $zero, return	# if $t9 = 0, then i >= len - 1 (out of range) goto return
		
		addu $t7, $zero, $t0 	# maxIndex = i = $t0
		# prep inner loop
		addi $t1, $t0, 1	# #t1 = j = i + 1 where # t0 = i
	
	innerLoop:
	
		slt $t9, $t1, $a0	# inner loop range is j < len
		beq $t9, $zero, swap	# if $t9 = 0, then j >= len goto swap
		
		sll $t2, $t1, 2
		add $t2, $t2, $s2
		lw $t3, 0($t2)		# word at sort[j]
		
		sll $t4, $t7, 2
		add $t4, $t4, $s2
		lw $t5, 0($t4)		# word at sort[maxInt]
		
		slt $t6, $t5, $t3 	# $t6 = 1 if sort[maxIndex] < sort[j]; 0 otherwise
		beq $t6, $zero, noMax	# if $t6 = 0, then sort[maxIndex] >= sort[j]
		
		add $t7, $t1, $zero	# maxIndex = j if we didn't branch above...
		
	noMax:
		addi $t1, $t1, 1
		j innerLoop
	
	swap:
		sll $t2, $t7, 2	
		add $t2, $t2, $s2	# $t2 holds the address if maxIndex * 4 + (baseAddy of sort)
		lw $t3, 0($t2)		# t3 = sorted[maxIndex]
		
		sll $t4, $t0, 2
		add $t4, $t4, $s2	# t4 holds the address of i * 4 + (baseAddy of sort)
		lw $t5, 0($t4)		# t5 = sorted[i]
		
		sw $t5, 0($t2)
		sw $t3, 0($t4)
		
		
		addi $t0, $t0, 1
		j outerLoop

	return:
		jr $ra
	
# calcSum takes in an array and its size as arguments.
# It RECURSIVELY computes and returns the sum of elements in the array.
# Note: you MUST NOT use iterative approach in this function.
calcSum:
	# Your implementation of calcSum here
	addi $sp, $sp, -8
	sw $ra, 4($sp)
	sw $a1, 0($sp)
	
	slt $t1, $zero, $a1 #basecase
	beq $t1, $zero, return0
	
	addi $a1, $a1, -1
	
	jal calcSum
	
	move $t0, $v0
	
	lw $a1, 0($sp) 	#restore OG length since the recurssion in line 256 subtracts until it equals 0
	addi $t2, $a1, -1	# with OG length, lets get the len -1 (INDEX)
	
	sll $t2, $t2, 2		# we have $t2 = len -1... now lets get byte offset (INDEX to Byte offset)
	add $t2, $t2, $a0	# add offset to the base addy
	lw $t3, 0($t2)		# load the word from addy $t2
	
	add $v0, $t0, $t3
	
	j endRecursion
	
return0:
	li $v0, 0
	j endRecursion
		
endRecursion:
	lw $ra, 4($sp)
	addi $sp, $sp, 8
	
	jr $ra
	
