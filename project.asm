#im using MARS4_5.jar to build and run
#input and output files should be in the same file as MARS.jar
#omar takhman 1230002


.data
	input_text:      .asciiz "Enter input file name: "
	output_text:     .asciiz "Enter output file name: "
	err_open_in:    .asciiz "Error camt open input file\n"
	err_open_out:   .asciiz "Error cant open output file\n"
	max_msg:        .asciiz "Maximum clique size: "
	vert_msg:       .asciiz "Vertices in maximum clique: "
	no_clique_msg:  .asciiz "No cliques detected\n"
	newline:        .asciiz "\n"
	space:          .asciiz " "

	in_file:        .space 64
	out_file:       .space 64
	buffer:         .space 256
	adj_matrix:     .align 2
			.space 100
	num_buf:        .space 4

.text
.globl main

main:
#get input file name
	li $v0, 4
	la $a0, input_text
	syscall

	li $v0, 8
	la $a0, in_file
	li $a1, 64
	syscall
    
#remove newline from file
	la $t0, in_file
remove_newline_in:
	lb $t1, ($t0)
	beqz $t1, open_input_file
	li $t2, 10
	beq $t1, $t2, found_newline_in
	addi $t0, $t0, 1
	j remove_newline_in
found_newline_in:
	sb $zero, ($t0)

open_input_file:
#open file
	li $v0, 13
	la $a0, in_file
	li $a1, 0
	li $a2, 0
	syscall

	bltz $v0, input_error
	move $s0, $v0 ####

#read file
	li $v0, 14
	move $a0, $s0
	la $a1, buffer
	li $a2, 256
	syscall
    
#close input file
	li $v0, 16
	move $a0, $s0
	syscall

	la $t0, buffer
	li $t1, 5
	la $t2, adj_matrix
    
#skip the first row (header)
skip_fl:
	lb $t3, ($t0)
	addi $t0, $t0, 1
	li $t4, 10
	bne $t3, $t4, skip_fl

parse_matrix:
	li $s1, 0#row count
parse_rows:
	bge $s1, $t1, parse_done

    #skip row label cuz useless
skip_label:
	lb $t3, ($t0)
	addi $t0, $t0, 1
	li $t4, '0'
	blt $t3, $t4, skip_label
	li $t4, '9'
	bgt $t3, $t4, skip_label

#read 5 numbers
	li $s2, 0#counts columns
read_row:
	bge $s2, $t1, end_row
    
find_digit:
	lb $t3, ($t0)
	addi $t0, $t0, 1
	li $t4, '0'
	blt $t3, $t4, find_digit
	li $t4, '9'
	bgt $t3, $t4, find_digit

#convert to int
	addi $t3, $t3, -48
    
	mul $t4, $s1, $t1
	add $t4, $t4, $s2
	sll $t4, $t4, 2
	add $t4, $t2, $t4
    	sw $t3, ($t4)

	addi $s2, $s2, 1
	j read_row

end_row:
	addi $s1, $s1, 1
	j parse_rows

parse_done:

#using brute force
	li $s3, 0#biggest
	li $s4, 0#mask

	li $t0, 1
check_subsets:
	li $t1, 32
	bge $t0, $t1, subsets_done

#count bits
	move $t2, $t0
	li $t3, 0 #count = 0
count_bits:
	beqz $t2, count_done
	andi $t4, $t2, 1
	beqz $t4, skip_bit
	addi $t3, $t3, 1
skip_bit:
	srl $t2, $t2, 1
	j count_bits

count_done:
#skip if size < 2
	li $t9, 2
	blt $t3, $t9, next_subset
    
#skip if not bigger than current
	ble $t3, $s3, next_subset
    
#check cliquew
	li $t5, 1
	li $s5, 0
check_pairs_outer:
	li $t6, 5
	bge $s5, $t6, check_done

