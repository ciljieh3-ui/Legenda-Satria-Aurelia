extends RefCounted
class_name StoryData

const HERO := "Arven"
const CHARACTERS := ["Arven", "Orin", "Elara", "Kael", "Aldric", "Gorgul", "Lord Malakar"]
const REGIONS := [
	{"name": "Gerbang Kota Aurelia", "boss": "Gorgul", "title": "Raja Lendir"},
	{"name": "Hutan Goblin", "boss": "Grakk", "title": "Raksasa Goblin"},
	{"name": "Reruntuhan Kuno", "boss": "Golem Guardian", "title": "Penjaga Batu"},
	{"name": "Menara Gelap", "boss": "Morgana", "title": "Penyihir Gelap"},
	{"name": "Puncak Beku", "boss": "Vyrnax", "title": "Naga Es"},
	{"name": "Gurun Setekh", "boss": "Setekh", "title": "Raja Mumi"},
	{"name": "Teluk Hantu", "boss": "Dreadmar", "title": "Kapten Hantu"},
	{"name": "Puri Vesper", "boss": "Lord Vesper", "title": "Vampir Bangsawan"},
	{"name": "Kawah Bara", "boss": "Ignaros", "title": "Iblis Bara"},
	{"name": "Takhta Malakar", "boss": "Lord Malakar", "title": "Penguasa Kegelapan"}
]
const INTRO := [
	["Orin", "Arven, dengarkan. Sebelum fajar, segel kuno di bawah Aurelia retak. Kekuatan lama bangkit."],
	["Elara", "Lendir hitam merembes dari selokan kota. Rakyat tak lagi berani keluar rumah."],
	["Arven", "Aku akan memeriksanya. Jika ini ulah Lord Malakar, aku akan menghentikannya."],
	["Orin", "Hati-hati. Pedangmu masih muda, tetapi tekadmu cukup. Ambil jalan ke timur gerbang kota."],
	["Elara", "Kembalilah dengan selamat, Arven."]
]
const GORGUL_INTRO := [
	["Gorgul", "Manisnya... Kerajaan ini akan tenggelam dalam lendirku!"],
	["Arven", "Tidak selama aku masih berdiri."]
]
const KAEL_OUTRO := [
	["Kael", "Hebat juga. Tapi lendir ini hanya pembuka, Arven."],
	["Arven", "Kael? Kau tahu siapa yang melepaskannya?"],
	["Kael", "Temui aku di Hutan Goblin. Jika kau berani."]
]
const DASH_TUTORIAL := [
	["Orin", "Langkahmu sudah cukup cepat. Terimalah Dash: melesat cepat dan menghindar sesaat."]
]
const ALDRIC_LETTERS := [
	"Mahkota Aurelia tidak ditempa untuk memerintah, melainkan untuk mengunci. Siapa pun yang memakainya akan mendengar bisikan yang sangat tua.",
	"Aku menyegel Malakar bukan karena ia jahat sejak lahir, tetapi karena ia tak mau melepas apa yang telah ia genggam.",
	"Jika kau membaca ini, segel telah retak. Cari surat-suratku yang lain. Hanya yang membaca semuanya akan tahu pilihan ketiga."
]
const ENDINGS := {
	"A": "Menghancurkan mahkota.",
	"B": "Memakai mahkota.",
	"S": "Pilihan ketiga — rahasia yang hanya terbuka setelah menemukan sepuluh surat Aldric."
}
