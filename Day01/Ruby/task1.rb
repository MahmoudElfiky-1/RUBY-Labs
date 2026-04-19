puts "Enter the number of scores:"


num_of_subs = gets.to_i
unless num_of_subs > 0 and num_of_subs.is_a?(Integer)
    puts "Invalid number of scores. Please enter a positive integer"
    exit
end
sum = 0
max= -Float::INFINITY
min = Float::INFINITY
for i in 1..num_of_subs
    puts "Enter score number #{i}:"
    sub = gets.chomp
    if sub.to_i > max
        max = sub.to_i
    end
    if sub.to_i < min
        min = sub.to_i
    end
    sum += sub.to_i
end
avg = sum.to_f/num_of_subs
puts "The average is #{avg}"
puts "Max score is #{max}"
puts "Min score is #{min}"
case avg
when (100>=avg and avg>=90)
    puts "Grade: A"
when 80...90
    puts "Grade: B"
when 70...80
    puts "Grade: C"
when 60...70
    puts "Grade: D" 
when 0...60
    puts "Grade: F"
else    puts "Invalid average score"
end