#check if vertex i is in subset
	move $t7, $t0
	srlv $t7, $t7, $s5
	andi $t7, $t7, 1
	beqz $t7, next_i

	li $s6, 0
check_pairs_inner:
	bge $s6, $t6, next_i

#wkip if i==j
	beq $s5, $s6, next_j

#check if vertex j is in subset
	move $t7, $t0
	srlv $t7, $t7, $s6
	andi $t7, $t7, 1
	beqz $t7, next_j

#check for connection between i and j
#calc address of adj_matrix[i][j]
	la $t2, adj_matrix
	mul $t7, $s5, $t6
	add $t7, $t7, $s6
	sll $t7, $t7, 2
	add $t7, $t2, $t7

	lw $t8, ($t7)

#no connection then not clique
	beqz $t8, not_clique

next_j:
	addi $s6, $s6, 1
	j check_pairs_inner

next_i:
	addi $s5, $s5, 1
	j check_pairs_outer

not_clique:
	li $t5, 0

check_done:
#update best if its clique
	beqz $t5, next_subset
	move $s3, $t3
	move $s4, $t0

next_subset:
	addi $t0, $t0, 1
	j check_subsets

subsets_done:

#get output file name
	li $v0, 4
	la $a0, output_text
	syscall

	li $v0, 8
	la $a0, out_file
	li $a1, 64
	syscall

#rem,ove newline from the name of file
	la $t0, out_file
remove_newline_out:
	lb $t1, ($t0)
	beqz $t1, open_output_file
	li $t2, 10
	beq $t1, $t2, found_newline_out
	addi $t0, $t0, 1
	j remove_newline_out
found_newline_out:
	sb $zero, ($t0)

open_output_file:
	li $v0, 13
	la $a0, out_file
	li $a1, 1
	li $a2, 0
	syscall

	bltz $v0, output_error
	move $s7, $v0

#write results if clique size >= 2
	li $t0, 2
	blt $s3, $t0, no_clique_found

	#write max clique size
	li $v0, 15
	move $a0, $s7
	la $a1, max_msg
	li $a2, 21
	syscall
    
#convert size to string (ascii) +48
	la $t0, num_buf
	addi $t1, $s3, 48
	sb $t1, ($t0)
	li $t1, 10#newline
	sb $t1, 1($t0)

	li $v0, 15
	move $a0, $s7
	la $a1, num_buf
	li $a2, 2
	syscall

#write max vert msg
	li $v0, 15
	move $a0, $s7
	la $a1, vert_msg
	li $a2, 28
	syscall

	li $s0, 0
	li $t9, 0
write_vertices:
	li $t0, 5
	bge $s0, $t0, write_done

	#check if its best mask
	move $t1, $s4
	srlv $t1, $t1, $s0
	andi $t1, $t1, 1
	beqz $t1, next_vertex
	
#put space before vertix except first one
	beqz $t9, skip_space
	li $v0, 15
	move $a0, $s7
	la $a1, space
	li $a2, 1
	syscall
skip_space:
	li $t9, 1#set flag

#write vertix number
	 la $t0, num_buf
	move $t1, $s0
	#convert number to string +48
	addi $t1, $t1, 48
	sb $t1, ($t0)

	li $v0, 15
	move $a0, $s7
	la $a1, num_buf
	li $a2, 1
	syscall

next_vertex:
	addi $s0, $s0, 1
	j write_vertices

write_done:
	li $v0, 15
	move $a0, $s7
	la $a1, newline
	li $a2, 1
	syscall

	j close_file

no_clique_found:
	li $v0, 15
	move $a0, $s7
	la $a1, no_clique_msg
	li $a2, 20
	syscall

close_file:
#close file
	li $v0, 16
	move $a0, $s7
	syscall
	
	j exit


#errors print
input_error:
	li $v0, 4
	la $a0, err_open_in
	syscall
	j exit

output_error:
	li $v0, 4
	la $a0, err_open_out
	syscall

exit:
	li $v0, 10
	syscall
