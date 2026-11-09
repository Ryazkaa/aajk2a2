# LAPORAN PRAKTIKUM MINGGU KE-5
### MATA KULIAH ADMINISTRASI APLIKASI JARINGAN (TRK2206) PROJECT BASED LEARNING (PJBL)
**IMPLEMENTASI INFRASTRUKTUR APLIKASI MANAJEMEN LABORATORIUM BERBASIS WEB**

![Logo IPB University](https://i.imgur.com/4uj5kbq.png)

**Dosen Koordinator Mata Kuliah:**  
Bayu Widodo S.T, M.T.

**Kelas Praktikum:** TEK – A2  
**Kelompok:** 2

**Nama Anggota:**
1. Arya Andra Diazka (J0404251155)
2. Aufa Rhaka Aji Kurniawan (J0404251017)
3. Yanuar Dwi Prasetya (J0404251022)
4. Najwa Izzus Shufa (J0404251051)
5. Kezia Catri Marintias (J0404251088)
6. Zadda Fairurrizki Maulana (J0404251103)

**Asisten Dosen:**  
Muhammad Faisal

**TEKNOLOGI REKAYASA KOMPUTER**  
**SEKOLAH VOKASI**  
**INSTITUT PERTANIAN BOGOR**  
**2026**

---

## 1. PENDAHULUAN

### 1.1 Latar Belakang
Dalam pengembangan aplikasi, aplikasi tidak hanya terdiri dari source code, tetapi juga membutuhkan berbagai komponen pendukung agar dapat berjalan dengan baik, seperti dependency, runtime, configuration, dan environment. Salah satu masalah yang sering terjadi dalam proses deployment adalah perbedaan lingkungan tempat aplikasi dijalankan. Perbedaan tersebut dapat menyebabkan aplikasi yang berjalan dengan baik pada satu perangkat mengalami kendala ketika dijalankan pada perangkat lain.

Untuk mengatasi permasalahan tersebut, terdapat konsep containerization, yaitu membawa aplikasi sekaligus lingkungan yang dibutuhkan agar aplikasi dapat dijalankan secara konsisten. Docker merupakan platform atau toolset yang digunakan untuk membuat, menjalankan, dan mengelola container. Docker mengemas aplikasi beserta environment yang dibutuhkan ke dalam sebuah image, sehingga kebutuhan aplikasi dapat disiapkan dalam bentuk yang lebih terstruktur.

Dalam Docker, image berperan sebagai template atau blueprint yang digunakan untuk membuat container. Ketika sebuah image dijalankan, Docker akan membuat container sebagai instance tempat aplikasi berjalan. Dengan demikian, satu image dapat digunakan untuk membuat beberapa container, sedangkan container merupakan bentuk nyata dari image yang sedang dijalankan. Pemahaman mengenai hubungan antara Docker, image, dan container menjadi dasar penting dalam mempelajari penggunaan Docker untuk menjalankan aplikasi.

### 1.2 Tujuan Praktikum
1. Memahami konsep dasar containerization serta perbedaan arsitektur mendasar antara Virtual Machine (VM) dan Docker Container.
2. Mampu melakukan instalasi, konfigurasi, dan verifikasi kesiapan Docker Engine pada komputer host.
3. Memahami konsep, karakteristik, serta perbedaan siklus hidup antara Docker Image dan Docker Container.
4. Mampu melakukan penarikan (pull) image dari Docker Registry (Docker Hub) dan mengeksekusi deployment container web server Nginx secara terisolasi.
5. Mampu mengonfigurasi pemetaan port (port forwarding) dari komputer host ke container dan memverifikasi fungsionalitas layanannya melalui peramban web.

### 1.3 Alat dan Bahan
1. Perangkat Keras (Laptop)
2. Sistem Operasi (Microsoft Windows 11 64-bit)
3. Docker Desktop
4. Git Bash
5. Web Browser (Google Chrome)
6. Visual Studio Code

---

## 2. Pembagian Tugas Anggota Kelompok

Berikut memuat rincian pembagian peran dan tanggung jawab setiap anggota kelompok dalam pelaksanaan praktikum serta penyusunan laporan ini:

1. **Arya Andra Diazka (J0404251155):** Menyusun daftar pembagian tugas (jobdesk), menulis pembahasan teknis sebelum deployment (Dokumentasi 3.1), serta mengonversi dokumen laporan akhir dari format Word ke Markdown (.md).
2. **Aufa Rhaka Aji Kurniawan (J0404251017):** Merancang halaman sampul (cover) dan menyusun kelengkapan informasi identitas kelompok pada laporan.
3. **Kezia Catri Marintias (J0404251088):** Menyusun Bab 1 (Pendahuluan) yang mencakup latar belakang kontainerisasi serta konsep dasar Docker, Tujuan, serta Alat dan Bahan yang digunakan.
4. **Najwa Izzus Shufa (J0404251051):** Mengeksekusi seluruh baris perintah Docker pada terminal Git Bash dan mengambil dokumentasi tangkapan layar (screenshot) pengujian.
5. **Yanuar Dwi Prasetya (J0404251022):** Menyusun penjelasan teknis dan analisis hasil eksekusi sesudah deployment web server Nginx (Dokumentasi 3.2).
6. **Zadda Fairurrizki Maulana (J0404251103):** Menyusun bab kesimpulan laporan berdasarkan hasil evaluasi pengujian image dan container.

---

## 3. DOKUMENTASI DAN PEMBAHASAN

Tahap dokumentasi ini menyajikan alur praktikum Docker yang dibagi ke dalam dua kondisi utama, yaitu verifikasi kondisi awal sistem (sebelum) dan eksekusi deployment layanan (sesudah). Dokumentasi ini bertujuan untuk memverifikasi kesiapan Docker Engine di komputer host serta membuktikan perbedaan status penyimpanan lokal image dan siklus hidup container sebelum dan setelah layanan web server dijalankan.

### 3.1 Dokumentasi Verifikasi Docker Engine dan Pemeriksaan Kondisi Awal (Sebelum Deployment)

![Dokumentasi Kondisi Awal Terminal Git Bash](https://i.imgur.com/6R2LP5v.jpeg)

Pada Dokumentasi 3.1, dilakukan serangkaian pengujian awal untuk memastikan kesiapan environment Docker sebelum melakukan deployment layanan. Rincian dari setiap perintah yang dieksekusi adalah sebagai berikut:

* **`docker --version`:** Perintah ini digunakan untuk memastikan bahwa Docker CLI dan Docker Engine telah terpasang dengan baik serta dapat berkomunikasi dengan sistem host. Output menunjukkan versi yang terpasang adalah Docker versi 29.7.2 build a7dcaa6, yang menandakan bahwa instalasi mesin Docker telah berhasil dan siap mengeksekusi instruksi.
* **`docker image ls` dan `docker images`:** Kedua perintah ini memiliki fungsi yang sama, yaitu untuk memeriksa daftar Docker Image yang telah tersimpan di penyimpanan lokal komputer. Pada hasil terminal, tabel hanya menampilkan baris header tanpa ada entri data. Hal ini membuktikan bahwa pada kondisi awal, sistem host belum memiliki atau mengunduh image apa pun dari repositori publik Docker Hub.
* **`docker ps` dan `docker ps -a`:** Perintah docker ps berfungsi untuk menampilkan container yang sedang aktif berjalan di memori sistem. Sementara itu, penambahan parameter -a (all) berfungsi untuk melihat seluruh riwayat container, baik yang sedang aktif maupun yang telah dihentikan. Pada kondisi sebelum deployment, kedua perintah tersebut menghasilkan tabel kosong. Kondisi ini memverifikasi bahwa sistem masih berada dalam keadaan bersih (clean state), belum ada proses aplikasi yang dieksekusi, dan belum ada container yang terbentuk.

### 3.2 Dokumentasi Penarikan Image dan Deployment Web Server Nginx (Sesudah Deployment)

![Dokumentasi Penarikan Image dan Deployment Web Server Nginx](https://i.imgur.com/hnrSbt1.jpeg)

Pada Dokumentasi 3.2, dilakukan proses penarikan Docker Image Nginx dari Docker Hub, pemeriksaan image yang berhasil tersimpan pada komputer host, serta deployment web server Nginx menggunakan Docker Container. Tahapan ini merupakan kelanjutan dari kondisi awal yang sebelumnya masih dalam keadaan kosong, sehingga dapat diamati perubahan kondisi sistem setelah image dan container berhasil dibuat. Rincian dari setiap perintah yang dieksekusi adalah sebagai berikut:

* **`docker pull nginx`:** Perintah docker pull nginx digunakan untuk mengunduh Docker Image Nginx dari Docker Hub ke penyimpanan lokal komputer. Pada hasil terminal terlihat proses pengunduhan beberapa layer image dengan status “Pull complete”, yang menunjukkan bahwa seluruh komponen image Nginx telah berhasil diunduh. Setelah proses selesai, terminal menampilkan keterangan “Status: Downloaded newer image for nginx:latest”, sehingga dapat disimpulkan bahwa image Nginx dengan tag latest telah berhasil tersedia pada Docker host. Image tersebut selanjutnya dapat digunakan sebagai template untuk membuat container web server.
* **`docker images`:** Setelah image berhasil diunduh, perintah docker images digunakan untuk memeriksa daftar Docker Image yang tersimpan secara lokal. Berdasarkan hasil dokumentasi, terdapat image dengan nama nginx dan tag latest, dengan Image ID 05b8cb60c354. Image tersebut memiliki penggunaan penyimpanan sekitar 253 MB dan content size sekitar 69,2 MB. Kemunculan image Nginx pada daftar tersebut menunjukkan bahwa proses docker pull telah berhasil dan image sudah siap digunakan untuk proses deployment container.
* **`docker run -d -p 8080:80 --name web-nginx nginx`:** Perintah ini digunakan untuk membuat dan menjalankan container berdasarkan image Nginx. Parameter -d digunakan agar container berjalan dalam detached mode atau pada latar belakang. Parameter -p 8080:80 digunakan untuk melakukan pemetaan port 8080 pada komputer host ke port 80 pada container. Sementara itu, parameter --name web-nginx digunakan untuk memberikan nama web-nginx pada container agar lebih mudah diidentifikasi dan dikelola. Berdasarkan hasil terminal, Docker menghasilkan Container ID yang menunjukkan bahwa container Nginx berhasil dibuat dan dijalankan.
* **`docker ps -a`:** Perintah docker ps -a digunakan untuk menampilkan seluruh container yang terdapat pada Docker host, baik container yang sedang berjalan maupun yang telah berhenti. Berdasarkan hasil dokumentasi, terdapat satu container dengan nama web-nginx yang menggunakan image nginx. Pada kolom STATUS terlihat keterangan “Up 5 seconds”, yang menunjukkan bahwa container tersebut sedang dalam kondisi berjalan. Pada kolom PORTS terlihat konfigurasi 0.0.0.0:8080->80/tcp dan [::]:8080->80/tcp. Konfigurasi tersebut menunjukkan bahwa port 8080 pada komputer host telah dipetakan ke port 80 pada container. Dengan demikian, hasil docker ps -a menunjukkan bahwa container web-nginx telah berhasil dibuat dan berada dalam kondisi aktif setelah proses deployment.

---

## 4. KESIMPULAN

Berdasarkan hasil praktikum, Docker Engine pada komputer host telah terpasang dan dapat digunakan dengan baik, yang dibuktikan melalui pemeriksaan versi Docker serta kondisi awal image dan container yang masih kosong. Selanjutnya, dilakukan penarikan Docker Image Nginx dari Docker Hub menggunakan perintah docker pull nginx, dan hasil pemeriksaan menunjukkan bahwa image Nginx dengan tag latest telah berhasil tersimpan pada penyimpanan lokal dan siap digunakan. Image tersebut kemudian digunakan untuk membuat dan menjalankan container web-nginx dengan pemetaan port 8080 pada host ke port 80 pada container. Hasil pemeriksaan menggunakan docker ps -a menunjukkan bahwa container berhasil dibuat dan berada dalam kondisi aktif dengan konfigurasi port yang sesuai. Dengan demikian, praktikum berhasil menunjukkan proses dasar penggunaan Docker mulai dari verifikasi Docker Engine, pengelolaan image, hingga deployment web server Nginx menggunakan container.