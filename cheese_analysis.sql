-- Q1: Oldest cheesemaker

create or replace view Q1(maker,founded) as
select name, founded
from Makers m
where founded = (select min(founded) from Makers);

-- Q2: Cheese with same name as style

create or replace view Q2(cheese,maker) as
select c.name, m.name
from Cheeses c
join Makers m on c.made_by = m.id
join Styles s on c.style = s.id
where c.name = s.name;

-- Q3: Crumbly cheeses

create or replace view Q3(cheese,maker) as
select c.name, m.name
from Cheeses c
join Makers m on c.made_by = m.id
join Styles s on c.style = s.id
where s.notes ~ 'crumbly';

-- Q4: How many of each hardness level

create or replace view Q4(hardness,ncheeses) as
select hardness, count(c)
from Styles s
join Cheeses c on c.style = s.id
group by hardness;

-- Q5A: Numer of cheeses for each cheese style

create or replace view Q5A(style, ncheeses) as
select style, count(c)
from Cheeses c
group by style;

-- Q5: Most popular cheese style

create or replace view Q5(style) as
select s.name
from Styles s
join Q5A on s.id = Q5A.style
where Q5A.ncheeses = (select max(ncheeses) from Q5A);

-- Q6A: Number of cheese styles made by each country

create or replace view Q6A(country, nstyles) as
select p.country, count(distinct c.style)
from Makers m
join Cheeses c on c.made_by = m.id
join Places p on m.located_in = p.id
group by p.country;

-- Q6: Country that makes the most styles of cheese

create or replace view Q6(country) as
select country
from Q6A
where Q6A.nstyles = (select max(nstyles) from Q6A);

-- Q7: Cheeses that are aged outside the "standard" aging period

create or replace view Q7(cheese,maker,aged,min_aging,max_aging) as
select c.name, m.name, c.aged_for, s.min_aging, s.max_aging
from Cheeses c
join Makers m on c.made_by = m.id
join Styles s on c.style = s.id
where c.aged_for < s.min_aging or c.aged_for > s.max_aging;

-- Q8: Return a list of cheesemakers matching a partial name, and their location

drop function if exists Q8;
drop type if exists MakerPlace;
create type MakerPlace as ( maker text, location text );

create or replace function Q8(partial_name text)
    returns setof MakerPlace
as $$
declare
    row MakerPlace;
begin
    for row in
        select m.name as maker,
                concat_ws(', ', p.town, p.region, p.country) as location
        from Makers m
        join Places p on m.located_in = p.id
        where name ~* partial_name
        order by maker asc
    loop
        return next row;
    end loop;
end;
$$ language plpgsql;

-- Q9: Lists of cheeses for cheesemakers matching a partial name

drop function if exists Q9;
drop type if exists OneCheese;
create type OneCheese as ( maker text, cheese text, style text );

create or replace function Q9(partial_name text)
    returns setof OneCheese
as $$
declare
    curr_row record;
    prev_maker text := '';
begin
    for curr_row in
        select m.name as maker, c.name as cheese, s.name as style
        from Makers m
        join Cheeses c on c.made_by = m.id
        join Styles s on c.style = s.id
        where m.name ~* partial_name
        order by maker, cheese asc
    loop
        if curr_row.maker != prev_maker then
            prev_maker := curr_row.maker;
            return next curr_row;
        else
            curr_row.maker := null;
            return next curr_row;
        end if;
    end loop;
end;
$$ language plpgsql;