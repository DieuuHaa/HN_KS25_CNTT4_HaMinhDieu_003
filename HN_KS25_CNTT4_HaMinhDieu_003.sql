-- Phần 1
create database booking;
use booking;
-- tạo bảng 

-- bảng Guests 
create table Guests (
	guest_id int primary key auto_increment,
    full_name varchar(255) not null, 
    email varchar(100) not null unique,
    phone varchar(15) not null unique,
    loyalty_points decimal(10,2) default 0 check (loyalty_points >= 0)
);

-- bảng Guest_Profiles
create table Guest_Profiles (
	profile_id varchar(5) primary key,
    guest_id int not null,
    address varchar(255) not null,
    birthday date not null,
    national_id varchar(100) not null unique,
    foreign key (guest_id) references Guests(guest_id)
);

-- bảng Rooms
create table Rooms (
	room_id int primary key auto_increment,
    room_name varchar(100) not null,
    room_type varchar(100) default 'Standard', 
    price_per_night decimal( 18,2) not null check (price_per_night > 0),
    room_status varchar(100) default 'Available'
);

-- bảng Bookings
create table Bookings (
	booking_id varchar(5) primary key,
    guest_id int not null,
    check_in_date datetime not null, 
    check_out_date datetime not null ,
    total_charge decimal(18,2) not null check (total_charge > 0),
    booking_status varchar(10) default 'Pending', 
    room_id int not null,
    foreign key (guest_id) references Guests(guest_id),
    foreign key (room_id) references Rooms(room_id)
);

-- bangr Room_Log 
create table Room_Log (
	log_id int primary key auto_increment,
    room_id int not null,
    action_type varchar(15) default 'Maintenance',
    change_note varchar(100) not null,
    logged_at datetime default current_timestamp,
    foreign key (room_id) references Rooms(room_id)
); 

-- chèn dữ liệu 
insert into Guests 
values (1, 'Nguyen Van A', 'anv@gmail.com', '901234567', 150), 
(2, 'Tran Thi B', 'btt@gmail.com', '912345678', 500),
(3, 'Le Van C', 'cle@yahoo.com', '922334455', 0),
(4, 'Pham Minh D', 'dpham@hotmail.com', '933445566', 1000),
(5, 'Hoang Anh E', 'ehoang@gmail.com', '944556677', 20);

insert into Guest_Profiles
values ('101', 1, '123 Le Loi, Q1, HCM', '1990/5/15', '12345'),
('102', 2, '456 Nguyen Hue, Q1, HCM', '1985/10/20', '23456'),
('103', 3, '789 Phan Chu Trinh, Da Nang', '1995/12/1', '34567'),
('104', 4, '101 Hoang Hoa Tham, Ha Noi', '1988/3/25', '45678'),
('105', 5, '202 Tran Hung Dao, Can Tho', '2000/7/10', '56789');

insert into Rooms 
values (1, 'Room 101', 'Standard', 100000, 'Available'),
(2, 'Room 202', 'Deluxe', 5000000, 'Occupied'),
(3, 'Room 303', 'Suite',300000, 'Available'),
(4, 'Room 104' , 'Standard', 200000, 'Occupied'),
(5, 'Room 205', 'Deluxe', 2000000, 'Maintenance');

insert into Bookings 
values ('1001', 1, '2023/11/15 10:30', '2023 /11/18 12:00', 300000, 'Completed', 1),
('1002', 2, '2023/12/1  14:20', '2023/12/4 12:00', 20000000, 'Completed', 2),
('1003', 1, '2021/1/10  9:15', '2021/1/11 12:00', 5000000, 'Pending', 2),
('1004', 3, '2023/5/20  16:45', '2023/5/22 12:00', 900000, 'Cancelled', 3),
('1005', 4, '2024/1/18 11:00', '2024/1/20 12:00', 8000000, 'Completed', 4);

insert into Room_Log 
values (1, 1, 'Check-in', 'Guest checked in', '2023/10/1 8:00'), 
(2, 1, 'Check-out', 'Guest checked out', '2023/11/15 10:35'), 
(3, 4, 'Maintenance', 'Room reported as damaged', '2023/11/20 15:00'),
(4, 2, 'Check-in', 'New guest arrival', '2023/11/25 9:00'),
(5, 3, 'Maintenance', 'Schedule maintenance', '2023/12/1 13:00');

-- câu lệnh
-- update  
update Guests 
set loyalty_points = loyalty_points + 200 
where email like '%@gmail.com';

-- delete 
delete from Room_Log 
where logged_at < '2023-11-10';

-- Phần 2
-- 1
select 
	room_name, 
    price_per_night, 
    room_status 
from Rooms 
where price_per_night > 1000000 
or room_status = 'Maintenance'
or room_type = 'Suite';

-- 2
select full_name, email from Guests 
where email like '%@gmail.com'
and loyalty_points between 50 and 300;
 
 -- 3 
select * from Bookings
order by total_charge desc 
limit 3 offset 1; 

-- Phần 3 
-- 1 
select 
	g.full_name, 
	gp.national_id, 
    b.booking_id, 
    b.check_in_date, 
    b.total_charge 
from Guests g 
join Guest_Profiles gp on gp.guest_id = g.guest_id
join Bookings b on b.guest_id = g.guest_id;

-- 2 
select 
	g.guest_id, 
    g.full_name, 
    sum(b.total_charge)
from Guests g 
join Bookings b on b.guest_id = g.guest_id
where b.booking_status = 'Completed'
group by g.guest_id, g.full_name
having sum(b.total_charge) > 20000000;

-- 3
select r.*
from Rooms r
join Bookings b on b.room_id = r.room_id
where b.booking_status = 'Completed'
and r.price_per_night = (
    select max(r2.price_per_night)
    from Rooms r2
    join Bookings b2 on b2.room_id = r2.room_id
    where b2.booking_status = 'Completed'
);

-- Phần 4
-- 1 Tạo index
create index idx_booking_status_cgh 
on Bookings(booking_status, check_in_date);

-- 2 Tạo view 
create view  vw_guest_booking_stats as
select 
	g.full_name, 
    count(b.booking_id),  
    sum(b.total_charge)
from Guests g
join Bookings b on b.guest_id = g.guest_id
group by g.guest_name; 
