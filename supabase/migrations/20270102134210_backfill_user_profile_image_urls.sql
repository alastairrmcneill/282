update public.users
set profile_picture_url =
  'https://firebasestorage.googleapis.com/v0/b/prod-81998.appspot.com/o/images%2Fdefault_user_profile_images%2F'
  || (array[
       'celtic-double-spiral',
       'celtic-eight-loop-braid',
       'celtic-five-loop-braid',
       'celtic-four-corners',
       'celtic-infinity-and-ring',
       'celtic-six-loop-braid',
       'celtic-swirl',
       'celtic-three-rings',
       'celtic-trinity-and-ring',
       'celtic-trinity-knot',
       'celtic-triple-spiral',
       'celtic-woven-rosette'
     ])[1 + floor(random() * 12)::int]
  || '.png?alt=media'
where profile_picture_url is null or profile_picture_url = '';
