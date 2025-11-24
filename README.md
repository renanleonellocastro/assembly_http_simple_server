# 🚀 Assembly x86_64 HTTP Simple Server

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Architecture](https://img.shields.io/badge/Architecture-x86__64-blue)]()
[![Syscalls Only](https://img.shields.io/badge/Linux-Syscalls%20Only-red)]()
[![Assembly](https://img.shields.io/badge/Language-NASM-brightgreen)]()
[![Zero Dependencies](https://img.shields.io/badge/Zero%20Dependencies-Yes-brightgreen.svg)]()

A **tiny, fully handmade HTTP server** written in **pure NASM x86_64**, using **only raw Linux syscalls**: no libc, no C runtime, no external dependencies.

It accepts TCPs connections and responds with a minimal `HTTP/1.1` message. The project is intentionally **small, simple, readable, and educational**, showing how things work *under the hood*.

## 🖥️ Demo

```bash
$ ./assembly-http-server
# (server running)

$ curl -Li http://0.0.0.1:8080/
HTTP/1.1 200 OK
Content-Type: text/plain; charset=utf-8
Content-Length: 29

Hello from asm HTTP server!

```

## 🤔 Why This Exists

This project was built to:

* Showcase **real-world Linux syscall programming** in assembly
* Demonstrate **socket(), bind(), listen(), accept(), read(), write(), close()**, and `fork()`
* Show how a TCP server works with *zero abstractions*
* Offer an educational codebase where each syscall is implemented in a **dedicated file**
* Help others understand that low-level programming is not impossible, it's actually fascinating

If you're curious how the kernel expects things to be laid out in memory… this repo is for you.

## 📦 Installation

```bash
git clone https://github.com/renanleonellocastro/assembly_http_simple_server.git
cd assembly_http_simple_server
```

## 🛠️ Build

Make sure you have:

* `nasm`
* `ld`
* Linux x86_64 system

Then simply:

```bash
make
```

Run:

```bash
./assembly-http-server
```

Your server will now be listening on:

```bash
http://0.0.0.0:8080
```

## 🤔 Usage

Once running, open your browser or use curl:

```bash
curl http://0.0.0.0:8080/
```

## 🧩 Project Structure

```
assembly_http_simple_server/
│
├── src/
│   ├── main.asm           # Entry point, server loop, accept(), fork(), reading request
│   ├── handler_send.asm   # Sends HTTP response
│   ├── net_sockaddr.asm   # sockaddr_in structure
│   ├── sock_socket.asm    # All syscall wrappers (one per file)
│   ├── sock_setsockopt.asm
│   ├── io_write.asm
│   ├── sock_bind.asm
│   ├── sock_listen.asm
│   ├── sock_accept.asm
│   ├── sys_fork.asm
│   ├── sys_wait4.asm
│   ├── io_close.asm
│   └── sys_exit.asm
│
├── Makefile
├── LICENSE
└── README.md
```

Every function lives in its own file, keeping the implementation extremely clean and easy to study.

## ✨ Features

* 🔧 **Pure Linux syscalls** (no libc)
* 🧱 **One syscall per file** for educational clarity
* ✍️ **Well-commented Assembly**, written for humans
* 🧵 **Fork-per-connection** model
* 🌐 **Minimal, valid HTTP/1.1 Response**
* 🔒 **No dependencies**
* 📚 **Perfect for learning/demonstrating low-level knowledge**

## 🤝 Contributing

Contributions, issues and pull requests are welcome!
If you'd like to add features, improve documentation, or extend the educational content, feel free to open an issue.

## ⭐ License

This project is released under the **MIT License**.
See [`LICENSE`](LICENSE) for details.

---

If you found this project useful or interesting, please consider giving it a ⭐ on GitHub!

---
