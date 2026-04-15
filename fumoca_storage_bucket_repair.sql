begin;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('splat-videos', 'splat-videos', true, 2147483648, array['video/mp4','video/quicktime','video/x-msvideo','video/webm','video/mpeg']),
  ('splat-files', 'splat-files', true, 2147483648, array['application/octet-stream','application/ply','text/plain']),
  ('thumbnails', 'thumbnails', true, 104857600, array['image/jpeg','image/png','image/webp']),
  ('avatars', 'avatars', true, 10485760, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

commit;
