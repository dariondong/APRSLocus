# 🎉 Happy New Year 2027

Happy New Year 2027! Thank you for following APRSlocus, using it, testing it, and sending feedback and contributions throughout the year. Thanks to everyone who contributed code, docs, translations, issues, or pull requests, and to every operator who keeps listening, testing, and sharing on the air and across APRS networks.

May every contact in the new year be clear and smooth, and may every bit of passion be answered. You are always welcome to join in through Issues and PRs — let's keep APRSlocus and APRSNET.CN moving forward together.

**APRSlocus team**
1 January 2027

---

# APRSlocus is now maintained by the team

For personal reasons, my own updates to **APRSlocus and APRSlocus Station** pause as of today. Thank you for all the support along the way — the good news is that **the repository is now maintained by the team, and small updates will keep coming**. It does not stop here.

Over these months APRSlocus grew from a small personal project into an open-source project with many contributors, more than 1,000 users, and a place in the front rank of Chinese APRS software. Thank you to everyone who took part, supported it, or simply followed along, and to everyone who filed feedback, code, or documentation — none of it happened alone.

**The repository will not be deleted, and existing builds remain usable.** Anyone interested is still welcome to take part through Issues and PRs.

APRSNET.CN will continue to be run by the team.

73!

**A big update is definitely coming in June 2027.**

BG7LZQ
December 2026

---

## 📡 OA is back, and provinces still work

The APRSNETCN OA server is back up. It has been receiving packets normally since the round on 21 November, one round every Saturday. Packets sent during the maintenance are not collected retroactively; the check-ins and rosters already received are all still there.

There is one new thing from this round on: a check-in can carry a **province**. Put a **CN44** after your grid and the roster and the certificate will know which province you are in.

## 🆕 How to add a province

Write **CN** plus two digits, for example **CN44**. The two digits are the provincial code used as the first two digits of a Chinese ID card; 44 is Guangdong. It can go after the grid or before your message, and before the grid works too.

**CQ CNNET BG7XXX OL62 CN44 weekend on the hill**

- Leave it out and nothing is shown; **check-in is unaffected**.
- Upper or lower case both work; cn31 and CN-31 are the same.
- A code outside the table (CN99, say) is not guessed at; it stays in your message as written.

