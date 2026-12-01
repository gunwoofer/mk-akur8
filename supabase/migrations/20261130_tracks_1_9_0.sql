-- Mario Kart World 1.9.0 (2026-11-24): eight remixed "2" courses.
-- Images: course icons from the Super Mario Wiki, resized to 480x270 JPG (iOS 12).
insert into tracks (id, name, kind, image, sort_order) values
  ('mario-bros-circuit-2', 'Mario Bros. Circuit 2', 'main', '/tracks/mario-bros-circuit-2.jpg', 41),
  ('desert-hills-2', 'Desert Hills 2', 'main', '/tracks/desert-hills-2.jpg', 42),
  ('shy-guy-bazaar-2', 'Shy Guy Bazaar 2', 'main', '/tracks/shy-guy-bazaar-2.jpg', 43),
  ('wario-stadium-2', 'Wario Stadium 2', 'main', '/tracks/wario-stadium-2.jpg', 44),
  ('airship-fortress-2', 'Airship Fortress 2', 'main', '/tracks/airship-fortress-2.jpg', 45),
  ('dk-pass-2', 'DK Pass 2', 'main', '/tracks/dk-pass-2.jpg', 46),
  ('koopa-troopa-beach-2', 'Koopa Troopa Beach 2', 'main', '/tracks/koopa-troopa-beach-2.jpg', 47),
  ('salty-salty-speedway-2', 'Salty Salty Speedway 2', 'main', '/tracks/salty-salty-speedway-2.jpg', 48)
on conflict (id) do nothing;
