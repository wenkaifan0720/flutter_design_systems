((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A3,A4,Aj,Ak,Al,Am,An,H,Ao,U,Ap,Aq,Ar,A5,As,A6,At,Au,Av,Aw,Ax,V,A7,W,Ay,A8,A9,Az,A={
mK0(d,e,f,g,h,i){return new A.cA4(f,i,d,g,h,e)},
cA4:function cA4(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
fdQ:function fdQ(d,e,f){this.a=d
this.b=e
this.c=f},
cAy:function cAy(d,e,f,g){var _=this
_.d=d
_.r=e
_.w=f
_.a=g},
ffs:function ffs(d,e){this.a=d
this.b=e},
czS:function czS(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.a=j},
aZH:function aZH(d,e,f){this.f=d
this.b=e
this.a=f},
mJW(d){return new A.czX(d,null)},
czX:function czX(d,e){this.d=d
this.a=e},
dgU:function dgU(d,e){this.b=d
this.a=e},
mWD(d){var x,w,v,u,t=R.x5(d.a.c).a,s=t[3],r=t[1],q=t[0],p=t[2]
t=d.a.c.b.b
x=new D.e(t).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
t=new D.e(t).b4(s)
w=new D.e(d.a.c.b.b).mu(s)
v=r===0
u=v?null:new D.e(d.a.c.b.b).b4(Math.abs(r))
v=v?null:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche")
w=A.mmv(u,r>0,v,x,t,w)
t=d.a.c.b.b
x=new D.e(t).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
t=new D.e(t).b4(q)
v=new D.e(d.a.c.b.b).mu(q)
return B.a([w,A.mmv(null,!0,new D.e(d.a.c.b.b).ql(p),x,t,v)],y.g)},
nDn(d){var x,w,v,u=d.a.c.glI().length
A:{if(0===u){x=null
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pF(x.gpX(),u)
x=A.mmv(null,!0,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,x,null)
break A}return x},
mWi(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=R.x3(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).gkP()
r=E.mK_(t.b,60,0,t.a,p,R.x4(s),r,t.c)
return B.i(B.a([E.ar_(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),E.fd6(r)],y.p),C.k,x,C.b,C.j,0,C.c)},
mW1(d,e){var x,w,v,u,t,s=null,r="Estimate and actual time",q="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",p="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",o="Gesch\xe4tzte und tats\xe4chliche Zeit",n=d.a.c.b.b,m=new D.e(n).j(r,q,p,o)
n=new D.e(n).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.cC(x)
n=B.d(n,s,s,s,s,s,s,s,s,s,(x==null?$.cA():x).b.f,s,s,s,s,s)
x=d.a.c
w=new D.e(x.b.b).j(r,q,p,o)
x=R.x1(x)
v=d.a.c
u=new D.e(v.b.b).gkP()
v=R.x2(v)
t=y.p
u=B.i(B.a([n,E.mK6(new D.e(d.a.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.jFe(d),e,w,v,x,u)],t),C.k,s,C.b,C.j,12,C.c)
return B.i(B.a([E.ar_(B.d(m,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),s),E.fd6(u)],t),C.k,s,C.b,C.j,0,C.c)},
nGl(d){var x=null
return B0.ww(B.J(x,x,x,B.uf(C.n,x,d.f,C.e4,B.vh(),new A.kEX(d),x,x,C.jm,!1,x,C.jA),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kEY(d),y.H)},
nFS(d){return new A.kyU(d)},
mXT(d){var x
d.e.fX(I.dt)
x=d.a.c
new A.kAa().$1(x.c)
x.X()},
nG7(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.c,i=k.gjD(),h=J.hh(d.a.c.z.a[3])&&j.go6()
k=d.a.c
x=k.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.aZt(B.a([E.X5(E.zG(!1,B.b2(AY.pJ,l,l,l,l,l,l,l,l,l,l,l,l,l),l,k.gea(),x,l),x),d.gj2()],v),l,w)
w=d.a.c.b.b
w=B.a([E.mK7(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.kBM(d),new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aH(new A.kBN(d,j),l)],v)
if(j.gj8()>0){k=B.a([],v)
x=j.a
if(x!==L.fu)k.push(E.mJR(B.d(new D.e(d.a.c.b.b).uv(x),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),new A.kBO(d),!0))
for(x=j.d,x=x.gaR(x);x.B();){v=x.gF()
k.push(new E.aqV(new B.O(d.a.c.ci(v),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),!0,new A.kBP(d,v),l))}for(x=j.e,x=x.gaR(x);x.B();){v=x.gF()
k.push(new E.aqV(new B.O(d.a.c.d6(v),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),!0,new A.kBR(d,v),l))}w.push(Ag.i2(k,I.au,8,8))}if(d.a.c.e)w.push(A.nET(d))
k=B.b2(h?Aq.yu:U.EW,l,l,l,l,l,l,l,l,l,l,l,l,l)
x=d.a
if(h){v=x.c
t=new D.e(v.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
s=t
t=v
v=s}else{v=x.c
t=new D.e(v.b.b).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
s=t
t=v
v=s}v=B.d(v,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
r=t.b
if(h){x.toString
q=new D.e(r.b).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck.")}else{x.toString
q=new D.e(r.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an.")}q=B.d(q,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
if(h){p=A.nFS(d)
x.toString
p=E.jt(B.d(new D.e(r.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,!1,l,p)
r=p}else r=l
o=E.bye(r,k,q,K.S3,v)
x.toString
if(t.y!==L.ex){k=B.aM(w,y.l)
k.push(d.kA(new A.kBS(o)))
return E.mms(A.aqZ(B.i(k,C.k,l,C.b,C.j,16,C.c),l,!1,1040,!0,u),t.gea())}k=d.c
k.toString
n=B.a4(k,l,y.w).w
k=n.a.a
if(k>=1024)m=32
else m=k>=600?24:16
k=d.a.c
return E.mms(A.aqZ(new H.a6(new A.kBT(m,n,w,i,o,d),l),l,!0,1040,!1,u),k.gea())},
nET(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.mXt(d,V.fR(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.mmx(B.d(new D.e(m.b.b).oS(V.fR(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,K.azL),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bg(I.L,B.a([m,E.aqU(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.goR())],w),I.aA,C.x,I.L,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.aF,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mG(o)
q.D(0,r.d)
r=new V.lP(q,u).gag(0)===0?p:s.d
v.push(new E.C7(K.b0_,r,new B.O(s.a,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,s.x,!1,p))}return B.i(B.a([x,E.mmy(v,!1,new A.ktM(d,n),m)],w),C.k,p,C.b,C.j,8,C.c)},
nF5(d,e){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.ct([p],o),m=d.a.c
if(m.e)x=V.fR(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
if(o.e){o=d.c
o.toString
o=E.cC(o)
if(o==null)o=$.cA()
o=new A.KH(E.ffS(x,new A.kuv(),K.a83,C.l,q,o),q)}else o=new E.WY(2,o.d6(e.e),36,q,q)
m=d.a.c
w=B.d(D.b_(e.b,m.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.ci(e.d)
v=d.a.c.b.b
u=v===G.ao?"\u060c ":" \xb7 "
t=E.vy(!0,!1,new B.a2(!0,o,q),3,4,new A.ku5(d,e),x,q,!1,q,B.d(m+u+new D.e(v).hP(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),w,q,q,q)
if(d.a.c.e)t=new B.cY(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=d.c
o.toString
o=E.cC(o)
s=(o==null?$.cA():o).a.x
o=x?s:s.C(0)
m=d.a
if(e.y){w=m.c
v=new D.e(w.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
r=v
v=w
w=r}else{w=m.c
v=new D.e(w.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
r=v
v=w
w=r}m.toString
v=B.a([F.Q(E.mKb(t,B.a([new Ah.ey(w,q,new A.ku6(d,n,e),!1,q),new Ah.ey(new D.e(v.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.ku7(d,n),!0,q)],y.P)),1)],y.p)
if(!d.a.c.e)v.push(new B.n(AX.mp,A.nFe(d,n,p),q))
return A7.kW(q,F.C(v,C.h,q,C.b,C.j,0,q,q),o,q,C.dN,q,C.fQ,q,q,q,q,q,q,q,q)},
mXt(d,e){var x,w,v,u=null,t=e.gfa(e)&&J.nk(d.a.c.z.a[3],new A.ktD(e)).cI(0,new A.kt3()),s=d.a
if(t){x=s.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=s.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}s.toString
w=w.b.b
return B.a([new A_.cW(x,u,u,new A.kt4(d,e,t),u,u,u,u,!1,!1),new A_.cW(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,new A.kt5(d,e),u,u,u,u,!1,!1),new A_.cW(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,new A.kt6(d,e),u,u,u,u,!0,!1)],y.r)},
nFe(d,e,f){var x,w="Task actions",v="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",u="Aufgabenaktionen",t=A.mXt(d,e),s=d.a.c.b.b,r=new D.e(s).j(w,v,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",u),q=s===G.ao?"\u060c ":" \xb7 "
s=new D.e(s).j(w,v,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",u)
x=B.aM(B.ft(t,0,B.jk(2,"count",y.S),B.aO(t).c),y.E)
x.push(AW.XG)
x.push(C.d.gb8(t))
return E.mmp(new A.kuP(r+q+f),x,s)},
bhy(d,e,f){var x=0,w=B.aq(y.H),v,u,t
var $async$bhy=B.ar(function(g,h){if(g===1)return B.an(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cR(),$async$bhy)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$bhy,w)},
mXJ(d,e){return A.bhy(d,e,new A.kzY(d,e))},
e_H(d,e){var x=0,w=B.aq(y.H),v,u,t
var $async$e_H=B.ar(function(f,g){if(f===1)return B.an(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.lqa(null,new A.kzG(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$e_H)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bhy(d,e,new A.kzH(d,e,u)),$async$e_H)
case 5:case 4:return B.ao(null,w)}})
return B.ap($async$e_H,w)},
kv7(d){return A.nFp(d)},
nFp(d){var x=0,w=B.aq(y.H),v,u,t,s
var $async$kv7=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u={}
t=d.a.c
s=t.c
u.a=s.a
u.b=s.b
u.c=s.d
u.d=s.e
v=d.c
v.toString
t=t.b.b
x=2
return B.ae(A.lqa(new A.kxg(u,d),new A.kxh(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$kv7)
case 2:return B.ao(null,w)}})
return B.ap($async$kv7,w)},
nFE(d){return new A.kyD(d)},
nLY(d){return new H.a6(new A.ljq(d),null)},
lqa(d,e,f,g,h,i){var x,w,v,u=null
if(B.a4(g,C.af,y.w).w.a.a<600){x=B.aD(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.lr2(x,i))
if(v==null)v=C.aE
return E.mwQ(new A.lqE(e),g,v,w,i)}return E.cfH(new A.lqF(d,h,e,f,i),g,i)},
nHb(d){var x,w,v,u,t,s=null,r="Zeiterfassung",q=d.a.c,p=q.w,o=new D.e(q.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),n=B.a([],y.o)
for(x=y.a,w=0;w<2;++w){v=AJ.eS[w]
u=new D.e(d.a.c.b.b)
n.push(new E.qX(v,new B.O([u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),x))}t=E.mmw(q.gTL(),o,n,p,y.aG)
q=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
q=E.aZt(B.a([d.gj2()],y.p),s,q)
return A.aqZ(d.kA(new A.kPr(t,d,p)),s,!1,1136,!0,q)},
mYf(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qN(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.X5(E.zG(!1,B.b2(B1.qD,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.kKj(d),x,v),x)
w=F.Q(B.J(v,v,v,new B.a2(!0,new H.a6(new A.kKk(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.C(B.a([x,w,E.X5(E.zG(!1,B.b2(B2.qC,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.kJS(d),u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
nGF(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.n2(a1)
a0=a3.c
a0.toString
a0=B.U(a0,C.A)
a0=a0==null?d:a0.gT()
x=(a0==null?C.w:a0).a7(1)>=1.6
if(a2.length===0)return E.bye(d,Av.rW,d,K.S3,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pQ(a1,a4)
w=y.p
v=B.a([],w)
for(u=a3.a.c.nE(a1),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a3.a.c.b.b).oc(r)
p=a3.a.c
p=new D.e(p.b.b).b4(p.hD(a1)[B.b8(r)-1])
o=B.a([],w)
for(n=C.d.gaR(a2),m=new B.ma(n,new A.kJE(r));m.B();){l=n.gF().a
k=l[4]
j=a3.a.c.b.b
i=D.b_(l[3],j)
j=new D.e(j).h2(l[5])
h=new D.e(a3.a.c.b.b).h2(l[1])
g=a3.a.c
f=g.b.b===G.ao?"\u060c ":" \xb7 "
g=g.ci(l[4])
e=x?"\n"+new D.e(a3.a.c.b.b).b4(l[1]-l[5]):""
l=x?d:new B.O(new D.e(a3.a.c.b.b).b4(l[1]-l[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.JD(new B.O(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),4,new B.O(j+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new A.KH(new A.be2(k,d),d),d,l,d,d,!1,d,!1,!0,4,d,d,d))}v.push(new E.a2q(r,new B.O(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.O(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.i(o,C.k,d,C.b,C.j,0,C.c),d,d,d))}return E.mJN(v,a0,Bd.dL,!0,new A.kJF(a3,a1),y.k)},
nHl(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Hours logged",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",k="\u8a18\u9332\u3057\u305f\u6642\u9593",j="Erfasste Stunden",i=y.k,h=J.kx(7,i)
for(x=0;x<7;++x)h[x]=B.T(B.am(e),B.aw(e),B.aF(e)+x,0,0,0,0)
w=d.a.c.hD(e)
v=y.s
u=B.a([],v)
for(i=H.a0(h,0,i),t=J.P(i.a),i=i.b,s=new H.a1(t,i);s.B();){r=s.c
r=r>=0?new B.w(i+r,t.gF()):B.M(B.X())
q=d.a.c.b.b
u.push(new D.e(q).gcw()[B.b8(r.b)-1]+" "+new D.e(q).b4(w[r.a]))}i=d.c
i.toString
i=B.U(i,C.A)
i=i==null?n:i.gT()
i=(i==null?C.w:i).a7(12)
t=d.a.c.b.b
s=new D.e(t).j(m,l,k,j)
t=C.d.aF(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=h[p]
u=d.a.c.b.b
v.push(u===G.ao?G.cq[B.b8(o)-1]:new D.e(u).gcw()[B.b8(o)-1])}u=new D.e(d.a.c.b.b).j(m,l,k,j)
r=B.a([],y.n)
for(p=0;p<7;++p)r.push(w[p]/60)
u=B.a([new E.JB(u,r)],y.i)
r=new D.e(d.a.c.b.b).j(m,l,k,j)
return B.J(n,n,n,new B.a2(!0,E.mJP(180*C.i.H(i/12,1,1.6),v,r,u,new A.kPy(d)),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,t)},
kKq(d){var x=0,w=B.aq(y.H),v,u,t
var $async$kKq=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=new B.ak(null,y.K)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.lqa(new A.kL_(u,d),new A.kL0(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$kKq)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.md1(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ao(null,w)}})
return B.ap($async$kKq,w)},
kL4(d){return new A.kLd(d)},
nGP(d){return new A.kLn(d)},
kOv(d){var x=0,w=B.aq(y.H),v
var $async$kOv=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.cfH(new A.kOW(d),v,y.y),$async$kOv)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fm(G.bm)}return B.ao(null,w)}})
return B.ap($async$kOv,w)},
kIE(d,e,f,g,h,i,j){var x=null
return E.vy(!0,!1,x,1,x,new A.kJf(i,d,e,h,f,g,j),!1,x,x,x,x,B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,B.d(f.$1(i),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
nH_(d){var x,w,v,u,t,s,r,q,p=null,o="Fieldwork Studio",n="Weekly target",m="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",l="Wochenziel",k=d.a.c,j=k.b,i=B.d(new D.e(j.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
k=k.d6("maya")
x=B.d(d.a.c.d6("maya"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=d.a.c.b.b
x=E.vy(!0,!1,new B.a2(!0,new E.WY(2,k,36,p,p),p),1,p,p,!1,p,p,p,B.d(new D.e(w).j(o,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",o),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x,p,p,p)
w=B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
k=y.p
v=E.X1(B.a([x,E.vy(!0,!0,B4.F4,1,p,A.nGP(d),!1,p,!1,p,p,w,p,p,p)],k),i)
i=d.a.c.b.b
w=B.d(new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
i=A.kIE(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gHs(),new A.kNj(j),L.iO,j.a,y.h)
x=new D.e(d.a.c.b.b).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
u=j.d
if(u==null)u=0
t=E.X1(B.a([i,A.kIE(d,x,new A.kNk(d),new A.kNl(j),Bi.BR,u,y.bk),A.kIE(d,new D.e(d.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.kNm(),new A.kNn(j),G.ik,j.b,y.aa),A.kIE(d,new D.e(d.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.kNo(d),new A.kNp(j),Bj.FS,j.c,y.y)],k),w)
w=d.a.c.b.b
u=B.d(new D.e(w).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=B.d(new D.e(w).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
i=B.a([B.d(N.eP()?"Cmd":"Ctrl",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),B.d("K",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)],k)
i=E.vy(!0,!1,p,1,p,p,!1,p,p,p,p,w,new E.aZL(p,i,N.eP()?"Command K":"Control K",p),p,p)
x=B.d(new D.e(d.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=B.a([B.d(N.eP()?"Cmd":"Ctrl",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),B.d("S",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)],k)
s=E.X1(B.a([i,E.vy(!0,!1,p,1,p,p,!1,p,p,p,p,x,new E.aZL(p,w,N.eP()?"Command S":"Control S",p),p,p)],k),u)
i=d.a.c.b.b
x=E.ar_(B.d(new D.e(i).j(n,m,"\u9031\u306e\u76ee\u6a19\u6642\u9593",l),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p)
w=j.e
u=new D.e(i).gnq()
r=B.i(B.a([x,E.mK5(p,5,60,5,new A.kNq(j),new D.e(i).j(n,m,"\u9031\u306e\u76ee\u6a19\u6642\u9593",l),w/60,u)],k),C.k,p,C.b,C.j,0,C.c)
u=d.a.c.b.b
w=B.d(new D.e(u).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
q=E.X1(B.a([E.vy(!0,!1,Ay.wv,1,8,p,!1,p,p,p,p,B.d(new D.e(u).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p,p)],k),w)
w=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
return A.aqZ(new H.a6(new A.kNr(v,r,q,t,s,d),p),p,!1,1136,!0,E.aZt(B.a([d.gj2()],k),p,w))},
nJy(d){var x=d.c
x.toString
x=B.U(x,C.A)
x=x==null?null:x.gT()
if((x==null?C.w:x).a7(1)>=1.5)x="\n"
else x=d.a.c.b.b===G.ao?"\u060c ":" \xb7 "
return x},
nJE(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.aZt(B.a([E.X5(E.zG(!1,B.b2(AT.o8,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.giz(),w,x),w),new H.cp(d.gj2(),d.z)],y.p),x,v)
return A.aqZ(d.kA(new A.l3I(d)),x,!1,1136,!0,v)},
nIr(d,e,f,g){var x=null,w=new A.kWs()
return B.i(B.a([w.$2(E.ar_(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),E.ar_(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)),w.$3$level(B.jO(e.bgo(),d.x,x,x),f.bgo(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
nJ5(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jA("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj9()
v=B.aO(w).l("aV<1>")
u=B.aM(new B.aV(w,new A.kY7(k),v),v.l("b4.E"))
w=d.c
w.toString
w=E.cC(w)
t=(w==null?$.cA():w).a
w=d.c
w.toString
w=E.cC(w)
s=(w==null?$.cA():w).b
r=B.iB(d.a.c.z.a[0])
w=d.c
w.toString
w=B.U(w,C.A)
w=w==null?m:w.gT()
q=(w==null?C.w:w).a7(1)
w=new A.kXO(d,k,s,x,t)
v=C.i.H(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.cx:t.ch
n=y.p
o=F.C(B.a([new A.bW0(x,8*v,AN.nj),new F.au(1,C.S,B.d(p.toUpperCase(),AO.mT,m,m,m,m,m,m,m,m,s.w.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=j==null?m:j.a
p=d.c
p.toString
p=Q.bP(p)!==O.a8?C.ad:AH.j9
v=B.a([o,Q.fp(new A.kY8(x,d,j,s),m,C.dN,p,new H.ax(v,y.cb),m,new B.jy(t.ch,t.ay),y.d1)],n)
if(x)v.push(B.d(d.a.c.ci(j.d)+A.nJy(d)+new D.e(d.a.c.b.b).oT(k.a),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))
else{if(r!=null){p=r.a
p=p[1]===G.lL&&p[3]==="maya"}else p=!1
if(p){p=d.a.c
v.push(B.d(new D.e(p.b.b).lv(r,p.d6(r.a[3])),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))}else if(u.length===0)v.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))}v=B.i(v,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.e.$0())
else{l=p.c.jG(C.eB)
l=P.lz(new A.kY9(w),d.a.c.a.e.$0(),l,y.k)}return new H.a6(new A.kYa(d,u,new A.kYE(x,d,q,u),x,E.pe(m,m,B.i(B.a([v,l],n),C.k,m,C.cO,C.j,8,C.c),!0,AL.lJ,m,I.b7,!0,m,m)),L.j2)},
nJo(d){var x=$.dz(),w=B.T(B.am(x),B.aw(x),B.aF(x)+(1-B.b8(x)),0,0,0,0)
return new H.a6(new A.l_O(d,d.a.c.jc(w),d.a.c.hD(w)),null)},
nIM(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.z.a[4]
l=l==null?n:l.b
x=e.a
w=l===x
v=m.ci(e.d)
m=d.a.c.b.b
u=D.b_(e.b,m)
l=y.O
t=e.y
s=B.d(u,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=B.d(v,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
q=u+", "+v
m=w?q+", "+new D.e(m).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):q
if(t){q=d.c
q.toString
q=E.cC(q)
q=Bm.ed(n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,Bn.aP,n,new B.aK(B.dp(n,n,(q==null?$.cA():q).a.ch,n,C.kB,n,n,n,n,n,n,n,n,n,n,n,n,!0,n,n,n,n,n,n,n,n),y.aP))}else q=n
p=d.c
p.toString
p=E.cC(p)
if(p==null)p=$.cA()
p=E.ffS(t,new A.kWX(),K.a83,C.l,n,p)
o=w?M.f6D:n
return new B.cY(B.J(n,n,t,E.vy(!0,!1,new B.a2(!0,new A.KH(p,new H.ax("today-plan-lead-"+x,l)),n),1,n,new A.kWJ(d,e),!1,m,!1,q,r,s,o,n,n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),new H.ax("plan-"+x,l))},
m96(d){var x=0,w=B.aq(y.l),v
var $async$m96=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.ecK(),$async$m96)
case 3:v=new A.bHH(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$m96,w)},
mtR(d){return AA.B_(new A.lrq(d),C.ad,null,C.ad,y.H)},
bQ8:function bQ8(d,e,f){this.c=d
this.d=e
this.a=f},
bQo:function bQo(){var _=this
_.e=_.d=$
_.c=_.a=null},
i8m:function i8m(d){this.a=d},
i8n:function i8n(d){this.a=d},
i8U:function i8U(d){this.a=d},
i8V:function i8V(d){this.a=d},
idG:function idG(d){this.a=d},
id5:function id5(d,e){this.a=d
this.b=e},
icA:function icA(d){this.a=d},
icp:function icp(d,e){this.a=d
this.b=e},
icq:function icq(d,e){this.a=d
this.b=e},
icy:function icy(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
i9o:function i9o(d,e){this.a=d
this.b=e},
i9p:function i9p(d,e){this.a=d
this.b=e},
icr:function icr(d,e){this.a=d
this.b=e},
ics:function ics(d,e){this.a=d
this.b=e},
ict:function ict(d,e){this.a=d
this.b=e},
icu:function icu(d,e){this.a=d
this.b=e},
icv:function icv(d,e){this.a=d
this.b=e},
icw:function icw(d,e){this.a=d
this.b=e},
icx:function icx(d){this.a=d},
bNz:function bNz(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
hOI:function hOI(d,e){this.a=d
this.b=e},
hOO:function hOO(d,e){this.a=d
this.b=e},
hOB:function hOB(d,e){this.a=d
this.b=e},
hOx:function hOx(d,e){this.a=d
this.b=e},
hOt:function hOt(d,e){this.a=d
this.b=e},
hOk:function hOk(d,e){this.a=d
this.b=e},
hOd:function hOd(d,e){this.a=d
this.b=e},
hOl:function hOl(d,e,f){this.a=d
this.b=e
this.c=f},
hOb:function hOb(d){this.a=d},
hOc:function hOc(d,e){this.a=d
this.b=e},
jFe:function jFe(d){this.a=d},
kEY:function kEY(d){this.a=d},
kEX:function kEX(d){this.a=d},
kEt:function kEt(d){this.a=d},
kEg:function kEg(d){this.a=d},
kE3:function kE3(d){this.a=d},
kDe:function kDe(d){this.a=d},
kDd:function kDd(d,e){this.a=d
this.b=e},
kDb:function kDb(){},
kD9:function kD9(d,e){this.a=d
this.b=e},
kCQ:function kCQ(d,e){this.a=d
this.b=e},
kDc:function kDc(d){this.a=d},
kyU:function kyU(d){this.a=d},
kAa:function kAa(){},
kBM:function kBM(d){this.a=d},
kAC:function kAC(d){this.a=d},
kBN:function kBN(d,e){this.a=d
this.b=e},
kAB:function kAB(d){this.a=d},
kBO:function kBO(d){this.a=d},
kAz:function kAz(){},
kBP:function kBP(d,e){this.a=d
this.b=e},
kAy:function kAy(d){this.a=d},
kBR:function kBR(d,e){this.a=d
this.b=e},
kAx:function kAx(d){this.a=d},
kBS:function kBS(d){this.a=d},
kBT:function kBT(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
kAw:function kAw(d,e){this.a=d
this.b=e},
ktM:function ktM(d,e){this.a=d
this.b=e},
ktI:function ktI(d){this.a=d},
kuv:function kuv(){},
ku5:function ku5(d,e){this.a=d
this.b=e},
ku6:function ku6(d,e,f){this.a=d
this.b=e
this.c=f},
ktX:function ktX(d,e,f){this.a=d
this.b=e
this.c=f},
ku7:function ku7(d,e){this.a=d
this.b=e},
ktD:function ktD(d){this.a=d},
kt3:function kt3(){},
kt4:function kt4(d,e,f){this.a=d
this.b=e
this.c=f},
ksV:function ksV(d,e,f){this.a=d
this.b=e
this.c=f},
kt5:function kt5(d,e){this.a=d
this.b=e},
kt6:function kt6(d,e){this.a=d
this.b=e},
kuP:function kuP(d){this.a=d},
kzY:function kzY(d,e){this.a=d
this.b=e},
kzO:function kzO(d,e){this.a=d
this.b=e},
kzG:function kzG(d){this.a=d},
kzm:function kzm(d,e){this.a=d
this.b=e},
kzH:function kzH(d,e,f){this.a=d
this.b=e
this.c=f},
kyD:function kyD(d){this.a=d},
kxh:function kxh(d,e){this.a=d
this.b=e},
kx1:function kx1(d,e){this.a=d
this.b=e},
kwB:function kwB(d,e,f){this.a=d
this.b=e
this.c=f},
kvN:function kvN(d,e){this.a=d
this.b=e},
kvg:function kvg(d,e){this.a=d
this.b=e},
kvO:function kvO(d,e){this.a=d
this.b=e},
kvI:function kvI(d,e){this.a=d
this.b=e},
kvP:function kvP(d,e){this.a=d
this.b=e},
kvH:function kvH(d,e){this.a=d
this.b=e},
kvQ:function kvQ(d,e){this.a=d
this.b=e},
kvG:function kvG(d,e){this.a=d
this.b=e},
kxg:function kxg(d,e){this.a=d
this.b=e},
kx2:function kx2(d,e){this.a=d
this.b=e},
kwG:function kwG(d,e,f){this.a=d
this.b=e
this.c=f},
kwC:function kwC(d){this.a=d},
ljq:function ljq(d){this.a=d},
biE:function biE(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lqE:function lqE(d){this.a=d},
lr2:function lr2(d,e){this.a=d
this.b=e},
lqF:function lqF(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lqy:function lqy(d,e){this.a=d
this.b=e},
lqz:function lqz(d){this.a=d},
kPr:function kPr(d,e,f){this.a=d
this.b=e
this.c=f},
kP8:function kP8(d,e,f){this.a=d
this.b=e
this.c=f},
kKj:function kKj(d){this.a=d},
kKk:function kKk(d,e){this.a=d
this.b=e},
kJS:function kJS(d){this.a=d},
kJF:function kJF(d,e){this.a=d
this.b=e},
kJE:function kJE(d){this.a=d},
kPy:function kPy(d){this.a=d},
kLd:function kLd(d){this.a=d},
kL0:function kL0(d,e){this.a=d
this.b=e},
kL_:function kL_(d,e){this.a=d
this.b=e},
kKB:function kKB(d,e){this.a=d
this.b=e},
kLn:function kLn(d){this.a=d},
kOW:function kOW(d){this.a=d},
kOO:function kOO(d){this.a=d},
kOP:function kOP(d){this.a=d},
kJf:function kJf(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
kJ7:function kJ7(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
kIY:function kIY(d,e){this.a=d
this.b=e},
kJ6:function kJ6(d,e,f){this.a=d
this.b=e
this.c=f},
kIZ:function kIZ(d,e){this.a=d
this.b=e},
kNj:function kNj(d){this.a=d},
kLM:function kLM(d,e){this.a=d
this.b=e},
kNk:function kNk(d){this.a=d},
kNl:function kNl(d){this.a=d},
kLL:function kLL(d,e){this.a=d
this.b=e},
kNm:function kNm(){},
kNn:function kNn(d){this.a=d},
kLK:function kLK(d,e){this.a=d
this.b=e},
kNo:function kNo(d){this.a=d},
kNp:function kNp(d){this.a=d},
kLJ:function kLJ(d,e){this.a=d
this.b=e},
kNq:function kNq(d){this.a=d},
kLH:function kLH(d,e){this.a=d
this.b=e},
kNr:function kNr(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aON:function aON(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
bYP:function bYP(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
j6s:function j6s(d){this.a=d},
j6l:function j6l(d,e){this.a=d
this.b=e},
aNx:function aNx(d,e){this.c=d
this.a=e},
bQD:function bQD(){this.d=$
this.c=this.a=null},
igb:function igb(d){this.a=d},
ig6:function ig6(d){this.a=d},
ifk:function ifk(d,e){this.a=d
this.b=e},
ig7:function ig7(d){this.a=d},
ifH:function ifH(d,e){this.a=d
this.b=e},
ifL:function ifL(d){this.a=d},
ifG:function ifG(d,e){this.a=d
this.b=e},
l3I:function l3I(d){this.a=d},
l32:function l32(d){this.a=d},
l1A:function l1A(){},
l1B:function l1B(d){this.a=d},
l1C:function l1C(d){this.a=d},
l1E:function l1E(d,e){this.a=d
this.b=e},
l1F:function l1F(d,e){this.a=d
this.b=e},
l38:function l38(){},
kWs:function kWs(){},
kY7:function kY7(d){this.a=d},
kYE:function kYE(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kZd:function kZd(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kZ2:function kZ2(d){this.a=d},
kZ3:function kZ3(d){this.a=d},
kXO:function kXO(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
kY8:function kY8(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kY9:function kY9(d){this.a=d},
kYa:function kYa(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
l_O:function l_O(d,e,f){this.a=d
this.b=e
this.c=f},
l_A:function l_A(d){this.a=d},
l_B:function l_B(d){this.a=d},
kWJ:function kWJ(d,e){this.a=d
this.b=e},
kWX:function kWX(){},
KH:function KH(d,e){this.c=d
this.a=e},
be2:function be2(d,e){this.c=d
this.a=e},
jcH:function jcH(d){this.a=d},
bW0:function bW0(d,e,f){this.c=d
this.d=e
this.a=f},
c7T:function c7T(d,e,f){this.b=d
this.c=e
this.a=f},
TO:function TO(d,e,f){this.c=d
this.d=e
this.a=f},
dpI:function dpI(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
iJC:function iJC(){},
dcd:function dcd(d,e,f){this.c=d
this.d=e
this.a=f},
i1Y:function i1Y(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
bj8:function bj8(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lfw:function lfw(){},
lfg:function lfg(d){this.a=d},
lep:function lep(d){this.a=d},
leq:function leq(d){this.a=d},
ler:function ler(d){this.a=d},
lgb:function lgb(d,e){this.a=d
this.b=e},
ldZ:function ldZ(d){this.a=d},
ld5:function ld5(d){this.a=d},
ld7:function ld7(d){this.a=d},
ld6:function ld6(d){this.a=d},
dVJ:function dVJ(d){this.a=d},
bHH:function bHH(d,e){this.c=d
this.a=e},
dVF:function dVF(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
k9k:function k9k(d){this.a=d},
k9l:function k9l(d){this.a=d},
k9m:function k9m(d){this.a=d},
k9i:function k9i(d){this.a=d},
k9j:function k9j(d){this.a=d},
k9h:function k9h(d,e){this.a=d
this.b=e},
k9g:function k9g(d){this.a=d},
k9f:function k9f(d){this.a=d},
lrq:function lrq(d){this.a=d},
cah:function cah(d,e){this.c=d
this.a=e},
aqZ(d,e,f,g,h,i){return new E.QM(d,i,e,h,f,g,null)},
mmv(d,e,f,g,h,i){return new E.X4(g,h,i,d,e,null,f,null)}},M,E,K,AA,P,AB,L,D,Aa,AC,AD,N,Y,AE,Ab,AF,S,G,AG,AH,AI,R,AJ,Ac,AK,Ad,Z,AL,AM,AN,AO,AP,Ae,AQ,AR,Q,AS,X,T,AT,AU,AV,Af,A_,AW,AX,Ag,AY,AZ,F,I,B_,O,B0,B1,B2,B3,B4,B5,B6,B7,B8,B9,Ba,Bb,Bc,Ah,Bd,Be,A0,Ai,A1,Bf,Bg,Bh,A2,Bi,Bj,Bk,Bl,Bm,Bn
J=c[1]
B=c[0]
C=c[2]
A3=c[983]
A4=c[984]
Aj=c[985]
Ak=c[986]
Al=c[995]
Am=c[353]
An=c[994]
H=c[343]
Ao=c[1002]
U=c[999]
Ap=c[1000]
Aq=c[1004]
Ar=c[991]
A5=c[998]
As=c[1048]
A6=c[764]
At=c[390]
Au=c[997]
Av=c[1008]
Aw=c[438]
Ax=c[957]
V=c[342]
A7=c[175]
W=c[401]
Ay=c[715]
A8=c[579]
A9=c[1049]
Az=c[510]
A=a.updateHolder(c[41],A)
M=c[1047]
E=c[67]
K=c[780]
AA=c[336]
P=c[226]
AB=c[171]
L=c[921]
D=c[233]
Aa=c[306]
AC=c[708]
AD=c[310]
N=c[181]
Y=c[268]
AE=c[368]
Ab=c[434]
AF=c[207]
S=c[309]
G=c[918]
AG=c[543]
AH=c[631]
AI=c[332]
R=c[206]
AJ=c[924]
Ac=c[276]
AK=c[923]
Ad=c[165]
Z=c[195]
AL=c[953]
AM=c[670]
AN=c[950]
AO=c[951]
AP=c[337]
Ae=c[952]
AQ=c[725]
AR=c[929]
Q=c[328]
AS=c[164]
X=c[325]
T=c[354]
AT=c[949]
AU=c[927]
AV=c[974]
Af=c[247]
A_=c[243]
AW=c[942]
AX=c[605]
Ag=c[297]
AY=c[941]
AZ=c[194]
F=c[341]
I=c[363]
B_=c[255]
O=c[346]
B0=c[223]
B1=c[945]
B2=c[946]
B3=c[215]
B4=c[948]
B5=c[205]
B6=c[937]
B7=c[938]
B8=c[361]
B9=c[298]
Ba=c[143]
Bb=c[962]
Bc=c[954]
Ah=c[252]
Bd=c[618]
Be=c[830]
A0=c[970]
Ai=c[973]
A1=c[971]
Bf=c[972]
Bg=c[203]
Bh=c[148]
A2=c[595]
Bi=c[976]
Bj=c[977]
Bk=c[163]
Bl=c[932]
Bm=c[313]
Bn=c[365]
A.cA4.prototype={
h(d){var x,w,v=null,u=E.cC(d)
if(u==null)u=$.cA()
x=B.U(d,C.iz)
x=x==null?v:x.as
w=E.Iz(B.a([null,u.as],y.L))
return Q.bL(v,!1,new A.fdQ(this,u,x!==!0),v,v,!0,v,!0,v,v,!1,v,!0,C.r,!1,w,v,v,this.f,v,O.ag,!1,v,this.r,v,v,v,v)}}
A.cAy.prototype={
h(d){var x=this,w=null,v=x.w,u=x.r,t=E.cC(d)
t=(t==null?$.cA():t).bl
return new B.cY(B.J(w,w,w,new A.aZH(u,E.vy(!0,!1,w,1,w,new A.ffs(x,v),!1,w,!1,t,w,x.d,new B.a2(!0,E.mKc(v,w,u),w),w,w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,C.o,w),w)}}
A.czS.prototype={
h(d){var x,w=this,v=E.cC(d)
if(v==null)v=$.cA()
x=E.cC(d)
x=B.a([null,(x==null?$.cA():x).y1],y.L)
return E.mmq(E.ts(new Aa.v(x,C.l),E.n2E(!0,w.d,w.r,w.f,w.x,w.e)),v.y1)}}
A.aZH.prototype={
aV(d){return d.f!==this.f}}
A.czX.prototype={
h(d){var x,w,v,u,t,s,r=null,q=E.cC(d)
if(q==null)q=$.cA()
x=q.b.f
w=this.d
v=w.length===0?r:B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
if(v==null)return C.an
u=x.r
if(u==null)u=14
t=x.as
if(t==null)t=1
s=q.a.cy
return new B.n(AG.ef,B.J(r,r,r,F.C(B.a([new B.u(r,u*t,B.R(B.a9(E.mc(d,Az.ds,s,16),r,!1,r,new A.dgU(s,r),C.r,!1),r,r),r),Ab.aC,F.Q(E.lD(v,r,r,x.u(s),r),1)],y.p),C.v,r,C.b,C.j,0,r,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),r)}}
A.dgU.prototype={
L(d,e){var x,w,v=e.ds(C.O),u=e.gb6()
$.B()
x=B.G()
w=this.b
x.r=w.C(w.a*0.45).gt()
x.z=AC.lo
return d.bX(v,u/2+1,x)},
a_(d){return!d.b.i(0,this.b)}}
A.bQ8.prototype={
p(){return new A.bQo()}}
A.bQo.prototype={
geo(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.b_(x.as.b.b,w)
v=this.d=new F.cB(new B.dC(w,C.cJ,C.bF),$.a3())}return v},
gj0(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.b_(x.as.b.c,w)
v=this.e=new F.cB(new B.dC(w,C.cJ,C.bF),$.a3())}return v},
m(){var x=this.geo(),w=$.a3()
x.k1$=w
x.id$=0
x=this.gj0()
x.k1$=w
x.id$=0
this.R()},
cbC(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jS(u.d).length===0)return E.bye(v,Ar.ww,v,K.S3,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.cC(u)
if(x==null)x=$.cA()
u=w.a
return new P.re(u.c.a.c,u.d,new A.i8m(x),new A.i8n(w),L.kZ,v)},
cbD(){return new AZ.tz(new A.i8U(this),new A.i8V(this),null)},
cj(){var x=0,w=B.aq(y.H),v=this
var $async$cj=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cR(),$async$cj)
case 2:if(e&&v.c!=null)v.a.c.a.c.fv(null)
return B.ao(null,w)}})
return B.ap($async$cj,w)},
h(d){return new B.bx(new A.idG(this),null,this.a.c.a.c,null)}}
A.bNz.prototype={
h(d){var x=this,w=null
return E.vy(!0,!1,w,1,w,new A.hOI(x,d),!1,w,w,w,w,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w,B.d(x.c.h2(x.e),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))}}
A.biE.prototype={
h(d){var x,w,v=null,u=this.c,t=u?0:-48
t=B.dH(this.d?0:-48,M.dwN,v,v,0,0,t,v)
x=y.p
w=B.a([],x)
if(!u)w.push(K.a80)
w.push(this.e)
return B.e7(new B.ad(C.N,v,C.a0,C.B,B.a([t,B.i(w,C.k,v,C.b,C.f,0,C.c)],x),v),C.n,v)}}
A.aON.prototype={
p(){return new A.bYP(this.$ti.l("bYP<1>"))}}
A.bYP.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.i(B.a([E.mK4(t,w.e,new A.j6s(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aNx.prototype={
p(){return new A.bQD()}}
A.bQD.prototype={
gcn(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dz()
v=P.uG(x.i(0,B.T(B.am(w),B.aw(w),B.aF(w)+(1-B.b8(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aJ()
u.d=v
t=v}return t},
m(){var x=this.gcn()
x.k1$=$.a3()
x.id$=0
this.R()},
h(d){return new B.bx(new A.igb(this),null,this.gcn(),null)}}
A.KH.prototype={
h(d){return B.bi(B.R(this.c,null,null),24,null)}}
A.be2.prototype={
h(d){var x=E.cC(d),w=(x==null?$.cA():x).a,v=C.q.a5(C.d.eN(G.bn,new A.jcH(this)),3)
A:{if(0===v){x=w.as
break A}if(1===v){x=w.Q
break A}x=w.z
break A}return B.bi(new E.JA(E.fd4(x,w).kL(4),K.pL.mT(16),!0,null,null),16,null)}}
A.bW0.prototype={
h(d){var x,w,v,u,t,s=null,r=E.cC(d),q=(r==null?$.cA():r).a
r=Q.bP(d)!==O.a8?C.ad:B8.hT
x=this.d
w=this.c
v=w?q.as.a:q.d
u=Ac.dY(w?q.as.b:q.id,-1,C.K,1)
t=B.a([],y.V)
if(w)t.push(new B.cd(0,C.aM,q.as.a.C(0.45),C.O,x))
return A7.kW(s,s,s,s,C.aI,new B.aj(v,s,u,s,t,s,s,C.bC),r,s,x,s,s,s,s,s,x)}}
A.c7T.prototype={
L(d,e){var x,w,v,u=this.b
if(u<=0)return
x=$.B()
w=B.G()
v=this.c
w.r=v.C(v.gbm()*u).gt()
w.b=C.a_
w.c=2
w.d=I.aR
w.e=I.bE
x=new B.ab(x.r,C.P,null,null,B.a([],y.v))
u=e.a
v=e.b
x.M(new B.by(u*0.14,v*0.52))
x.M(new B.at(u*0.4,v*0.76))
x.M(new B.at(u*0.86,v*0.26))
d.ac(x,w)},
a_(d){return d.b!==this.b||!d.c.i(0,this.c)}}
A.TO.prototype={
bgo(){var x,w,v,u,t,s=null,r=y.p,q=B.a([],r)
for(x=H.a0(this.d,0,y.l),w=J.P(x.a),x=x.b,v=new H.a1(w,x);v.B();){u=v.c
u=u>=0?new B.w(x+u,w.gF()):B.M(B.X())
t=B.a([],r)
if(u.a>0)t.push(K.a80)
t.push(u.b)
C.d.D(q,t)}return E.pe(s,s,B.i(q,C.k,s,C.b,C.f,0,C.c),!0,this.a,s,C.G,!0,s,s)},
h(d){var x=null
return E.X1(this.d,B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))}}
A.dpI.prototype={
h(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=E.cC(a8)
if(a7==null)a7=$.cA()
x=a7.a
w=$.dz()
v=B.T(B.am(w),B.aw(w),B.aF(w)+(1-B.b8(w)),0,0,0,0)
u=this.d
t=C.q.cs(C.d.aL(u,480,new A.iJC())+479,480)*480
s=this.c
r=a7.b.w
q=B.d(s.b4(t),a6,a6,a6,a6,a6,a6,a6,a6,a6,r,a6,a6,a6,a6,a6)
p=y.p
o=B.a([],p)
for(u=H.a0(u,0,y.S),n=J.P(u.a),u=u.b,m=new H.a1(n,u),l=x.ch,k=y.O,j=this.e,i=x.ay,h=s.a===G.ao,g=w.a,f=w.b,w=w.c;m.B();){e=m.c
e=e>=0?new B.w(u+e,n.gF()):B.M(B.X())
d=e.a
a0=e.b
e=B.T(B.am(v),B.aw(v),B.aF(v)+d,0,0,0,0)
e=s.gcw()[B.b8(e)-1]
a1=s.b4(a0)
a2=""+d
a3=B.T(B.am(v),B.aw(v),B.aF(v)+d,0,0,0,0)
a3=a3.a===g&&a3.b===f&&a3.c===w
if(j){a4=B.T(B.am(v),B.aw(v),B.aF(v)+d,0,0,0,0)
a4=(h?G.cq[B.b8(a4)-1]:s.gcw()[B.b8(a4)-1])[0]}else{a4=B.T(B.am(v),B.aw(v),B.aF(v)+d,0,0,0,0)
a4=h?G.cq[B.b8(a4)-1]:s.gcw()[B.b8(a4)-1]}a5=B.T(B.am(v),B.aw(v),B.aF(v)+d,0,0,0,0)
a2=B.i(B.a([new F.bv(1,C.a9,new A.dcd(a0/t,a3,new H.ax("today-day-slot-"+a2,k)),a6),new B.O(a4,a6,r.ER(a5.a===g&&a5.b===f&&a5.c===w?i:l,0),a6,a6,a6,a6,a6,a6,a6,1,a6,a6,a6,a6,a6,new H.ax("today-day-label-"+a2,k))],p),C.h,a6,C.b,C.j,8,C.c)
o.push(new F.bv(1,C.a9,new B.dg(new B.hj(a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,e+", "+a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6,a6,a6,a6),!1,!1,a6,!0,!1,a2,a6),a6))}return E.pe(a6,a6,B.i(B.a([q,F.Q(F.C(o,C.k,A0.zU,C.b,C.j,0,a6,a6),1)],p),C.k,a6,C.b,C.j,4,C.c),!0,L.j3,a6,AM.eI,!1,a6,a6)}}
A.dcd.prototype={
h(d){var x,w=null,v=E.cC(d),u=(v==null?$.cA():v).a,t=this.d?u.as:u.Q
v=t.a
x=AS.r6(v,B.a([u.d],y.Z),3)
return B.R(new B.u(14,w,new H.a6(new A.i1Y(this,u,x,x.i(0,v)?t.c:B.dB(I.fF,x)),w),w),w,w)}}
A.bj8.prototype={
gfL(){var x=this.d
return x===$?this.d=AB.B1(new A.lfw()):x},
m(){var x=this.e
x.k1$=$.a3()
x.id$=0
this.R()},
cR(){var x=0,w=B.aq(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cR=B.ar(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.gi8())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.cfH(new A.lfg(r),p,y.y),$async$cR)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jI()
v=p
s=[1]
x=4
break
s.push(5)
x=4
break
case 3:s=[2]
case 4:u=2
r.r=!1
x=s.pop()
break
case 5:case 1:return B.ao(v,w)
case 2:return B.an(t.at(-1),w)}})
return B.ap($async$cR,w)},
bJ(d){return this.bhO(d)},
bhO(d){var x=0,w=B.aq(y.H),v,u=this,t
var $async$bJ=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cR(),$async$bJ)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fv(null)
x=6
return B.ae($.aE.gpH(),$async$bJ)
case 6:case 5:if(u.c!=null)u.a.c.fm(d)
case 1:return B.ao(v,w)}})
return B.ap($async$bJ,w)},
dE(d){return this.czr(d)},
czr(d){var x=0,w=B.aq(y.H),v=this,u,t
var $async$dE=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cR(),$async$dE)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fv(d)
return B.ao(null,w)}})
return B.ap($async$dE,w)},
hC(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===G.dg){v=v.as
v=(v==null?w:v.gi8())===!0&&x.a.c.jI()}else v=u
else v=u
else v=u
if(v){AF.xl()
v=x.gfL()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.md1(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
eK(){var x=0,w=B.aq(y.H),v=this,u
var $async$eK=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bJ(G.bm),$async$eK)
case 2:if(v.c!=null&&v.a.c.r===G.bm){u=v.a.c
u.fm(G.bm)
u.CW=0
u.X()}return B.ao(null,w)}})
return B.ap($async$eK,w)},
ig(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.CW!=null)return
x=p.c
x.toString
n=n.b.b
w=new D.e(n).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
n=B.d(new D.e(n).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=B.a([],y.c)
for(u=0;u<4;++u){t=G.bN[u]
s=new D.e(p.a.c.b.b)
v.push(new S.bY([s.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),s.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),s.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),s.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t.a],o,o,new A.lgb(p,t),o,C.ar,o,!0,o))}v.push(new S.bY(new D.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,A.kL4(p),o,C.ar,o,!0,o))
v.push(new S.bY(new D.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),o,o,p.giz(),o,C.ar,o,!0,o))
s=p.a.c
if(s.as!=null){s=new D.e(s.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
r=p.c
r.toString
q=N.eP()
v.push(new S.bY(s,o,o,p.giq(),o,C.ar,Y.iG(r,new B.cI(C.cZ,!N.eP(),!1,!1,q,C.aO),!0),!0,o))}E.nbK(v,x,n,w)},
gj2(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a4(r,C.af,y.w).w
x=u.glm()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.X5(E.zG(!1,B.b2(A2.fJ,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=N.eP()
v=r+"  "+Y.iG(w,new B.cI(C.fd,!N.eP(),!1,!1,v,C.aO),!0)
v=E.X5(E.zG(!1,B.b2(AK.qA,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,v,t),v)
r=v}return r},
kA(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.y.a){case 1:r=d.$0()
break
case 2:x=B.b2(Al.EX,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=r.b.b
v=B.d(new D.e(w).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=B.d(new D.e(w).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
u=this.c
u.toString
v=E.bye(E.jt(B.d(Q.S(u).gi4(),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),Bc.uC,!1,s,r.gea()),x,w,K.a82,v)
r=v
break
case 0:r=new D.e(r.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(t=0;t<4;++t)x.push(M.dwt)
r=B.J(s,s,s,B.i(x,C.k,s,C.b,C.j,8,C.c),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bx(new A.ldZ(this),null,this.a.c,null)}}
A.dVJ.prototype={
h(d){var x,w,v=null,u=E.cC(d)
if(u==null)u=$.cA()
x=u.a
w=E.fd4(x.as,x)
return B.J(v,v,v,F.C(B.a([B.bi(new E.JA(w,K.pL.mT(40),!0,B.R(B.b2(B7.qB,v,v,w.e,v,v,v,v,v,v,v,18,v,v),v,v),v),40,v),new F.au(1,C.S,B.d("Stint",v,v,v,v,v,v,v,v,v,u.b.c,v,v,v,v,v),v)],y.p),C.h,v,C.b,C.j,12,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,"Stint",v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)}}
A.bHH.prototype={
p(){return new A.dVF(new B.ak(null,y.t))}}
A.dVF.prototype={
gfZ(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pd()
w=P.v6(x,v.a.c,$.nhn())
w.dt()
v.d!==$&&B.aJ()
v.d=w
u=w}return u},
m(){this.gfZ().m()
this.R()},
h(d){return new B.bx(new A.k9k(this),null,this.gfZ().b,null)}}
A.cah.prototype={
p(){var x=null,w=y.z
return new A.bj8(new F.cB(I.bt,$.a3()),new B.ak(x,y.f),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
var z=a.updateTypes(["~(ki)","a2p(c)","z(h7)","~()","bI<~>()","ev(c,E)","a6()","X3<~>(b(c))","~(eN)","C7(c)","ba(c,cB,~()?)","a6(c,b?)","kz<l>(c,E)","bt(c,W<V>,b?)","QM(c)","ky<a8?>(c,b?)","Ko(c)","ar1()","BS(c,E)","biE(c,x)","aZF(c,Y<x>)","aZB(c,cx)","aqY(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dV?,l,+(l,l,l,l)),z,ji))","aZU(c,cx)","aZE(c)","fg(c)","~(eo)","hr(c,b?)","hz(c,E)","hz(c)","~(W<ep>)","aNx(c)","~(eR)","l(ek)","~(ek)","TO(c,iI<aX>)","~(bY)","aZR(c,~(~()))","a2w(b)","aqS(c,b?)","a2v(dE)","~(en)"])
A.fdQ.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=this.b,j=new Aa.v(B.a([null,k.as],y.L),e),i=E.vz(j,E.tY(k,K.ii,e,this.c,A8.ab,!1,l),k.d.a,A8.ab),h=j.gbf()
h=h==null?l:h.b
if(h==null)h=76
x=k.b
w=x.r
h=E.te(d,h,w,l)
x=x.x
v=E.te(d,0,x,l)
u=B.U(d,C.A)
u=u==null?l:u.gT()
if(u==null)u=C.w
t=w.r
t.toString
t=u.a7(t)
u=w.as
if(u==null)u=1
s=B.U(d,C.A)
s=s==null?l:s.gT()
if(s==null)s=C.w
r=j.gao()
q=s.a7(r==null?18:r)
s=j.gdd()
v=E.Ar(j,1/0,1/0,h+v,0)
h=j.ghW()
r=k.c
r=k.e.mT(48+r.b*r.c)
k=j.V(d.q(y.I).w)
if(k==null)k=As.Qc
p=y.p
o=B.a([],p)
n=i.e
m=this.a
C.d.D(o,B.a([new B.u(l,Math.max(q,t*u),B.R(B.bB(m.e,new B.bf(q,l,l,l,l,n,l,l,l)),l,l),l),Ab.aC],p))
o.push(F.Q(E.lD(m.c,2,C.Y,w.I(j.gG()).u(n),l),1))
w=B.a([F.C(o,C.v,l,C.b,C.j,0,l,l)],p)
C.d.D(w,B.a([AE.ay,E.lD(m.d,1,l,x.u(B.y(n,i.a,0.25)),C.bP)],p))
return new Q.bt(s,O.a4,new B.t(v,new E.t0(i,r,!0,h,new B.n(k,B.i(w,C.k,l,C.cO,C.f,0,C.c),l),l),l),l)},
$S:z+13}
A.ffs.prototype={
$0(){return this.b.$1(!this.a.r)},
$S:0}
A.i8m.prototype={
$2(d,e){var x=null
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,this.a.b.w,C.a1,x,x,x,x)},
$S:61}
A.i8n.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.b_(t[5],u)
x=t[2]
v=v.d6(x)
w=t[0]
return E.cAa(!0,null,x==="maya",e.c,v,t[3],u,w)},
$S:z+22}
A.i8U.prototype={
$1(d){var x=this.a.a
return x.c.a.c.ms(x.d,d)},
$S:1}
A.i8V.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.Q(E.a2u(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.zG(!1,Ax.pK,x,f,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.ct,x,C.b,C.j,8,x,x)},
$S:z+10}
A.idG.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.id5(x,v),null,v,null)},
$S:11}
A.id5.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0="Task details",a1="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a2="Estimate (minutes)",a3="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a4="Sch\xe4tzung (Minuten)",a5="Priority",a6="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a7="Priorit\xe4t",a8=this.a,a9=this.b,b0=a8.a.c.a.c.jS(a9.b.a),b1=a8.a.c.a.c,b2=b1.x===G.h8,b3=a9.b,b4=a9.c?a9.jB(new D.e(b1.b.b)):C.dI
b1=a8.a
x=b1.c
w=E.aZt(C.aE,a8.gik(),B.d(new D.e(x.a.c.b.b).j(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
if(b2){x=a8.cbD()
v=x
x=b1
b1=v}else{b1=x.c
b1.toString
x=N.eP()
x=Y.iG(b1,new B.cI(C.cZ,!N.eP(),!1,!1,x,C.aO),!0)
b1=a9.gi8()?a8.a.c.giq():d
u=a8.a
x=E.X5(E.yB(!1,B.d(new D.e(u.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),Au.oS,!1,d,b1),x)
b1=x
x=u}x=x.c.a.c
u=x.b.b
t=new D.e(u).j(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
s=x.x
r=y.Q
q=y.p
s=B.a([E.mmw(x.gTK(),t,B.a([new E.qX(G.xc,B.d(new D.e(u).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r),new E.qX(G.h8,B.d(new D.e(u).q8(b0.length),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r)],y.x),s,y.m)],q)
if(b2)s.push(a8.cbC())
else{x=E.mmx(B.d(b3.a,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.b2(A5.ayx,d,d,d,d,d,d,d,d,d,d,d,d,d),d)
u=new D.e(a8.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.a2u(d,!1,a8.geo(),!0,d,b4.v(0,"title"),d,d,d,d,d,d,d,u,d,1,d,!1,new A.icp(a8,a9),d,d,d,d,d)
t=new D.e(a8.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.a2u(d,!1,a8.gj0(),!0,d,d,d,d,d,d,d,d,d,t,d,7,3,!1,new A.icq(a8,a9),d,d,d,d,d)
r=new D.e(a8.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.T(2020,1,1,0,0,0,0)
o=B.T(2040,12,31,0,0,0,0)
o=E.mJT($.dz(),b4.v(0,"due"),p,r,o,a9.grr(),b3.f)
r=B.d(new D.e(a8.a.c.a.c.b.b).j(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
p=C.q.H(b3.r,5,480)
p=B.a([new B.a2(!0,new E.a2r(r,!0,d),d),new B.a7(C.F,d,d,E.mKa(480,5,new A.icr(a9,b3),new D.e(a8.a.c.a.c.b.b).j(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),5,p),d)],q)
n=b4.v(0,"estimate")
if(n!=null)p.push(A.mJW(n))
r=B.i(p,C.k,d,C.b,C.j,0,C.c)
p=a8.a.c.a.c.b.b
m=B.d(new D.e(p).j(a5,a6,"\u512a\u5148\u5ea6",a7),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
p=new D.e(p).j(a5,a6,"\u512a\u5148\u5ea6",a7)
l=y.W
k=B.ct([b3.w],l)
j=B.a([],y.u)
for(i=y.J,h=0;h<3;++h){g=L.jn[h]
f=new D.e(a8.a.c.a.c.b.b)
j.push(new E.qX(g,new B.O([f.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),f.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),f.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][g.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),i))}p=B.i(B.a([new B.a2(!0,new E.a2r(m,!0,d),d),E.mmt(!0,new A.ics(a9,b3),j,k,p,l)],q),C.k,d,C.b,C.j,0,C.c)
m=B.d(new D.e(a8.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
l=B.a([],q)
for(k=b3.x.a,h=0;h<3;++h){e=G.i_[h]
j=new D.e(a8.a.c.a.c.b.b)
l.push(new E.aqV(new B.O([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][e.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k.k(0,e),new A.ict(a9,e),d))}m=B.i(B.a([new B.a2(!0,new E.a2r(m,!0,d),d),Ag.i2(l,I.au,8,8)],q),C.v,d,C.b,C.j,0,C.c)
l=b3.y
k=a8.a.c.a.c.b.b
j=b3.z
k=B.a([new B.cY(B.J(d,d,l,E.vy(!0,!1,d,1,d,new A.icu(a9,b3),!1,d,!1,d,d,B.d(new D.e(k).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.a2(!0,new B.h8(!0,E.czQ(!1,new A.icv(a9,b3),d,!1,l),d),d),d,d),!1,d,d,d,d,d,!1,d,!1,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,C.o,d),d),new A.cAy(B.d(new D.e(k).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),j,new A.icw(a9,b3),d)],q)
if(j){l=a8.a.c.a.c.b.b
k.push(new A.bNz(new D.e(l),new D.e(l).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b3.Q,new A.icx(a9),d))}C.d.D(s,B.a([new B.a7(C.F,d,d,x,d),u,t,new H.a6(new A.icy(a8,b3,b4,a9),d),o,r,p,m,E.X1(k,d)],q))}return F.q4(!1,A.aqZ(B.i(s,C.k,d,C.b,C.j,24,C.c),b1,!1,640,!0,w),new A.icA(a8),y.X)},
$S:z+15}
A.icA.prototype={
$2(d,e){if(!d)this.a.cj()},
$S:83}
A.icp.prototype={
$1(d){return this.b.pq(d,this.a.a.c.a.c.b.b)},
$S:1}
A.icq.prototype={
$1(d){return this.b.pm(d,this.a.a.c.a.c.b.b)},
$S:1}
A.icy.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.U(d,C.A)
x=x==null?l:x.gT()
w=(x==null?C.w:x).a7(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new D.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=y.s
s=B.a([],t)
for(r=0;r<3;++r)s.push(G.bn[r].a)
q=m.c
p=m.d
o=y.N
s=E.mmm(x.a.c.a.c.gl3(),q.v(0,"project"),l,v,new A.i9o(p,u),s,!0,u.d,o)
v=x.a.c.a.c.b.b
n=new D.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new D.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=B.a([],t)
for(r=0;r<5;++r)t.push(G.bX[r].a)
return F.bg(I.L,B.a([new B.u(k,l,s,l),new B.u(k,l,E.mmm(x.a.c.a.c.gl2(),q.v(0,"assignee"),v,n,new A.i9p(p,u),t,!0,u.e,o),l)],y.p),I.au,C.x,I.L,24,16,l)},
$S:z+5}
A.i9o.prototype={
$1(d){var x=this.a
x.b=this.b.p7(d)
x.X()
return null},
$S:1}
A.i9p.prototype={
$1(d){var x=this.a
x.b=this.b.p0(d)
x.X()
return null},
$S:1}
A.icr.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.p5(C.i.a4(d))
x.X()}},
$S:97}
A.ics.prototype={
$1(d){var x=this.a
x.b=this.b.p6(d.gai(d))
x.X()
return null},
$S:z+30}
A.ict.prototype={
$1(d){return this.a.o2(this.b)},
$S:3}
A.icu.prototype={
$0(){var x=this.a,w=this.b
x.b=w.nR(!w.y)
x.X()
return null},
$S:0}
A.icv.prototype={
$1(d){var x=this.a
x.b=this.b.nR(d===!0)
x.X()
return null},
$S:26}
A.icw.prototype={
$1(d){var x=this.a
x.b=this.b.ob(d)
x.X()
return null},
$S:3}
A.icx.prototype={
$1(d){var x=this.a
x.b=x.b.p8(d)
x.X()
return null},
$S:2}
A.hOI.prototype={
$0(){return this.bgK()},
bgK(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new Q.eN(C.q.cs(o,60),C.q.a5(o,60),0)
o=new A.hOO(q,p)
u=v.b
t=y.j
x=B.a4(u,C.af,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.ae(E.mwQ(o,u,B.a([new B.aH(new A.hOk(q,p),null)],y.p),s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.ae(E.cfH(new A.hOl(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.f.$1(r.a*60+r.b)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.hOO.prototype={
$1(d){return new Af.fg(new A.hOB(this.a,this.b),null)},
$S:7}
A.hOB.prototype={
$2(d,e){var x=this.a
return E.mKf(this.b.d,1,new A.hOx(x,e),null,x.a)},
$S:z+37}
A.hOx.prototype={
$1(d){return this.b.$1(new A.hOt(this.a,d))},
$S:z+8}
A.hOt.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.hOk.prototype={
$1(d){var x=null
return E.yB(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.hOd(this.a,d))},
$S:z+9}
A.hOd.prototype={
$0(){var x=this.a.a
B.aD(this.b,!1).aU(x)
return null},
$S:0}
A.hOl.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.bxV(B.a([E.aqU(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.hOb(d)),E.yB(!1,B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.hOc(this.a,d))],y.p),u,v)},
$S:z+1}
A.hOb.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.hOc.prototype={
$0(){var x=this.a.a
B.aD(this.b,!1).aU(x)
return null},
$S:0}
A.jFe.prototype={
$1(d){return new D.e(this.a.a.c.b.b).b4(C.i.a4(d))},
$S:4}
A.kEY.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iN()},
$S:95}
A.kEX.prototype={
$1(d){return A.mtR(new A.kEt(this.a))},
$S:93}
A.kEt.prototype={
$1(d){var x=this.a
return new B.bx(new A.kEg(x),null,x.a.c,null)},
$S:136}
A.kEg.prototype={
$2(d,e){return new H.a6(new A.kE3(this.a),null)},
$S:z+11}
A.kE3.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return R.wK(new A.kD9(w,x),new A.kDb(),new A.kDc(w),new A.kDd(w,x),462,new A.kDe(w),v,null,y.N)},
$S:z+12}
A.kDe.prototype={
$1(d){if(d==null)this.a.a.c.fv(null)},
$S:63}
A.kDd.prototype={
$1(d){var x=this.a
return x.gfL().tz(A.nG7(x),this.b)},
$S:7}
A.kDb.prototype={
$1(d){return E.mmr(d,null,y.H)},
$S:z+7}
A.kD9.prototype={
$2(d,e){var x=this.a
return x.gfL().tm(new H.a6(new A.kCQ(e,x),null),this.b)},
$S:92}
A.kCQ.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bQ8(this.b,x,new H.ax(x,y.O))}return x},
$S:10}
A.kDc.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.aZt(C.aE,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===L.ex&&t.gjD().length!==0
x=B.b2(B6.ux,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.aqZ(A.nLY(B_.pM(E.mJV(v,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,!1,1040,!1,s)},
$S:z+14}
A.kyU.prototype={
$0(){return A.mXT(this.a)},
$S:0}
A.kAa.prototype={
$1(d){return d.lp()},
$S:z+0}
A.kBM.prototype={
$1(d){var x=this.a.a.c
new A.kAC(d).$1(x.c)
x.X()
return null},
$S:1}
A.kAC.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.kBN.prototype={
$1(d){var x,w=null,v=this.a,u=A.nFE(v),t=this.b,s=t.gj8(),r=v.a
if(s===0)t=new D.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new D.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(s).dI(t.gj8())+")"}u=E.jt(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),U.F2,!1,w,u)
t=v.a.c
s=t.e
r=B.b2(s?A2.e7:Ap.rV,w,w,w,w,w,w,w,w,w,w,w,w,w)
t=t.b.b
x=[u,E.jt(B.d(s?new D.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),r,!1,w,new A.kAB(v))]
return Ad.up(C.d.gai(x),w,w,8,C.d.gb8(x),4)},
$S:z+16}
A.kAB.prototype={
$0(){return this.a.a.c.pt()},
$S:0}
A.kBO.prototype={
$1(d){var x=this.a.a.c
new A.kAz().$1(x.c)
x.X()
return null},
$S:3}
A.kAz.prototype={
$1(d){return d.a=L.fu},
$S:z+0}
A.kBP.prototype={
$1(d){var x=this.a.a.c
new A.kAy(this.b).$1(x.c)
x.X()
return null},
$S:3}
A.kAy.prototype={
$1(d){return d.d=d.d.e3(B.ct([this.a],y.X))},
$S:z+0}
A.kBR.prototype={
$1(d){var x=this.a.a.c
new A.kAx(this.b).$1(x.c)
x.X()
return null},
$S:3}
A.kAx.prototype={
$1(d){return d.e=d.e.e3(B.ct([this.a],y.X))},
$S:z+0}
A.kBS.prototype={
$0(){return this.a},
$S:z+17}
A.kBT.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=e.b,r=u.a
s=s-2*r>1040?s-r-1040:r
x=B.aM(u.c,y.l)
w=u.d
v=w.length
if(v===0)x.push(u.e)
else x.push(E.ar_(B.d(new D.e(u.f.a.c.b.b).oP(v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t))
v=y.p
return B9.tC(0,t,C.n,t,C.u,t,I.h6,t,t,t,!1,t,C.y,!1,B.a([new F.DQ(new B.ai(r,8,s,48+u.b.r.d),new Ba.S5(B.a([new Bg.ob(B.i(x,C.k,t,C.b,C.j,16,C.c),t),Bh.NC(new A.kAw(w,u.f),w.length,t)],v),t),t)],v))},
$S:z+18}
A.kAw.prototype={
$2(d,e){var x=this.a,w=x[e]
return new A.biE(e===0,e===x.length-1,A.nF5(this.b,w),new H.ax("task-well-row-"+w.a,y.O))},
$S:z+19}
A.ktM.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.r)
for(x=J.P(e),w=this.b;x.B();)t.push(w[x.gF()])
return E.mmp(new A.ktI(v),t,u)},
$S:z+20}
A.ktI.prototype={
$2(d,e){return E.zG(!1,A6.nA,null,e.e,new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),null)},
$S:z+21}
A.kuv.prototype={
$2(d,e){var x=null
return B.a9(x,x,!1,x,new A.c7T(e,d,x),A9.x6,!1)},
$S:490}
A.ku5.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mR(v.a):x.dE(v)},
$S:0}
A.ku6.prototype={
$0(){var x=this.a,w=this.b
return A.bhy(x,w,new A.ktX(x,w,this.c))},
$S:0}
A.ktX.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c.y)},
$S:0}
A.ku7.prototype={
$0(){return A.mXJ(this.a,this.b)},
$S:0}
A.ktD.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.kt3.prototype={
$1(d){return d.y},
$S:z+2}
A.kt4.prototype={
$0(){var x=this.a,w=this.b
return A.bhy(x,w,new A.ksV(x,w,this.c))},
$S:0}
A.ksV.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c)},
$S:0}
A.kt5.prototype={
$0(){return A.e_H(this.a,this.b)},
$S:0}
A.kt6.prototype={
$0(){return A.mXJ(this.a,this.b)},
$S:0}
A.kuP.prototype={
$2(d,e){var x=this.a
return E.X5(E.zG(!1,A6.nA,null,e.e,x,null),x)},
$S:z+23}
A.kzY.prototype={
$0(){var x=null,w=this.a,v=w.a.c.pf(this.b),u=w.gfL(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.md1(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kzO(w,v))},
$S:0}
A.kzO.prototype={
$0(){var x=this.a.a.c,w=x.a
w.po(this.b)
x.z=w.giV()
x.X()
return null},
$S:0}
A.kzG.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bn[w]
t.push(new E.JD(new B.O(D.b_(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.KH(new A.be2(v.a,u),u),u,u,u,new A.kzm(d,v),!1,u,!1,!0,1,u,u,u))}return E.X1(t,u)},
$S:z+24}
A.kzm.prototype={
$0(){B.aD(this.a,!1).aU(this.b.a)
return null},
$S:0}
A.kzH.prototype={
$0(){return this.a.a.c.oY(this.b,this.c)},
$S:0}
A.kyD.prototype={
$0(){return A.kv7(this.a)},
$S:8}
A.kxh.prototype={
$1(d){return new Af.fg(new A.kx1(this.a,this.b),null)},
$S:z+25}
A.kx1.prototype={
$2(d,e){return B.i(B.a([new H.a6(new A.kwB(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:128}
A.kwB.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a4(d,C.af,y.w).w.a.a>=600){x=B.U(d,C.A)
x=x==null?j:x.gT()
w=e.b/(x==null?C.w:x).a7(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.G)
for(q=y.d,p=0;p<3;++p){o=L.jg[p]
n=new D.e(x.a.c.b.b)
r.push(new E.xG(o,new B.O([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.ff8(r,u,new A.kvN(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.F)
for(m=y.q,p=0;p<3;++p){o=L.jk[p]
l=new D.e(x.a.c.b.b)
n.push(new E.xG(o,new B.O([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.ff8(n,u,new A.kvO(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(G.bn[p].a)
l=x.a.c
k=y.N
m=E.mml(j,j,l.gl3(),r,new A.kvP(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(G.bX[p].a)
return F.bg(I.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.mml(j,j,x.a.c.gl2(),l,new A.kvQ(t,q),n,j,t.d,k),j)],y.p),I.au,C.x,I.L,16,24,j)},
$S:z+5}
A.kvN.prototype={
$1(d){return this.b.$1(new A.kvg(this.a,d))},
$S:z+26}
A.kvg.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kvO.prototype={
$1(d){return this.b.$1(new A.kvI(this.a,d))},
$S:z+41}
A.kvI.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kvP.prototype={
$1(d){return this.b.$1(new A.kvH(this.a,d))},
$S:19}
A.kvH.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kvQ.prototype={
$1(d){return this.b.$1(new A.kvG(this.a,d))},
$S:19}
A.kvG.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.kxg.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.aqU(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.kx2(w,d)),E.yB(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.kwG(this.a,w,d))],y.p)},
$S:222}
A.kx2.prototype={
$0(){A.mXT(this.a)
this.b.$0()},
$S:0}
A.kwG.prototype={
$0(){var x=this.b.a.c
new A.kwC(this.a).$1(x.c)
x.X()
this.c.$0()},
$S:0}
A.kwC.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.ljq.prototype={
$2(d,e){var x=null
return F.a5(new B.t(new B.E(0,1/0,e.d,1/0),B.R(this.a,x,x),x),C.n,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+28}
A.lqE.prototype={
$1(d){var x=null
return F.a5(this.a.$1(d),C.n,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+29}
A.lr2.prototype={
$1(d){return this.a.aU(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lqF.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.lqy(d,u.e))
if(r==null)r=C.aE
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a5(u.c.$1(d),C.n,t,C.u,t,t,t,t,t,t,!1,C.y)
w=B.a([],y.p)
v=J.cM(r)
if(v.gag(r)>1)C.d.D(w,v.rg(r,v.gag(r)-1))
w.push(E.aqU(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.lqz(d)))
if(v.gfa(r))w.push(v.gb8(r))
return E.bxV(w,x,s)},
$S:z+1}
A.lqy.prototype={
$1(d){B.aD(this.a,!1).aU(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lqz.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.kPr.prototype={
$0(){return new H.a6(new A.kP8(this.a,this.b,this.c),null)},
$S:z+6}
A.kP8.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=e.b,m=n>=760,l=y.p,k=B.a([],l),j=this.a,i=this.b
if(m)k.push(F.C(B.a([F.Q(j,1),new B.u(280,o,A.mYf(i),o)],l),C.h,o,C.b,C.j,32,o,o))
else C.d.D(k,B.a([j,A.mYf(i)],l))
switch(this.c.a){case 0:n=i.c
n.toString
n=E.cC(n)
x=(n==null?$.cA():n).b
n=i.a.c
w=n.jc(n.Q)
n=i.a.c
v=n.b.e
u=B3.vT(n)
n=i.c
n.toString
n=B.U(n,C.A)
n=n==null?o:n.gT()
t=(n==null?C.w:n).a7(1)
n=i.a.c.b.b
j=new D.e(n).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(n).gnq()
r=E.mJZ(o,j,o,u.b,o,new D.e(n).pO(w,v),160*C.i.H(t,1,1.6),u.a,s)
s=i.a.c.b.b
q=B.i(B.a([B.d(new D.e(s).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),o,o,o,o,o,o,o,o,o,x.w,o,o,o,o,o),B.d(new D.e(s).b4(v),o,o,o,o,o,o,o,o,o,x.d,o,o,o,o,o),B.d(new D.e(i.a.c.b.b).ps(w,v),o,o,o,o,o,o,o,o,o,x.f,o,o,o,o,o)],l),C.v,o,C.b,C.j,4,C.c)
s=B.a([],l)
if(t>1.4)C.d.D(s,B.a([B.R(r,o,o),q],l))
else s.push(F.C(B.a([r,F.Q(q,1)],l),C.h,o,C.b,C.j,24,o,o))
if(w>0)s.push(A.nHl(i,i.a.c.Q))
n=A.kL4(i)
s.push(E.yB(!1,B.d(new D.e(i.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),W.e3,!1,o,n))
s=B.i(s,C.k,o,C.b,C.j,12,C.c)
i=A.nGF(i,m)
n=m?F.C(B.a([F.Q(s,2),F.Q(i,3)],l),C.v,o,C.b,C.j,24,o,o):B.i(B.a([s,i],l),C.k,o,C.b,C.j,24,C.c)
break
case 1:n=m?(n-24)/2:o
p=A.nDn(i)
if(n==null){n=B.a([new Z.id(A.mWD(i),150,8,o),A.mWi(i)],l)
if(p!=null)n.push(p)
n.push(A.mW1(i,220))}else{j=B.aM(A.mWD(i),y.l)
if(p!=null)j.push(p)
n=B.a([new Z.id(j,150,8,o),new Z.id(B.a([A.mWi(i),A.mW1(i,Math.max(220,n*7/12-42))],l),300,24,o)],l)}n=B.i(n,C.k,o,C.b,C.j,24,C.c)
break
default:n=o}k.push(n)
return B.i(k,C.k,o,C.b,C.j,24,C.c)},
$S:16}
A.kKj.prototype={
$0(){return this.a.a.c.k9(-1)},
$S:0}
A.kKk.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.cC(p)
x=(p==null?$.cA():p).b.r
p=this.b
w=B.b9(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.U(d,C.A)
u=u==null?r:u.gT()
t=B5.jU(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).pw(q.Q,!0)
return B.d(t<=e.b?p:C.z.k7(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:99}
A.kJS.prototype={
$0(){return this.a.a.c.k9(1)},
$S:0}
A.kJF.prototype={
$1(d){var x=this.a.a.c
x.cx.a1(0,this.b,d)
x.X()
return null},
$S:118}
A.kJE.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:88}
A.kPy.prototype={
$1(d){return new D.e(this.a.a.c.b.b).b4(C.i.a4(d*60))},
$S:4}
A.kLd.prototype={
$0(){return A.kKq(this.a)},
$S:8}
A.kL0.prototype={
$1(d){return new A.aNx(this.a.a.c,this.b)},
$S:z+31}
A.kL_.prototype={
$1(d){var x=null
return B.a([E.yB(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),W.e3,!1,x,new A.kKB(this.a,d))],y.p)},
$S:223}
A.kKB.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.oW(x.gcn())
if(x===!0)this.b.$1(!0)},
$S:0}
A.kLn.prototype={
$0(){return A.kOv(this.a)},
$S:8}
A.kOW.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bxV(B.a([E.aqU(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.kOO(d)),E.yB(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.kOP(d))],y.p),x,v)},
$S:z+1}
A.kOO.prototype={
$0(){B.aD(this.a,!1).aU(!1)
return null},
$S:0}
A.kOP.prototype={
$0(){B.aD(this.a,!1).aU(!0)
return null},
$S:0}
A.kJf.prototype={
$0(){return this.bgX()},
bgX(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:p={}
o=v.a
p.a=o
u=v.b
t=u.c
t.toString
s=v.c
r=v.r
x=2
return B.ae(A.lqa(new A.kJ6(p,u,r),new A.kJ7(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.kJ7.prototype={
$1(d){var x=this,w=x.f
return new A.aON(x.b,x.c,x.d,x.e,new A.kIY(x.a,w),null,w.l("aON<0>"))},
$S(){return this.f.l("aON<0>(c)")}}
A.kIY.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.kJ6.prototype={
$1(d){var x=null
return B.a([E.yB(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.kIZ(this.a,d))],y.p)},
$S(){return this.c.l("Y<b>(~([0?]))")}}
A.kIZ.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.kNj.prototype={
$1(d){var x=this.a
new A.kLM(x,d).$0()
x.X()
return null},
$S:z+32}
A.kLM.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kNk.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).x9(d)},
$S:4}
A.kNl.prototype={
$1(d){var x=this.a
new A.kLL(x,d).$0()
x.X()
return null},
$S:9}
A.kLL.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.kNm.prototype={
$1(d){return d.c},
$S:z+33}
A.kNn.prototype={
$1(d){var x=this.a
new A.kLK(x,d).$0()
x.X()
return null},
$S:z+34}
A.kLK.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kNo.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:276}
A.kNp.prototype={
$1(d){var x=this.a
new A.kLJ(x,d).$0()
x.X()
return null},
$S:3}
A.kLJ.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kNq.prototype={
$1(d){var x=this.a
new A.kLH(x,d).$0()
x.X()
return null},
$S:9}
A.kLH.prototype={
$0(){return this.a.e=C.i.a4(this.b*60)},
$S:0}
A.kNr.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.C(B.a([F.Q(B.i(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.Q(B.i(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a4(u,C.af,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.i(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:44}
A.j6s.prototype={
$1(d){var x=this.a
x.n(new A.j6l(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.j6l.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.igb.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gcn(),p=q.f?q.jB(r):C.dI,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.rk(q.a,q.b),m=B.T(2020,1,1,0,0,0,0),l=B.T(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.mJU($.dz(),p.v(0,"start"),m,o,l,q.gq1(),n),E.X1(B.a([new A.bNz(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.ig6(t),u)],k),u)],k)
x=p.v(0,"end")
if(x!=null)k.push(A.mJW(x))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.C)
for(m=y.Y,w=0;w<3;++w){v=G.bn[w]
n.push(new E.xG(v.a,new B.O(D.b_(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.ff8(n,o,new A.ig7(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.a2u(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,u,s,u,5,2,!1,new A.ifL(t),u,u,u,u,u))
return B.i(k,C.k,u,C.b,C.f,16,C.c)},
$S:85}
A.ig6.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.ifk(x,d).$0()
w.X()
return null},
$S:2}
A.ifk.prototype={
$0(){return this.a.gcn().c=this.b},
$S:0}
A.ig7.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.ifH(x,d).$0()
w.X()
return null},
$S:1}
A.ifH.prototype={
$0(){return this.a.gcn().d=this.b},
$S:0}
A.ifL.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.ifG(x,d).$0()
w.X()
return null},
$S:1}
A.ifG.prototype={
$0(){return this.a.gcn().e=this.b},
$S:0}
A.l3I.prototype={
$0(){return new H.a6(new A.l32(this.a),null)},
$S:z+6}
A.l32.prototype={
$2(b6,b7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2=null,b3="\u060c ",b4=" \xb7 ",b5=B.U(b6,C.A)
b5=b5==null?b2:b5.gT()
x=(b5==null?C.w:b5).a7(1)
w=b7.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===G.ao?b3:b4
b5=this.a
t=b5.a.c.go1()
s=new D.e(b5.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=y.p
q=B.a([],r)
if(t.length===0)q.push(E.vy(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.nIM(b5,t[o]))
p=b5.a.c.b.b
m=B.d(new D.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
p=n===0?b2:new D.e(p).oo(new B.aV(t,new A.l1A(),B.aO(t).l("aV<1>")).gag(0),t.length)
p=p==null?b2:B.d(p,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
q.push(E.vy(!0,!1,M.f6s,1,b2,new A.l1B(b5),!1,b2,b2,b2,p,m,b2,b2,b2))
l=new A.TO(s,q,AU.jD)
k=b5.a.c.goq()
q=new D.e(b5.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
s=B.a([],r)
if(k.length===0)s.push(E.vy(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=H.a0(k,0,y._),n=J.P(p.a),p=p.b,m=new H.a1(n,p),j=y.w,i=y.O;m.B();){h=m.c
h=h>=0?new B.w(p+h,n.gF()):B.M(B.X())
g=h.b
f=g.a
e=f[4]
d=b5.a.c.b.b
a0=D.b_(f[3],d)
d=new D.e(d).o0(g)
a1=b5.c
a1.toString
a1=B.a4(a1,C.A,j)
a1=a1==null?b2:a1.w
a1=a1==null?b2:a1.gT()
if((a1==null?C.w:a1).a7(1)>=1.5)a1="\n"
else a1=b5.a.c.b.b===G.ao?b3:b4
s.push(new E.JD(new B.O(a0,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.O(d+a1+b5.a.c.ci(f[4]),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.KH(new A.be2(e,b2),new H.ax("today-blocks-lead-"+h.a,i)),b2,b2,b2,b2,!1,b2,!1,!0,2,b2,b2,b2))}s.push(E.vy(!0,!1,M.f6A,1,b2,new A.l1C(b5),!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
a2=new A.TO(q,s,A1.oy)
a3=b5.a.c.gn6()
s=new D.e(b5.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(a3.length===0)q.push(E.vy(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=a3.length,o=0;o<a3.length;a3.length===p||(0,B.H)(a3),++o){a4=a3[o]
n=b5.a.c.b.b
m=D.b_(a4.b,n)
n=new D.e(n).gcw()[B.b8(a4.f)-1]
h=b5.c
h.toString
h=B.a4(h,C.A,j)
h=h==null?b2:h.w
h=h==null?b2:h.gT()
if((h==null?C.w:h).a7(1)>=1.5)h="\n"
else h=b5.a.c.b.b===G.ao?b3:b4
q.push(new E.JD(new B.O(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.O(n+h+b5.a.c.ci(a4.d),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.KH(Aj.Br,new H.ax("today-later-lead-"+a4.a,i)),b2,b2,b2,new A.l1E(b5,a4),!1,b2,!1,!0,2,b2,b2,b2))}a5=new A.TO(s,q,A1.oz)
s=new D.e(b5.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
q=B.a([],r)
for(o=0;o<5;++o){a6=G.bX[o]
p=a6.a
n=b5.a.c
m=n.b.b
j=a6.b
h=D.b_(j,m)
m=D.b_(j,m)
a7=n.jA(p)
A:{if(a7!=null){n=b5.a.c.b.b
n=D.b_(a7.b,n)
break A}n=new D.e(b5.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}q.push(new E.JD(new B.O(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.O(n,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.a2(!0,new E.WY(2,h,36,b2,new H.ax("today-team-lead-"+p,i)),b2),b2,b2,b2,b2,!1,b2,!1,!0,1,b2,b2,b2))}a8=new A.TO(s,q,A1.nY)
s=b5.a.c.jG(G.ja)
a9=P.lz(new A.l1F(b5,u),b5.a.c.a.e.$0(),s,y.k)
s=new A.l38()
b0=new H.cp(A.nJ5(b5),b5.w)
b1=new H.cp(A.nJo(b5),b5.y)
q=b5.a.c.b.b
p=$.dz()
n=new D.e(q).gcw()[B.b8(p)-1]
m=q===G.ao?b3:b4
p=new D.e(q).hP(p)
q=b5.c
q.toString
q=E.cC(q)
if(q==null)q=$.cA()
q=B.d((n+m+p).toUpperCase(),b2,b2,b2,b2,b2,b2,b2,b2,b2,q.b.w,b2,b2,b2,b2,b2)
p=new D.e(b5.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
m=b5.c
m.toString
m=E.cC(m)
q=B.a([B.i(B.a([q,B.J(b2,b2,b2,B.d(p,b2,b2,b2,b2,b2,b2,b2,b2,b2,(m==null?$.cA():m).b.b,b2,b2,b2,b2,b2),!1,b2,b2,b2,b2,b2,!1,b2,!1,b2,b2,!0,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,C.o,b2)],r),C.v,b2,C.b,C.j,4,C.c)],r)
if(v)C.d.D(q,B.a([X.lA(b2,B.a([new X.fo(b2,b2,B.a([b0,C.an,b1],r))],y.T),A0.nF,T.dz,T.fC),A.nIr(b5,l,a8,t.length!==0),F.C(B.a([F.Q(s.$1(B.a([a2,a5],r)),1),F.Q(a9,1)],r),C.v,b2,C.b,C.j,24,b2,b2)],r))
else C.d.D(q,B.a([b0,b1,B.jO(l,b5.x,b2,b2),a2,a8,a9,a5],r))
return s.$1(q)},
$S:10}
A.l1A.prototype={
$1(d){return d.y},
$S:z+2}
A.l1B.prototype={
$0(){return this.a.bJ(G.dg)},
$S:0}
A.l1C.prototype={
$0(){return this.a.bJ(G.fz)},
$S:0}
A.l1E.prototype={
$0(){return this.a.dE(this.b)},
$S:0}
A.l1F.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new D.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fd(j.a.c.z.a[0]))h.push(E.vy(!0,!1,k,1,k,k,!1,k,k,k,k,B.d(new D.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k,k))
for(x=H.a0(j.a.c.z.a[0],0,y.b0),w=J.P(x.a),x=x.b,v=new H.a1(w,x),u=this.b,t=e.b,s=y.O;v.B();){r=v.c
r=r>=0?new B.w(x+r,w.gF()):B.M(B.X())
q=r.b
p=q.a
switch(p[1].a){case 0:o=A2.cM
break
case 1:o=AQ.lc
break
case 2:o=Ak.ys
break
case 3:o=Bb.jS
break
default:o=k}n=j.a.c
n=new D.e(n.b.b).lv(q,n.d6(p[3]))
m=j.a.c.b.b
l=D.b_(p[4],m)
p=p[0]
t.toString
p=new D.e(m).pp(p,t)
h.push(new E.JD(new B.O(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,new B.O(l+u+B.kp(p," "," "),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new A.KH(new B.bZ(o,k,k,k,k,k,k,k,k,k,k,k,k,k),new H.ax("today-feed-lead-"+r.a,s)),k,k,k,k,!1,k,!1,!0,3,k,k,k))}return new A.TO(i,h,Bf.rf)},
$S:z+35}
A.l38.prototype={
$1(d){return B.i(d,C.k,null,C.b,C.j,24,C.c)},
$S:71}
A.kWs.prototype={
$3$level(d,e,f){var x=f?T.fC:T.mR
return X.lA(null,B.a([new X.fo(null,null,B.a([d,C.an,e],y.p))],y.T),A0.nF,T.dz,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:196}
A.kY7.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.kYE.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.cfH(new A.kZd(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.or(u)
t.z=s.giV()
t.X()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.kZd.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a,l=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),k=o.b,j=B.a([E.aqU(B.d(new D.e(k.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,new A.kZ2(d))],y.p),i=k.a.c.b.b,h=new D.e(i).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
i=B.d(new D.e(i).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
x=o.c
w=C.i.H(x,1,1.6)
x=x>1.4?3:5
v=B.a([],y.c)
for(u=o.d,t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.H)(u),++r){q=u[r]
p=k.a.c
v.push(new S.bY(D.b_(q.b,p.b.b),n,n,n,n,B.a([p.ci(q.d)],s),n,!0,q.a))}return E.bxV(j,B.J(n,n,n,new A.czS(v,new A.kZ3(d),h,i,!0,52*w*x,n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),l)},
$S:z+1}
A.kZ2.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.kZ3.prototype={
$1(d){var x=B.fC(d.x)
B.aD(this.a,!1).aU(x)
return null},
$S:z+36}
A.kXO.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ad:d.e3(s.a)
x=new D.e(t).oH(s)
u=new D.e(u.a.c.b.b).ph(x)
t=w.e
t=w.d?t.cx:t.ch
return new B.hV(B.J(v,v,v,AI.cO(C.F,B.d(x,L.jE,v,v,v,v,v,v,v,v,w.c.b.wO(t,Am.a5,44,1.1),v,C.T,v,v,v),Aw.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.kY8.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=D.b_(x.c.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,L.jC,w,w,w,w,w,w,w,w,x.d.d.u(e),w,w,w,w,w)},
$S:316}
A.kY9.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.kYa.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.yB(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Ao.F3,!1,Ae.hQ,s.goV())
s=u.b.length===0
x=s?t:u.c
w=E.jt(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.F_,!1,Ae.i8,x)
if(u.d)v=Ad.up(q,t,t,8,w,4)
else{s=s?t:u.c
v=E.yB(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.EZ,!1,t,s)}s=e.d<1/0?C.a9:C.S
return B.i(B.a([new F.au(1,s,u.e,t),v],y.p),C.k,t,C.cO,C.f,12,C.c)},
$S:16}
A.l_O.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Open tasks",l="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",k="Offene Aufgaben",j="Hours this week",i="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",h="Stunden diese Woche",g=B.U(d,C.A)
g=g==null?n:g.gT()
x=(g==null?C.w:g).a7(1)
w=e.b/x
g=this.a
v=g.a.c
u=new D.e(v.b.b).dI(v.gj9().length)
t=new D.e(g.a.c.b.b).b4(this.b)
v=g.a.c.b.b
s=B.d(new D.e(v).j(m,l,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=B.d(u,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
q=A.mK0(A3.uB,Ai.zT,s,new A.l_A(g),new D.e(v).j(m,l,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",k)+", "+u,r)
r=B.d(new D.e(v).j(j,i,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",h),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
s=B.d(t,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
p=A.mK0(A4.qF,Ai.zV,r,new A.l_B(g),new D.e(v).j(j,i,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",h)+", "+t,s)
o=new A.dpI(new D.e(v),this.c,w<260,n)
v=y.p
s=B.a([],v)
if(x>=1.5&&w<300)s.push(B.i(B.a([q,p],v),C.k,n,C.b,C.j,4,C.c))
else s.push(new AD.e4(F.C(B.a([F.Q(q,1),F.Q(p,1)],v),C.k,n,C.b,C.j,4,n,n),n))
if(e.d<1/0)s.push(F.Q(o,1))
else s.push(new B.u(n,136*C.i.H(x,1,1.5),o,n))
return B.i(s,C.k,n,C.b,C.j,12,C.c)},
$S:16}
A.l_A.prototype={
$0(){return this.a.bJ(G.dg)},
$S:0}
A.l_B.prototype={
$0(){return this.a.bJ(G.fz)},
$S:0}
A.kWJ.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.kWX.prototype={
$2(d,e){var x=null
return B.a9(x,x,!1,x,new A.c7T(e,d,x),A9.x6,!1)},
$S:490}
A.jcH.prototype={
$1(d){return d.a===this.a.c},
$S:111}
A.iJC.prototype={
$2(d,e){return d>e?d:e},
$S:37}
A.i1Y.prototype={
$2(d,e){var x,w=this,v=null,u=w.b,t=Ac.dY(u.go,-1,C.K,1),s=w.a.c
if(s<=0)s=Be.or
else{x=e.d
x=new B.h2(C.nm,v,C.at,new B.u(14,C.i.H(x*s,14,x),B.i(B.a([F.Q(new B.az(w.c,!0,v,v),1),new B.u(v,3,new B.az(w.d,!0,v,v),v)],y.p),C.k,v,C.b,C.j,0,C.c),v),v)
s=x}return new B.ac(new B.aj(u.d,v,t,C.nm,v,v,v,C.V),C.R,new B.a7(At.bj,v,v,s,v),v)},
$S:237}
A.lfw.prototype={
$1(d){return new E.a2w(d,null)},
$S:z+38}
A.lfg.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bxV(B.a([E.aqU(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lep(d)),E.jt(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.leq(d)),E.yB(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ler(d))],y.p),u,v)},
$S:z+1}
A.lep.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.leq.prototype={
$0(){B.aD(this.a,!1).aU(!1)
return null},
$S:0}
A.ler.prototype={
$0(){B.aD(this.a,!1).aU(!0)
return null},
$S:0}
A.lgb.prototype={
$0(){return this.a.bJ(this.b)},
$S:0}
A.ldZ.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Add entry",g="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",f="\u8a18\u9332\u3092\u8ffd\u52a0",e="Eintrag hinzuf\xfcgen",d="maya",a0="Fieldwork Studio",a1=this.a,a2=a1.a.c
if(!a2.f){x=B.b2(A5.ay0,i,i,i,i,i,i,i,i,i,i,i,i,i)
a2=a2.b.b
w=B.d(new D.e(a2).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return A.aqZ(E.bye(E.yB(!1,B.d(new D.e(a2).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i,new A.ld5(a1)),x,i,K.dwB,w),i,!1,1040,!0,i)}a2=B.a([],y.D)
for(x=H.a0(B.a([new B.w(a1.w,O.aH),new B.w(a1.x,O.bs),new B.w(a1.y,O.bs),new B.w(a1.z,O.aH)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new H.a1(w,x);v.B();){u=v.c
u=u>=0?new B.w(x+u,w.gF()):B.M(B.X())
t=u.a
s=u.b
u=a1.a.c.b.b
a2.push(new E.a2y(s.a,new D.e(u).gku()[t].a,new B.O(new D.e(u).gku()[t].b,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),s.b))}x=a1.a.c
w=x.CW
v=B.a([],y.e)
for(r=0;r<4;++r){u=G.bN[r].a
q=An.qT[u]
p=new D.e(a1.a.c.b.b)
v.push(new E.X_(new B.bZ(q,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.O([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)))}u=a1.a.c
q=u.r
p=u.as
o=u.b.b
n=new D.e(o).j(h,g,f,e)
m=new D.e(o).j(h,g,f,e)
n=E.X5(E.zG(!0,W.e3,i,A.kL4(a1),m,i),n)
m=A.kL4(a1)
m=E.yB(!1,B.d(new D.e(o).j(h,g,f,e),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),W.e3,!1,i,m)
u=u.d6(d)
o=B.d(a1.a.c.d6(d),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
l=a1.a.c
k=l.b.b
j=B.d(new D.e(k).j(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
o=E.X1(B.a([E.vy(!0,!1,new B.a2(!0,new E.WY(2,u,36,i,i),i),1,i,new A.ld6(a1),!1,new D.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")+", "+l.d6(d),!1,i,j,o,i,i,i)],y.p),i)
switch(a1.a.c.r.a){case 0:u=A.nJE(a1)
break
case 1:u=A.nGl(a1)
break
case 2:u=A.nHb(a1)
break
case 3:u=A.nH_(a1)
break
default:u=i}return E.mKg(new E.aZI(v,q.a,new A.ld7(a1),u,i,!1,M.f8Y,n,m,o,p==null,i),x.gq3(),w,a2)},
$S:144}
A.ld5.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fm(G.bm)
return null},
$S:0}
A.ld7.prototype={
$1(d){return this.a.bJ(G.bN[d])},
$S:2}
A.ld6.prototype={
$0(){return this.a.bJ(G.qZ)},
$S:0}
A.k9k.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfZ().b,u=new A.k9l(w),t=new A.k9m(v),s=t.$1(C.ae),r=t.$1(C.H),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.H
break}return E.mJO(q,new A.k9h(w,v),r,!1,x,new B.lu(v.b.b,x,x),x,new A.k9i(u),new A.k9j(u),L.io,s,"Stint")},
$S:z+39}
A.k9l.prototype={
$1(d){var x=this.a
return new A.cah(x.gfZ(),x.e)},
$S:7}
A.k9m.prototype={
$1(d){var x=this.a,w=E.nca(x.r,x.f,d)
if(x.c){x=w.b
return E.Dl(w.ax,w.fx,w.R8,w.w,w.p1,w.y2,w.as,w.p3,w.b7,w.p4,w.c8,w.bQ,w.a,w.y1,w.x2,Bl.hA,w.go,w.ah,w.x1,w.cz,w.to,w.Q,w.r,w.y,w.ch,w.U,w.dx,w.f,w.k1,w.fr,w.c0,w.xr,w.cy,w.at,w.z,w.c_,w.fy,w.J,w.be,w.az,w.c1,w.e,w.k4,w.cC,w.bE,w.aG,w.cd,w.bj,w.cx,w.d,w.cr,w.rx,w.k3,w.RG,w.ba,w.ry,w.b3,w.aZ,w.bl,w.cv,w.p2,w.k2,w.x,w.ay,w.CW,x,w.ak,w.id,w.db,w.W,w.ok,w.aw,w.dy,w.bK)}return w},
$S:z+40}
A.k9i.prototype={
$1(d){return B.a([A.mtR(this.a)],y.R)},
$S:145}
A.k9j.prototype={
$1(d){return A.mtR(this.a)},
$S:93}
A.k9h.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a4(d,t,y.w).w,q=s.d
if(q==null){q=B.U(d,C.A)
q=q==null?t:q.gT()
if(q==null)q=C.w}else q=new B.c9(q)
q=r.pa(!0,q)
r=this.a
x=B.ay(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a1(0,new B.cI(C.cZ,!u,!1,!1,u,C.aO),new A.k9f(r))}e.toString
return new P.hr(s,B.hq(Bk.FA(new AP.hu(x,e,t),new A.k9g(r)),q),t)},
$S:z+27}
A.k9g.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.ig()},
$S:0}
A.k9f.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hC()},
$S:0}
A.lrq.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127};(function installTearOffs(){var x=a._instance_0u
x(A.bQo.prototype,"gik","cj",4)
var w
x(w=A.bj8.prototype,"giq","hC",3)
x(w,"giz","eK",4)
x(w,"glm","ig",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.j,[A.cA4,A.cAy,A.czS,A.czX,A.bNz,A.biE,A.KH,A.be2,A.bW0,A.TO,A.dpI,A.dcd,A.dVJ])
x(B.db,[A.fdQ,A.i8U,A.i8V,A.icp,A.icq,A.i9o,A.i9p,A.icr,A.ics,A.ict,A.icv,A.icw,A.icx,A.hOO,A.hOx,A.hOk,A.hOl,A.jFe,A.kEY,A.kEX,A.kEt,A.kDe,A.kDd,A.kDb,A.kDc,A.kAa,A.kBM,A.kAC,A.kBN,A.kBO,A.kAz,A.kBP,A.kAy,A.kBR,A.kAx,A.ktD,A.kt3,A.kzG,A.kxh,A.kvN,A.kvO,A.kvP,A.kvQ,A.kxg,A.kwC,A.lqE,A.lr2,A.lqF,A.lqy,A.kJF,A.kJE,A.kPy,A.kL0,A.kL_,A.kOW,A.kJ7,A.kIY,A.kJ6,A.kNj,A.kNk,A.kNl,A.kNm,A.kNn,A.kNo,A.kNp,A.kNq,A.j6s,A.ig6,A.ig7,A.ifL,A.l1A,A.l38,A.kWs,A.kY7,A.kZd,A.kZ3,A.kXO,A.kY8,A.jcH,A.lfw,A.lfg,A.ld7,A.k9l,A.k9m,A.k9i,A.k9j,A.lrq])
x(B.dR,[A.ffs,A.icu,A.hOI,A.hOt,A.hOd,A.hOb,A.hOc,A.kyU,A.kAB,A.kBS,A.ku5,A.ku6,A.ktX,A.ku7,A.kt4,A.ksV,A.kt5,A.kt6,A.kzY,A.kzO,A.kzm,A.kzH,A.kyD,A.kvg,A.kvI,A.kvH,A.kvG,A.kx2,A.kwG,A.lqz,A.kPr,A.kKj,A.kJS,A.kLd,A.kKB,A.kLn,A.kOO,A.kOP,A.kJf,A.kIZ,A.kLM,A.kLL,A.kLK,A.kLJ,A.kLH,A.j6l,A.ifk,A.ifH,A.ifG,A.l3I,A.l1B,A.l1C,A.l1E,A.kYE,A.kZ2,A.l_A,A.l_B,A.kWJ,A.lep,A.leq,A.ler,A.lgb,A.ld5,A.ld6,A.k9g,A.k9f])
w(A.aZH,B.aG)
x(B.hL,[A.dgU,A.c7T])
x(B.k,[A.bQ8,A.aON,A.aNx,A.bHH,A.cah])
x(B.m,[A.bQo,A.bYP,A.bQD,A.bj8,A.dVF])
x(B.dX,[A.i8m,A.i8n,A.idG,A.id5,A.icA,A.icy,A.hOB,A.kEg,A.kE3,A.kD9,A.kCQ,A.kBT,A.kAw,A.ktM,A.ktI,A.kuv,A.kuP,A.kx1,A.kwB,A.ljq,A.kP8,A.kKk,A.kNr,A.igb,A.l32,A.l1F,A.kY9,A.kYa,A.l_O,A.kWX,A.iJC,A.i1Y,A.ldZ,A.k9k,A.k9h])})()
B.cy(b.typeUniverse,JSON.parse('{"cA4":{"j":[],"b":[]},"cAy":{"j":[],"b":[]},"czS":{"j":[],"b":[]},"aZH":{"aG":[],"aN":[],"b":[]},"czX":{"j":[],"b":[]},"dgU":{"Z":[]},"bQ8":{"k":[],"b":[]},"biE":{"j":[],"b":[]},"aON":{"k":[],"b":[]},"aNx":{"k":[],"b":[]},"bQD":{"m":["aNx"]},"TO":{"j":[],"b":[]},"bj8":{"m":["cah"]},"bHH":{"k":[],"b":[]},"cah":{"k":[],"b":[]},"bQo":{"m":["bQ8"]},"bNz":{"j":[],"b":[]},"bYP":{"m":["aON<1>"]},"KH":{"j":[],"b":[]},"be2":{"j":[],"b":[]},"bW0":{"j":[],"b":[]},"c7T":{"Z":[]},"dpI":{"j":[],"b":[]},"dcd":{"j":[],"b":[]},"dVJ":{"j":[],"b":[]},"dVF":{"m":["bHH"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eR"),k:x("aX"),I:x("e3"),V:x("o<cd>"),Z:x("o<f>"),i:x("o<JB>"),e:x("o<X_>"),u:x("o<qX<ep>>"),x:x("o<qX<tR>>"),o:x("o<qX<vW>>"),C:x("o<xG<l>>"),F:x("o<xG<en>>"),G:x("o<xG<eo>>"),g:x("o<X4>"),D:x("o<a2y>"),v:x("o<el>"),c:x("o<bY>"),r:x("o<cW>"),P:x("o<ey>"),U:x("o<+(dP<m<k>>,jw)>"),R:x("o<d5<@>>"),s:x("o<l>"),T:x("o<fo>"),p:x("o<b>"),n:x("o<r>"),L:x("o<b7?>"),J:x("qX<ep>"),Q:x("qX<tR>"),a:x("qX<vW>"),Y:x("xG<l>"),q:x("xG<en>"),d:x("xG<eo>"),f:x("ak<fh>"),z:x("ak<m<k>>"),K:x("ak<bQD>"),t:x("ak<bj8>"),w:x("eU"),W:x("ep"),E:x("cW"),j:x("eN"),b:x("+(dP<m<k>>,jw)"),b0:x("+at,kind,minutes,person,subject(aX,p8,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),cl:x("fZ"),aa:x("ek"),N:x("l"),B:x("en"),A:x("eo"),m:x("tR"),aG:x("vW"),aF:x("lP<l>"),O:x("ax<l>"),cb:x("ax<l?>"),l:x("b"),aP:x("aK<aC?>"),y:x("z"),bk:x("r"),S:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){M.dwt=new E.aZM(null,56,12,null)
M.dwN=new E.JF(null,!0,null,null,null,null,C.G,null,!0,null)
M.f6s=new A.KH(A3.uB,AV.q7)
M.f6A=new A.KH(A4.qF,null)
M.f6D=new A.bW0(!0,8,AR.l3)
M.f8Y=new A.dVJ(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"ojK","nhn",()=>{var w,v,u,t,s=B.a([],B.L("o<oF>"))
for(w=$.mzC(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(P.x0(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["V5ZEHw1/amnOqKXDEX/66xINfCk="]=a.current})($__dart_deferred_initializers__);