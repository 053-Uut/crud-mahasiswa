CREATE TABLE `mahasiswa` (
	`id` int AUTO_INCREMENT NOT NULL,
	`npm` varchar(20) NOT NULL,
	`nama` varchar(100) NOT NULL,
	`jenis_kelamin` enum('Laki-laki','Perempuan') NOT NULL,
	`program_studi` varchar(100) NOT NULL,
	`semester` int NOT NULL,
	CONSTRAINT `mahasiswa_id` PRIMARY KEY(`id`),
	CONSTRAINT `mahasiswa_npm_unique` UNIQUE(`npm`)
);