A few common ones: 11 Beijing, 12 Tianjin, 31 Shanghai, 32 Jiangsu, 33 Zhejiang, 44 Guangdong, 51 Sichuan, 81 Hong Kong. The full table is on the [activity page](https://aprsnet.cn/oa/en/).

The roster now has a **province tally** below it, so you can see at a glance which province sent the most stations this round; stations that gave no province get a row of their own at the end. The certificate shows the province too, in the "Country / Region" column, for example "China · Guangdong".

---

## 📮 We would like to hear from you

APRSLocus has walked a while with 1000+ users now. Where it goes next is partly your call: what feels awkward, what is missing, what we should fix first.

**[Take the survey](https://ccncqe00x1e4.feishu.cn/share/base/form/shrcnWcCKNxzSMvlGP54DCrnAZg)**

## 💬 Official QQ group 925025834

Questions, ideas, or just a "copy that": you are welcome to drop in.

**[Join 925025834](https://qun.qq.com/universal-share/share?ac=1&authKey=tqe%2BI6lZzakmEoIBwnSVV9%2BT8Zg36F4%2FejuSGAfEIYiDhj5sGyQUOx%2B3YCU68G05&busi_data=eyJncm91cENvZGUiOiI5MjUwMjU4MzQiLCJ0b2tlbiI6ImxiMTMrTm55MEoxU1o2aFV1V1hLUDRKQkZBR21nTEdNemJFOUM0aE1jOWJLU2lNZUtZaGpOa1dicnlYSk15V0YiLCJ1aW4iOiIzNDIxMDE2MTUwIn0%3D&data=nW_8Q1gX2ft-4C0n9p83Ukel3sHzCwlFOSMnOU0HZ8sCtWkwY3hmqlwVFAZm5ipk2W3hIDPxc6Rl0HoW-nMf8Q&svctype=4&tempid=h5_group_info)**

---

## ✅ Package verification and official channels

From v2.2.0 on, packages are signed with a new certificate. The old signature (v2.1.43 and earlier) is retired; any future "new version" carrying the old signature should be treated as forged.

**New signing certificate fingerprints**

SHA-1:   BE:7C:EC:BA:1C:8F:9B:78:64:9A:2E:03:5C:D7:62:9E:BA:B1:4A:0C
SHA-256: 0F:2C:52:7A:9C:D6:6A:43:A8:71:F3:51:92:C7:5C:B7:5F:C1:B8:5B:6F:63:BA:45:8C:B5:A9:82:0A:2E:38:8A

### What we will never do

- We will never ask for your password or verification code through any channel.
- We will never ask to remotely control your device.

### Channels

- Website: [aprslocus.theez.top](https://aprslocus.theez.top)
- Feedback and reports: [GitHub Issues](https://github.com/dariondong/APRSLocus/issues)
- Trusted builds and checksums come from official channels only. Do not forward unverified packages or patches.

---

## 💌 A letter to APRSLocus users

### 💌 From BG5ESN

> FMO began as something I simply wanted very much to build myself.
>
> Back then a lot of things had no rules, and there was no "after-sales service", no "server responsibility", no "certificate management". When something went wrong people came to me, and if I could fix it, I fixed it. When someone wanted to tinker, I was glad to dig in with them. Many of the features and many of the ideas grew out of that kind of conversation, a little at a time.
>
> I have always treasured that feeling.
>
> But as the devices multiplied, the servers multiplied and more and more people joined in, I came to see that a project cannot be held up forever by one person's enthusiasm and improvised judgement.
>
> Some things, once there are no boundaries, end up as something that no matter who did it, where it happened, or whether it was ever within my control, in the end I am the one who has to explain it, deal with it, and even answer for it.
>
> That is not a state one person can carry for long.
>
> BG5ESN

As a software developer myself, I feel exactly the same way.

APRSLocus had been in my head for a year. How good it would be to have a proper APRS client of our own, with plenty of room to extend it, lots of features, and fewer rough edges. In the summer holiday of my second year of high school I finally started building it, a practical cross-platform network APRS client.

At first I did not want to support real radios at all. But as it grew I figured that once the work was under way, I might as well add more, and the features piled up one after another. Version 2.0 finally brought in real-radio support, TNCs and the other links, and it became a client with several links at once. That went far beyond what I had planned.

APRSLocus getting this far has depended on your support and trust, and that is what kept the project growing. I like that feeling, the happiness of sharing it with everyone. The features were filled out the same way. The changelog now runs to thousands of lines. I never expected it to last this long, with this many users and this many features.

As the users grew in number, one question came with them. Will this get out of control? I am not sure.

APRS is a free environment. Anyone can send any message, over radio, over the network, across borders. It relies entirely on personal conduct, and that is not enough. The amateur radio scene here is not what I would call clean. At the very least it is a bit of a mess. APRS data is public too, unencrypted, laid out in the open. The data question has to be considered as well.

Back in 2.0 I brought in a new terms of use, to set out how users behave and to ban users, devices and so on. I did it just in case, for the day I might have to consider shutting the service down.

> Some things, once there are no boundaries, end up as something that no matter who did it, where it happened, or whether it was ever within my control, in the end I am the one who has to explain it, deal with it, and even answer for it.

I am glad to have new users join in, sharing and tinkering together. What I do not want is a few people upsetting the order of the whole network. As a software developer, keeping the community in order is a duty I owe it.

I want APRSLocus to be a long-lived project. It should not stop at any one moment. I want it to keep improving and growing with time, to make more interesting things, and to give more back to the APRS ecosystem.

I am in my third year of high school now. I cannot say the project has not affected me. It has become part of my life. Every day I look at who came online and how many users there are; that is what I follow daily. I think it is time I gave myself some room to relax. I am really tired, and I would like more space to breathe.

So the time and service I can offer are limited. I am the developer of the project, one person, and it is hard to meet everyone's needs, but I want to help as far as I can. The project is open source. Anyone can download it, change it, build it, or send a PR and contribute. I also do not want my stepping away to leave the project stalled or stuck.

I want to stop and rest a while.

Thank you for your support and understanding.

73!

**APRSLocus BG7LZQ**

2026.10.19

### 🎵 A song with the letter: 灰色轨迹 (Grey Traces)

@video https://player.bilibili.com/player.html?isOutside=true&aid=829419761&bvid=BV1Ru4y1179h&cid=1227059812&p=1

### 🚩 Report a violation

If you find a violating callsign or violating content, send it in with this form and help the team keep the network in order.

The form is anonymous.

[APRSLocus violation report form](https://ccncqe00x1e4.feishu.cn/share/base/form/shrcn3W4dM6sf47QOfMuYT2kb6b)

---

## 🆔 TOCALL in the official device library

APRSLocus answers to the tocall **APALOC**, now listed in the official TOCALL device library (aprs-deviceid).

The vendor field reads Darion, BG7LZQ, the model APRSLocus, the class software.

Look up APALOC in the official TOCALL table and you will find it.

---

## 🥚 A small easter egg in 2.1.0: tap, and the planet turns around

The egg is on the **About** page — the spot you most likely pass every day.

That slowly turning star on the cover is not a picture. **Give it a light tap**: it shudders, turns around, and drops you into a page of story. There is a planet turning there too, a number that keeps climbing, people who keep watch on the airwaves — and the people who built this thing alongside them.

There is sound on that page; turn your speakers up. No long press, no five-second wait — one tap and the story arrives. Changed your mind? One more tap turns the cover back, and the story stays closed.

The rest is yours to see.

---

## 🎵 A song for you: 启航的歌 (Set Sail)

@video https://player.bilibili.com/player.html?aid=1304817854&bvid=BV15M4m1k7YN&cid=1556315737&page=1

---

> The planet is still turning, the number is still climbing.
> Thank you, everyone still listening.

**The APRSLocus team**
October 2026
