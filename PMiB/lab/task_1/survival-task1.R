# Solve the problem without using any survival libraries, just plain R and math, based on the equations from the lectures; you can load libraries (e.g., car, fore recoding variables, ggplot2, etc), but unrelated to survival analysis or stochastic processes.
You can use the attached examples, the lecture slides, but no AI tools or searches.

# Deadline: November 15th 23:59

# Deliverables:
# a short report with the following:
#   a description of your solution, 
#   any images you created
# attached R code
# declaration of not using illegal tools

###############################################
# The analysis will be based on the data in the file covidsm.csv
#

##################################################
# fields:
# start: the date the person experienced symptoms (here day 0)
# end: the day when the end status was registered
# endstatus: 1 - in progress, 2 - recovered, 3 - died
# hospentry, hospexit: days the hospitalization happened relative to symptoms (you can ignore it in this task, but it is a potential competing risk state, for the willing)
# sex: 0 - male, 1 - female
# age
###################################################

# Problem 1
# calculate the survival function
# for all patients, and for men and women separately



# Problem 2
# calculate the transition probabilities (from symptoms to healthy and from symnptoms to death) as a function of time (starting from the day of symptoms, treat it as competing risk problems, one event happens: recovery or death) 

# having these probabilities, you can derive the proportions of recovered, hospitalized and dead as a function of time 




