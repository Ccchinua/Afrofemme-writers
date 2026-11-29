alter table public.profiles
  add column if not exists profile_frame text not null default 'woven';

alter table public.profiles
  drop constraint if exists profiles_profile_frame_check;

alter table public.profiles
  add constraint profiles_profile_frame_check
  check (profile_frame in ('woven','terracotta','ochre','forest','coral'));

insert into public.achievement_definitions (id,title,description,icon)
values
 ('first_story','First Voice','Published your first story','feather'),
 ('five_stories','Story Keeper','Published five stories','book-open'),
 ('community_voice','Circle Voice','Shared your voice with the community','users'),
 ('first_comment','Kindred Words','Left your first thoughtful comment','message-circle'),
 ('prompt_explorer','Prompt Explorer','Answered your first Daily Drop','sparkles'),
 ('challenge_participant','Brave Beginnings','Shared your first competition or challenge entry','award')
on conflict (id) do nothing;
