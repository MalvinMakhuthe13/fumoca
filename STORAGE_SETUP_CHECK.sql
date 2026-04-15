select id, name, public, file_size_limit
from storage.buckets
where id in ('splat-videos','splat-files','thumbnails','avatars')
order by id;
