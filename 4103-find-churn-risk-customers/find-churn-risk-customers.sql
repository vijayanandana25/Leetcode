# Write your MySQL query statement below

with last_date as (
    select
    user_id,
    event_date,
    max(event_date) over(partition by user_id) as max_event_date,
    event_type,
    plan_name as current_plan,
    monthly_amount as current_monthly_amount,
    max(monthly_amount) over(partition by user_id) as max_historical_amount,
    datediff(max(event_date) over(partition by user_id), min(event_date) over(partition by user_id)) as days_as_subscriber,
    count(case when event_type = "downgrade" then 1 end) over(partition by user_id) as down,
    max(case when event_type = "cancel" then event_date else '1900-01-01' end) over(partition by user_id) as max_cancel_date
    from subscription_events
)


select distinct
user_id,
current_plan,
current_monthly_amount,
max_historical_amount,
days_as_subscriber
from last_date
where max_event_date != max_cancel_date
and down >= 1
and days_as_subscriber >= 60
and current_monthly_amount < max_historical_amount / 2
order by days_as_subscriber desc, user_id asc
