create database khaosat02;
use khaosat02;

create table Movies(
	movie_id varchar(5) primary key,
    title varchar(150) not null unique ,
    genre varchar(50) not null,
    duration int not null,
    ticket_price decimal(10,2) not null,
    status varchar(20) not null check (status in ('Showing', 'Coming Soon', 'Ended'))
);

create table Customers (
	customer_id varchar(5) primary key,
	full_name varchar(100) not null,
	email varchar(100) not null,
	phone varchar(15) not null,
	customer_type varchar(50) not null check (customer_type in ('Standard', 'VIP', 'Student'))
);

create table Bookings (
	booking_id int primary key auto_increment,
    movie_id varchar(5) not null,
    foreign key (movie_id) references movies(movie_id),
    customer_id varchar(5) not null,
    foreign key (customer_id) references customers(customer_id),
    booking_date date not null,
    seat_number varchar(10) 
);

create table Payments(
	payment_id int primary key auto_increment,
    booking_id int not null,
    foreign key (booking_id) references bookings(booking_id),
    amount decimal(10,2) not null,
    payment_method varchar(50) not null 
);

alter table Movies
add constraint duration check (duration >0);
alter table Movies
modify status varchar(20)  default 'Coming Soon';
alter table Movies
add release_year int ;

insert into Movies(movie_id,title,genre,duration,ticket_price,status,release_year)
values
('V01', 'Lật Mặt 7', 'Gia đình', 138, 100000.00, 'Showing', 2024),
('V02', 'Dune 2', 'Hành động', 166, 120000.00, 'Ended', 2024),
('V03', 'Conan 27', 'Hoạt hình', 110, 90000.00, 'Showing', 2024),
('V04', 'Mai', 'Tâm lý', 131, 100000.00, 'Ended', 2024),
('V05', 'Joker 2', 'Tâm lý', 138, 150000.00, 'Showing', 2024);

insert into Customers(customer_id,full_name,email,phone,customer_type)
values
('C01', 'Phạm Minh Tuấn', 'tuan.pm@gmail.com', '0912223344', 'VIP'),
('C02', 'Nguyễn Thu Thủy', 'thuy.nt@gmail.com', '0987778899', 'Standard'),
('C03', 'Trần Trung Kiên', 'kien.tt@gmail.com', '0944556677', 'Student'),
('C04', 'Hoàng Bảo Yến', 'yen.hb@gmail.com', '0966112233', 'Standard'),
('C05', 'Ngô Quang Huy', 'huy.nq@gmail.com', '0977889900', 'VIP');

insert into Bookings(booking_id,movie_id,customer_id,booking_date,seat_number)
values
(1, 'V01', 'C01', '2025-11-10', 'A12'),
(2, 'V03', 'C03', '2025-11-12', 'B05'),
(3, 'V05', 'C05', '2025-11-15', 'F01'),
(4, 'V01', 'C02', '2025-12-01', 'A13'),
(5, 'V03', 'C01', '2025-12-05', 'C10'),
(6, 'V05', 'C04', '2025-12-10', 'G08');

insert into Payments(payment_id,booking_id,amount,payment_method)
values
(1, 1, 100000.00, 'Ví điện tử'),
(2, 2, 90000.00, 'Tiền mặt'),
(3, 3, 150000.00, 'Thẻ');

update Customers
set customer_type = 'VIP'
where customer_id = 'C02';

update Movies
set ticket_price = ticket_price * 0.95
where genre = 'Tâm lý';

delete from Payments
where amount < 100000;

update Movies
set status =  'Ended'
where release_year < 2024;

update Bookings
set seat_number =  'S00'
where customer_id = 'C01' 
and booking_date between '2025-11-01' and '2025-11-30'
and seat_number is null;
-- cơ bản
-- 1
select movie_id,title,genre,duration,ticket_price,status,release_year
from Movies
where ticket_price between 80000 and 120000;
-- 2 
select  full_name, email
from Customers
where full_name like '%Nguyễn';
-- 3 
select title, genre
from Movies
order by  duration desc;
-- 4
select movie_id,title,genre,duration,ticket_price,status,release_year
from Movies
order by release_year asc
limit 3;
-- 5
select booking_id,movie_id,customer_id,booking_date,seat_number
from Bookings
where booking_date between '2025-11-01' and '2025-11-30';
-- 6
select movie_id,title,genre,duration,ticket_price,status,release_year
from Movies
where title like 'L%' 
or title  like '%i';
-- 7 
select booking_id,movie_id,customer_id,booking_date,seat_number
from Bookings
where booking_date between '2025-11-01' and '2025-12-15';
-- 8 
select customer_id,full_name,email,phone,customer_type
from Customers
order by full_name asc;
-- nâng cao
-- 1
select b.booking_id,c.full_name,b.movie_id,c.customer_id,b.booking_date,seat_number
from Bookings b
join Customers c on c.customer_id = b.customer_id
where customer_type = 'VIP';
-- 2
select m.genre, count(m.genre)
from movies m
group by m.genre;
-- 3
select c.customer_id, c.full_name, count(b.booking_id) 
from customers c
left join bookings b on c.customer_id = b.customer_id
group by c.customer_id, c.full_name;
-- 4
select movie_id, title, genre, duration, ticket_price, status, release_year
from movies
where movie_id not in (
    select movie_id
    from bookings
);
-- 5
select c.customer_id, c.full_name, sum(p.amount)
from customers c
join bookings b on c.customer_id = b.customer_id
join payments p on b.booking_id = p.booking_id
group by c.customer_id, c.full_name;

-- 7 
select distinct c.customer_id, c.full_name, c.email, c.phone, c.customer_type, m.ticket_price
from customers c
join bookings b on c.customer_id = b.customer_id
join movies m on b.movie_id = m.movie_id
where m.ticket_price = (
    select max(ticket_price)
    from movies
);
