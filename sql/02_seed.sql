BEGIN;
SET LOCAL search_path = library, public;
SET LOCAL TIME ZONE 'Asia/Almaty';

INSERT INTO users (username, password_hash, full_name, email, role) VALUES
('admin', '8ae26f6ea20e5d9009927602405e763d$0efaad9f0e9681424272d6799cae04ac22150955e9bb703be1789485ce49dd9c', 'Library Admin', 'admin@example.test', 'admin'),
('reader01', '3aac6658d82e6b159ff591ee5f2cec10$f0d51b629104fe042e2fb68051c49be389e8cad66e2d3629aaf7b9b02aa16c47', 'Amina Sadyk', 'reader01@example.test', 'reader'),
('reader02', '07a65c604ed4c7f92981d37a072bdbfe$6c70388368c484b42452c2141ff78b1a69389b8dccd320e02b23aa1b34ebf6b5', 'Dias Asan', 'reader02@example.test', 'reader'),
('reader03', '212bd4d187c9f1fcf79fd60424a8b279$812a324ae04dd30db2fb30b7cadcd4cb29edc9bbbce7913b680856daf9065904', 'Dana Omar', 'reader03@example.test', 'reader'),
('reader04', '8bc15407c1e215b610fa4f3ecfcb68a1$a14b01aea5d40bddaa30152ccc067ef215dd377bacde0a803422f1ea07eeb252', 'Arman Sapar', 'reader04@example.test', 'reader'),
('reader05', 'aa6264f8620640ffa6469e0e28cdb4ca$1e7a12a0cf5e8096cef2fc62f13ac316d4bd03e48f9d01a0fa1c73cb2901bdb3', 'Aruzhan Ali', NULL, 'reader'),
('reader06', '24cf179ee2cbadce221f8c9df2bbecef$2746125275ed2578546868921e4c641a7b4c95659c77393e8c4eb19303a3d65a', 'Daniyar Bek', 'reader06@example.test', 'reader'),
('reader07', 'a021d952c42944e606e92b799eb1d334$87fbed2876783ceb8533be2df62c8ccac45368248e3135f003c662dd5bd57968', 'Aigerim Orda', 'reader07@example.test', 'reader'),
('reader08', '944ed726910aff9811ecddb7d647900d$cf817e0b226d7e9472a44f3e10b62853bb45202128d3e4c0ae8740779ad9b42f', 'Alikhan Nur', 'reader08@example.test', 'reader'),
('reader09', 'eb25e66d7318777599d6b26b51cc4bc6$383464829b63f71129e5538c625d18ccebb6fd90d3aef4bfb9ba31f7918301fe', 'Saule Imran', 'reader09@example.test', 'reader'),
('reader10', '5a36e16c3e48b56f179dc671839ac857$6176258c601ebb02da6e5ba2d2becd456b485ba5da4851e4a5cb3ce2d5b56d17', 'Alina Dos', NULL, 'reader'),
('reader11', '2701f56b383ce4118a647296afa1fdb0$ae30520e555250c3e6beaedad7ee7cd6b588f4eeccd66c83de8e5922a06dbab9', 'Timur Oraz', 'reader11@example.test', 'reader');

INSERT INTO genres (name) VALUES
('Classic Fiction'), ('Science Fiction'), ('Mystery'), ('History'), ('Philosophy'), ('Poetry');

INSERT INTO books (genre_id,name,author,publication_year,available) VALUES
(1,'Pride and Prejudice','Jane Austen',1813,8),
(1,'Jane Eyre','Charlotte Bronte',1847,5),
(2,'Dune','Frank Herbert',1965,8),
(2,'The Left Hand of Darkness','Ursula K. Le Guin',1969,6),
(2,'The Time Machine','H. G. Wells',1895,5),
(3,'The Hound of the Baskervilles','Arthur Conan Doyle',1902,6),
(3,'The Murder of Roger Ackroyd','Agatha Christie',1926,4),
(4,'The Guns of August','Barbara W. Tuchman',1962,5),
(4,'The Return of Martin Guerre','Natalie Zemon Davis',1983,9),
(5,'The Myth of Sisyphus','Albert Camus',1942,7),
(5,'The Republic','Plato',2007,2),
(4,'The Silk Roads','Peter Frankopan',2015,0);

INSERT INTO reading_lists (user_id)
SELECT id FROM users WHERE role = 'reader' ORDER BY id;

INSERT INTO reading_list_items (list_id,book_id,quantity) VALUES
(1,3,1),(1,10,2),(2,4,1),(3,8,1),(4,5,1),(4,9,2),
(5,7,1),(6,2,1),(7,11,1),(8,10,1),(9,6,1),(10,3,2);

INSERT INTO loans (user_id,created_at,due_on)
SELECT user_id, current_date - day_offset + time '12:00',
       current_date - day_offset + CASE WHEN status = 'overdue' THEN 1 ELSE 14 END
FROM (VALUES
(1,2,45,'returned'), (2,3,34,'returned'), (3,2,25,'returned'),
(4,4,16,'returned'), (5,5,15,'returned'), (6,6,11,'returned'),
(7,7,9,'returned'), (8,3,6,'returned'), (9,8,4,'overdue'),
(10,9,2,'overdue'), (11,2,1,'issued'), (12,10,0,'issued')
) AS seed(seq,user_id,day_offset,status) ORDER BY seq;

INSERT INTO loan_items (loan_id,book_id,quantity)
SELECT s.loan_id,s.book_id,s.quantity
FROM (VALUES (1,1,1),(1,3,1),(2,4,1),(3,10,3),(4,6,1),
(5,8,2),(6,9,4),(7,7,1),(8,5,2),(9,3,2),(10,9,2),
(11,8,1),(12,10,2),(12,4,1),(12,3,1)
) AS s(loan_id,book_id,quantity) JOIN books p ON p.id=s.book_id
ORDER BY s.loan_id,s.book_id;

DO $$
DECLARE
    loan_number integer;
BEGIN
    FOR loan_number IN 1..8 LOOP
        CALL change_loan_status(loan_number, 'returned');
    END LOOP;
    CALL change_loan_status(9, 'overdue');
    CALL change_loan_status(10, 'overdue');
END;
$$;
COMMIT;
