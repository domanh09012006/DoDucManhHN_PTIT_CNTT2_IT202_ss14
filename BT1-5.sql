create database social_network;
use social_network;

create table users (
    user_id int primary key auto_increment,
    username varchar(50) not null,
    posts_count int default 0,
    following_count int default 0,
    followers_count int default 0
);
create table posts (
    post_id int primary key auto_increment,
    user_id int not null,
    content text not null,
    likes_count int default 0,
    created_at datetime default current_timestamp,
    foreign key (user_id) references users(user_id)
);
create table likes (
    like_id int primary key auto_increment,
    post_id int not null,
    user_id int not null,
    foreign key (post_id) references posts(post_id),
    foreign key (user_id) references users(user_id),
    unique key unique_like (post_id, user_id)
);

create table followers (
    follower_id int not null,
    followed_id int not null,
    primary key (follower_id, followed_id),
    foreign key (follower_id) references users(user_id),
    foreign key (followed_id) references users(user_id)
);

-- bang ghi follow loi
create table follow_log (
    log_id int primary key auto_increment,
    follower_id int,
    followed_id int,
    error_message varchar(255),
    created_at datetime default current_timestamp
);
create table delete_log (
    log_id int primary key auto_increment,
    post_id int,
    deleted_by int,
    deleted_at datetime default current_timestamp
);
create table comments (
    comment_id int primary key auto_increment,
    post_id int not null,
    user_id int not null,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (post_id) references posts(post_id),
    foreign key (user_id) references users(user_id)
);


insert into users (username) values('nguyen'),('giang');

-- ------------------Bai 1
-- thanh cong
start transaction;
insert into posts (user_id, content) values (1, 'bai viet dau tien');
update users set posts_count = posts_count + 1 where user_id = 1;
commit;

-- loi
start transaction;
insert into posts (user_id, content) values (5, 'bai viet loi');
update users set posts_count = posts_count+1 where user_id = 5;
rollback;

-- thu
select * from posts;
select * from users;

-- ------------------Bai 2
-- like lan dau
start transaction;
insert into likes (post_id, user_id) values (1, 2);
update posts set likes_count = likes_count+1 where post_id = 1;
commit;

-- check 
select * from likes;
select post_id, likes_count from posts;

-- like lan 2
start transaction;
insert into likes (post_id, user_id) values (1, 2);
update posts set likes_count = likes_count+1 where post_id = 1;
rollback;


-- -----------------Bai 3
delimiter //
create procedure sp_follow_user(
    in p_follower_id int,
    in p_followed_id int
)
begin
    declare v_count int default 0; -- luu kq tong
    declare v_error int default 0; -- check loi

    start transaction;

    -- kiem tra follower ton tai
    select count(*) into v_count from users where user_id = p_follower_id;
    if v_count = 0 then
        set v_error = 1;
    end if;

    -- check nguoi dc fl co ton tai k
    select count(*) into v_count from users where user_id = p_followed_id;
    if v_count = 0 then
        set v_error = 1;
    end if;

    -- ko fl chinh minh
    if p_follower_id = p_followed_id then
        set v_error = 1;
    end if;

    -- kiểm tra đã follow chưa
    select count(*) into v_count from followers where follower_id = p_follower_id and followed_id = p_followed_id;
    if v_count > 0 then
        set v_error = 1;
    end if;

    -- neu kko loi thi thuc hien fl
    if v_error = 0 then
        insert into followers(follower_id, followed_id) values (p_follower_id, p_followed_id);
        update users set following_count = following_count+1 where user_id = p_follower_id;
        update users set followers_count = followers_count+1 where user_id = p_followed_id;
        commit;
    else
        rollback;
    end if;
end //
delimiter ;

call sp_follow_user(1, 2);

-- ------------Bai 5
delimiter //

create procedure sp_delete_post(
    in p_post_id int,
    in p_user_id int
)
begin
    declare v_count int default 0;
    declare v_error int default 0;

    start transaction;

    select count(*) into v_count from posts where post_id = p_post_id
	and user_id = p_user_id;
    if v_count = 0 then
        set v_error = 1;
    end if;

    if v_error = 0 then
        -- xoa like
        delete from likes where post_id = p_post_id;
        -- xoa cmt
        delete from comments where post_id = p_post_id;
        -- xóa bài viết
        delete from posts where post_id = p_post_id;
        -- giam tong post
        update users set posts_count = posts_count-1 where user_id = p_user_id;
        -- ghi khi xoa thanh cong
        insert into delete_log(post_id, deleted_by) values (p_post_id, p_user_id);
        commit;
    else
        rollback;
    end if;
end //
delimiter ;

call sp_delete_post(1, 1);







