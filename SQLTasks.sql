/* Q1: Some of the facilities charge a fee to members, but some do not.
Please list the names of the facilities that do. */
    Badminton Court, Table Tennis, Snooker Table, and Pool Table

/* Q2: How many facilities do not charge a fee to members? */
     4

/* Q3: How can you produce a list of facilities that charge a fee to members,
where the fee is less than 20% of the facility's monthly maintenance cost?
Return the facid, facility name, member cost, and monthly maintenance of the
facilities in question. */

SELECT facid, name, membercost, monthlymaintenance FROM `Facilities`  
WHERE membercost<(monthlymaintenance*0.2) AND membercost!=0

/* Q4: How can you retrieve the details of facilities with ID 1 and 5?
Write the query without using the OR operator. */

SELECT * FROM `Facilities` WHERE facid IN (1,5)

/* Q5: How can you produce a list of facilities, with each labelled as
'cheap' or 'expensive', depending on if their monthly maintenance cost is
more than $100? Return the name and monthly maintenance of the facilities
in question. */

SELECT *,
CASE WHEN monthlymaintenance<100 THEN 'Cheap'
ELSE'Expensive'END AS monthlymaintenance
FROM `Facilities`  

/* Q6: You'd like to get the first and last name of the last member(s)
who signed up. Do not use the LIMIT clause for your solution. */

SELECT firstname, surname, joindate from `Members` 
Where joindate= (SELECT max(joindate) from Members)

/* Q7: How can you produce a list of all members who have used a tennis court?
Include in your output the name of the court, and the name of the member
formatted as a single column. Ensure no duplicate data, and order by
the member name. */

SELECT concat(m.firstname, ' ', m.surname) AS 'Member Name', 
F.name AS 'Tennis Court'
From Members m
Join Bookings b
ON m.memid= b.memid
JOIN Facilities f
ON b.facid= f.facid
Where f.facid=0 or f.facid=1
Group by concat(m.firstname, m.surname)
Order by concat(m.firstname, m.surname)


/* Q8: How can you produce a list of bookings on the day of 2012-09-14 which
will cost the member (or guest) more than $30? Remember that guests have
different costs to members (the listed costs are per half-hour 'slot'), and
the guest user's ID is always 0. Include in your output the name of the
facility, the name of the member formatted as a single column, and the cost.
Order by descending cost, and do not use any subqueries. */


Select f.name AS 'Facility Name', concat(m.firstname, ' ', m.surname) AS 'Member Name', CASE WHEN m.memid=0 THEN (f.guestcost* b.slots)
ELSE (f.membercost*b.slots) END AS Cost
FROM Facilities f
JOIN Bookings b ON f.facid= b.facid
JOIN Members m ON b.memid= m.memid
WHERE b.starttime LIKE '%2012-09-14%'
HAVING Cost>30
Order BY Cost DESC


/* Q9: This time, produce the same result as in Q8, but using a subquery. */

Select f.name AS 'Facility Name', concat(m.firstname, ' ', m.surname) AS 'Member Name', CASE WHEN m.memid=0 THEN (f.guestcost* b.slots)
ELSE (f.membercost*b.slots) END AS Cost
FROM (SELECT *FROM `Bookings`WHERE starttime BETWEEN '2012-09-14' AND '2012-09-15') b
JOIN `Facilities` f
ON b.facid = f.facid
INNER JOIN `Members` m
ON b.memid = m.memid
HAVING cost > 30
ORDER BY cost DESC

/* Q10: Produce a list of facilities with a total revenue less than 1000.
The output of facility name and total revenue, sorted by revenue. Remember
that there's a different cost for guests and members! */

SELECT f.name, SUM(CASE WHEN b.memid=0 
				    THEN b.slots*f.guestcost 
				    ELSE b.slots*f.membercost END) AS total_revenue
FROM `Facilities` f
JOIN Bookings b ON f.facid= b.facid
Group by f.name
Having total_revenue< 1000