((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A3,A4,Aj,Ak,Al,Am,H,An,Ao,U,Ap,Aq,Ar,A5,As,At,A6,Au,Av,V,Aw,A7,W,Ax,A8,A9,Ay,A={
n8d(d,e,f,g,h,i){return new A.cFt(f,i,d,g,h,e)},
cFt:function cFt(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
fnd:function fnd(d,e,f){this.a=d
this.b=e
this.c=f},
cFX:function cFX(d,e,f,g){var _=this
_.d=d
_.r=e
_.w=f
_.a=g},
foR:function foR(d,e){this.a=d
this.b=e},
cFg:function cFg(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.a=j},
b1T:function b1T(d,e,f){this.f=d
this.b=e
this.a=f},
n88(d){return new A.cFl(d,null)},
cFl:function cFl(d,e){this.d=d
this.a=e},
do4:function do4(d,e){this.b=d
this.a=e},
nln(d){var x,w,v,u,t=R.wD(d.a.c).a,s=t[3],r=t[1],q=t[0],p=t[2]
t=d.a.c.b.b
x=new D.e(t).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
t=new D.e(t).aZ(s)
w=new D.e(d.a.c.b.b).mz(s)
v=r===0
u=v?null:new D.e(d.a.c.b.b).aZ(Math.abs(r))
v=v?null:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche")
w=A.mL9(u,r>0,v,x,t,w)
t=d.a.c.b.b
x=new D.e(t).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
t=new D.e(t).aZ(q)
v=new D.e(d.a.c.b.b).mz(q)
return B.a([w,A.mL9(null,!0,new D.e(d.a.c.b.b).q4(p),x,t,v)],y.g)},
o2P(d){var x,w,v,u=d.a.c.glu().length
A:{if(0===u){x=null
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pz(x.gpN(),u)
x=A.mL9(null,!0,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,x,null)
break A}return x},
nl1(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=R.wB(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).gkY()
r=E.n8c(t.b,60,0,t.a,p,R.wC(s),r,t.c)
return B.h(B.a([E.asY(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),E.fmu(r)],y.p),C.k,x,C.b,C.j,0,C.c)},
nkL(d,e){var x,w,v,u,t,s=null,r="Estimate and actual time",q="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",p="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",o="Gesch\xe4tzte und tats\xe4chliche Zeit",n=d.a.c.b.b,m=new D.e(n).j(r,q,p,o)
n=new D.e(n).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.cG(x)
n=B.d(n,s,s,s,s,s,s,s,s,s,(x==null?$.cE():x).b.f,s,s,s,s,s)
x=d.a.c
w=new D.e(x.b.b).j(r,q,p,o)
x=R.wz(x)
v=d.a.c
u=new D.e(v.b.b).gkY()
v=R.wA(v)
t=y.p
u=B.h(B.a([n,E.n8j(new D.e(d.a.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.jW3(d),e,w,v,x,u)],t),C.k,s,C.b,C.j,12,C.c)
return B.h(B.a([E.asY(B.d(m,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),s),E.fmu(u)],t),C.k,s,C.b,C.j,0,C.c)},
o5W(d){var x=null
return B0.w3(B.J(x,x,x,B.u0(C.n,x,d.f,C.e0,B.uY(),new A.kZ9(d),x,x,C.jb,!1,x,C.jr),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kYM(d),y.H)},
o5o(d){return new A.kSz(d)},
nmF(d){var x
d.e.fN(I.dt)
x=d.a.c
new A.kTW().$1(x.c)
x.W()},
o5H(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.c,i=k.gjx(),h=J.hf(d.a.c.z.a[3])&&j.gno()
k=d.a.c
x=k.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b1F(B.a([E.XW(E.A7(!1,B.b2(AY.pU,l,l,l,l,l,l,l,l,l,l,l,l,l),l,k.ge_(),x,l),x),d.giM()],v),l,w)
w=d.a.c.b.b
w=B.a([E.n8k(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.kVM(d),new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aJ(new A.kVN(d,j),l)],v)
if(j.gj6()>0){k=B.a([],v)
x=j.a
if(x!==L.fo)k.push(E.n83(B.d(new D.e(d.a.c.b.b).tU(x),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),new A.kVO(d),!0))
for(x=j.d,x=x.gaO(x);x.B();){v=x.gF()
k.push(new E.asT(new B.N(d.a.c.ca(v),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),!0,new A.kVP(d,v),l))}for(x=j.e,x=x.gaO(x);x.B();){v=x.gF()
k.push(new E.asT(new B.N(d.a.c.d0(v),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),!0,new A.kVQ(d,v),l))}w.push(Ag.i4(k,I.au,8,8))}if(d.a.c.e)w.push(A.o4l(d))
k=B.b2(h?Aq.yY:U.Fr,l,l,l,l,l,l,l,l,l,l,l,l,l)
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
if(h){p=A.o5o(d)
x.toString
p=E.jG(B.d(new D.e(r.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,!1,l,p)
r=p}else r=l
o=E.bCc(r,k,q,K.T4,v)
x.toString
if(t.y!==L.es){k=B.aL(w,y.l)
k.push(d.kc(new A.kVR(o)))
return E.mL6(A.asX(B.h(k,C.k,l,C.b,C.j,16,C.c),l,!1,1040,!0,u),t.ge_())}k=d.c
k.toString
n=B.a2(k,l,y.w).w
k=n.a.a
if(k>=1024)m=32
else m=k>=600?24:16
k=d.a.c
return E.mL6(A.asX(new H.a6(new A.kVS(m,n,w,i,o,d),l),l,!0,1040,!1,u),k.ge_())},
o4l(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nmc(d,V.fJ(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.mLb(B.d(new D.e(m.b.b).oC(V.fJ(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,K.aB9),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bf(I.K,B.a([m,E.asS(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.goB())],w),I.az,C.y,I.K,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.aF,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.ml(o)
q.D(0,r.d)
r=new V.lO(q,u).gag(0)===0?p:s.d
v.push(new E.CA(K.b2c,r,new B.N(s.a,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,s.x,!1,p))}return B.h(B.a([x,E.mLc(v,!1,new A.kMW(d,n),m)],w),C.k,p,C.b,C.j,8,C.c)},
o4z(d,e){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cs([p],o),m=d.a.c
if(m.e)x=V.fJ(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
if(o.e){o=d.c
o.toString
o=E.cG(o)
if(o==null)o=$.cE()
o=new A.Lo(E.fpg(x,new A.kNj(),K.a98,C.m,q,o),q)}else o=new E.XO(2,o.d0(e.e),36,q,q)
m=d.a.c
w=B.d(D.aX(e.b,m.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.ca(e.d)
v=d.a.c.b.b
u=v===G.ao?"\u060c ":" \xb7 "
t=E.vX(!0,!1,new B.a4(!0,o,q),3,4,new A.kNk(d,e),x,q,!1,q,B.d(m+u+new D.e(v).hK(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),w,q,q,q)
if(d.a.c.e)t=new B.cW(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=d.c
o.toString
o=E.cG(o)
s=(o==null?$.cE():o).a.x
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
v=B.a([F.R(E.n8o(t,B.a([new Ah.er(w,q,new A.kNl(d,n,e),!1,q),new Ah.er(new D.e(v.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.kNm(d,n),!0,q)],y.P)),1)],y.p)
if(!d.a.c.e)v.push(new B.n(AX.mC,A.o4I(d,n,p),q))
return A7.kX(q,F.B(v,C.h,q,C.b,C.j,0,q,q),o,q,C.dT,q,C.h0,q,q,q,q,q,q,q,q)},
nmc(d,e){var x,w,v,u=null,t=e.gf8(e)&&J.nl(d.a.c.z.a[3],new A.kMN(e)).cJ(0,new A.kMd()),s=d.a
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
return B.a([new A_.cT(x,u,u,new A.kMe(d,e,t),u,u,u,u,!1,!1),new A_.cT(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,new A.kMf(d,e),u,u,u,u,!1,!1),new A_.cT(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,new A.kMg(d,e),u,u,u,u,!0,!1)],y.r)},
o4I(d,e,f){var x,w="Task actions",v="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",u="Aufgabenaktionen",t=A.nmc(d,e),s=d.a.c.b.b,r=new D.e(s).j(w,v,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",u),q=s===G.ao?"\u060c ":" \xb7 "
s=new D.e(s).j(w,v,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",u)
x=B.aL(B.fl(t,0,B.jl(2,"count",y.S),B.aM(t).c),y.E)
x.push(AW.M7)
x.push(C.d.gb7(t))
return E.mL3(new A.kO3(r+q+f),x,s)},
blo(d,e,f){var x=0,w=B.aq(y.H),v,u,t
var $async$blo=B.ar(function(g,h){if(g===1)return B.an(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cK(),$async$blo)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$blo,w)},
nmu(d,e){return A.blo(d,e,new A.kTI(d,e))},
e8l(d,e){var x=0,w=B.aq(y.H),v,u,t
var $async$e8l=B.ar(function(f,g){if(f===1)return B.an(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.lMo(null,new A.kTq(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$e8l)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.blo(d,e,new A.kTr(d,e,u)),$async$e8l)
case 5:case 4:return B.ao(null,w)}})
return B.ap($async$e8l,w)},
kOt(d){return A.o4U(d)},
o4U(d){var x=0,w=B.aq(y.H),v,u,t,s
var $async$kOt=B.ar(function(e,f){if(e===1)return B.an(f,w)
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
return B.ae(A.lMo(new A.kQW(u,d),new A.kQX(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$kOt)
case 2:return B.ao(null,w)}})
return B.ap($async$kOt,w)},
o59(d){return new A.kSh(d)},
obJ(d){return new H.a6(new A.lFt(d),null)},
lMo(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.ab,y.w).w.a.a<600){x=B.aC(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.lMU(x,i))
if(v==null)v=C.aE
return E.mVX(new A.lMV(e),g,v,w,i)}return E.cl6(new A.lMW(d,h,e,f,i),g,i)},
o6Q(d){var x,w,v,u,t,s=null,r="Zeiterfassung",q=d.a.c,p=q.w,o=new D.e(q.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),n=B.a([],y.o)
for(x=y.a,w=0;w<2;++w){v=AJ.eJ[w]
u=new D.e(d.a.c.b.b)
n.push(new E.rk(v,new B.N([u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),x))}t=E.mLa(q.gUh(),o,n,p,y.aG)
q=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
q=E.b1F(B.a([d.giM()],y.p),s,q)
return A.asX(d.kc(new A.l9n(t,d,p)),s,!1,1136,!0,q)},
nn4(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qv(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.XW(E.A7(!1,B.b2(B1.qQ,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.l3O(d),x,v),x)
w=F.R(B.J(v,v,v,new B.a4(!0,new H.a6(new A.l3P(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.B(B.a([x,w,E.XW(E.A7(!1,B.b2(B2.qP,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.l3m(d),u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
o6g(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.mA(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gT()
x=(a0==null?C.w:a0).a1(1)>=1.6
if(a2.length===0)return E.bCc(d,Av.tg,d,K.T4,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pJ(a1,a4)
w=y.p
v=B.a([],w)
for(u=a3.a.c.nt(a1),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a3.a.c.b.b).nK(r)
p=a3.a.c
p=new D.e(p.b.b).aZ(p.hC(a1)[B.b7(r)-1])
o=B.a([],w)
for(n=C.d.gaO(a2),m=new B.m3(n,new A.l36(r));m.B();){l=n.gF().a
k=l[4]
j=a3.a.c.b.b
i=D.aX(l[3],j)
j=new D.e(j).fV(l[5])
h=new D.e(a3.a.c.b.b).fV(l[1])
g=a3.a.c
f=g.b.b===G.ao?"\u060c ":" \xb7 "
g=g.ca(l[4])
e=x?"\n"+new D.e(a3.a.c.b.b).aZ(l[1]-l[5]):""
l=x?d:new B.N(new D.e(a3.a.c.b.b).aZ(l[1]-l[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.Kd(new B.N(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),4,new B.N(j+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new A.Lo(new A.bhS(k,d),d),d,l,d,d,!1,d,!1,!0,4,d,d,d))}v.push(new E.a3x(r,new B.N(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,d))}return E.n8_(v,a0,Bd.dK,!0,new A.l2L(a3,a1),y.k)},
o7_(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Hours logged",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",k="\u8a18\u9332\u3057\u305f\u6642\u9593",j="Erfasste Stunden",i=y.k,h=J.kt(7,i)
for(x=0;x<7;++x)h[x]=B.U(B.am(e),B.au(e),B.aF(e)+x,0,0,0,0)
w=d.a.c.hC(e)
v=y.s
u=B.a([],v)
for(i=H.a_(h,0,i),t=J.P(i.a),i=i.b,s=new H.a0(t,i);s.B();){r=s.c
r=r>=0?new B.v(i+r,t.gF()):B.M(B.X())
q=d.a.c.b.b
u.push(new D.e(q).gct()[B.b7(r.b)-1]+" "+new D.e(q).aZ(w[r.a]))}i=d.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gT()
i=(i==null?C.w:i).a1(12)
t=d.a.c.b.b
s=new D.e(t).j(m,l,k,j)
t=C.d.aE(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=h[p]
u=d.a.c.b.b
v.push(u===G.ao?G.ci[B.b7(o)-1]:new D.e(u).gct()[B.b7(o)-1])}u=new D.e(d.a.c.b.b).j(m,l,k,j)
r=B.a([],y.n)
for(p=0;p<7;++p)r.push(w[p]/60)
u=B.a([new E.Kb(u,r)],y.i)
r=new D.e(d.a.c.b.b).j(m,l,k,j)
return B.J(n,n,n,new B.a4(!0,E.n81(180*C.i.H(i/12,1,1.6),v,r,u,new A.l9u(d)),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,t)},
l3X(d){var x=0,w=B.aq(y.H),v,u,t
var $async$l3X=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=new B.ak(null,y.K)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.lMo(new A.l4A(u,d),new A.l4g(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$l3X)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.mBl(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ao(null,w)}})
return B.ap($async$l3X,w)},
l4F(d){return new A.l4P(d)},
o6q(d){return new A.l4Z(d)},
l8k(d){var x=0,w=B.aq(y.H),v
var $async$l8k=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.cl6(new A.l8O(d),v,y.y),$async$l8k)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fg(G.bk)}return B.ao(null,w)}})
return B.ap($async$l8k,w)},
l1Y(d,e,f,g,h,i,j){var x=null
return E.vX(!0,!1,x,1,x,new A.l2E(i,d,e,h,f,g,j),!1,x,x,x,x,B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,B.d(f.$1(i),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
o6D(d){var x,w,v,u,t,s,r,q,p=null,o="Fieldwork Studio",n="Weekly target",m="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",l="Wochenziel",k=d.a.c,j=k.b,i=B.d(new D.e(j.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
k=k.d0("maya")
x=B.d(d.a.c.d0("maya"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=d.a.c.b.b
x=E.vX(!0,!1,new B.a4(!0,new E.XO(2,k,36,p,p),p),1,p,p,!1,p,p,p,B.d(new D.e(w).j(o,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",o),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x,p,p,p)
w=B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
k=y.p
v=E.XS(B.a([x,E.vX(!0,!0,B4.FA,1,p,A.o6q(d),!1,p,!1,p,p,w,p,p,p)],k),i)
i=d.a.c.b.b
w=B.d(new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
i=A.l1Y(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gEO(),new A.l7e(j),L.iB,j.a,y.h)
x=new D.e(d.a.c.b.b).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
u=j.d
if(u==null)u=0
t=E.XS(B.a([i,A.l1Y(d,x,new A.l7g(d),new A.l7h(j),Bi.zB,u,y.bk),A.l1Y(d,new D.e(d.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.l7i(),new A.l7j(j),G.i9,j.b,y.aa),A.l1Y(d,new D.e(d.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.l7k(d),new A.l7l(j),Bj.Gn,j.c,y.y)],k),w)
w=d.a.c.b.b
u=B.d(new D.e(w).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=B.d(new D.e(w).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
i=B.a([B.d(N.eC()?"Cmd":"Ctrl",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),B.d("K",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)],k)
i=E.vX(!0,!1,p,1,p,p,!1,p,p,p,p,w,new E.b1X(p,i,N.eC()?"Command K":"Control K",p),p,p)
x=B.d(new D.e(d.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=B.a([B.d(N.eC()?"Cmd":"Ctrl",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),B.d("S",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)],k)
s=E.XS(B.a([i,E.vX(!0,!1,p,1,p,p,!1,p,p,p,p,x,new E.b1X(p,w,N.eC()?"Command S":"Control S",p),p,p)],k),u)
i=d.a.c.b.b
x=E.asY(B.d(new D.e(i).j(n,m,"\u9031\u306e\u76ee\u6a19\u6642\u9593",l),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p)
w=j.e
u=new D.e(i).gna()
r=B.h(B.a([x,E.n8i(p,5,60,5,new A.l7m(j),new D.e(i).j(n,m,"\u9031\u306e\u76ee\u6a19\u6642\u9593",l),w/60,u)],k),C.k,p,C.b,C.j,0,C.c)
u=d.a.c.b.b
w=B.d(new D.e(u).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
q=E.XS(B.a([E.vX(!0,!1,Ax.wN,1,8,p,!1,p,p,p,p,B.d(new D.e(u).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p,p)],k),w)
w=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
return A.asX(new H.a6(new A.l7n(v,r,q,t,s,d),p),p,!1,1136,!0,E.b1F(B.a([d.giM()],k),p,w))},
o9g(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gT()
if((x==null?C.w:x).a1(1)>=1.5)x="\n"
else x=d.a.c.b.b===G.ao?"\u060c ":" \xb7 "
return x},
o9n(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b1F(B.a([E.XW(E.A7(!1,B.b2(AT.ok,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.gis(),w,x),w),new H.co(d.giM(),d.z)],y.p),x,v)
return A.asX(d.kc(new A.loY(d)),x,!1,1136,!0,v)},
o85(d,e,f,g){var x=null,w=new A.lgp()
return B.h(B.a([w.$2(E.asY(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),E.asY(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)),w.$3$level(B.jp(e.bic(),d.x,x,x),f.bic(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
o8N(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jq("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj9()
v=B.aM(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lia(k),v),v.l("b4.E"))
w=d.c
w.toString
w=E.cG(w)
t=(w==null?$.cE():w).a
w=d.c
w.toString
w=E.cG(w)
s=(w==null?$.cE():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?m:w.gT()
q=(w==null?C.w:w).a1(1)
w=new A.lhO(d,k,s,x,t)
v=C.i.H(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.cx:t.ch
n=y.p
o=F.B(B.a([new A.c_S(x,8*v,AN.nt),new F.at(1,C.T,B.d(p.toUpperCase(),AO.mo,m,m,m,m,m,m,m,m,s.w.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=j==null?m:j.a
p=d.c
p.toString
p=Q.bR(p)!==O.a9?C.ac:AG.iW
v=B.a([o,Q.fr(new A.lib(x,d,j,s),m,C.dT,p,new H.aw(v,y.cb),m,new B.jK(t.ch,t.ay),y.d1)],n)
if(x)v.push(B.d(d.a.c.ca(j.d)+A.o9g(d)+new D.e(d.a.c.b.b).oD(k.a),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))
else{if(r!=null){p=r.a
p=p[1]===G.lk&&p[3]==="maya"}else p=!1
if(p){p=d.a.c
v.push(B.d(new D.e(p.b.b).lf(r,p.d0(r.a[3])),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))}else if(u.length===0)v.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))}v=B.h(v,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.e.$0())
else{l=p.c.jF(C.eD)
l=P.lr(new A.lic(w),d.a.c.a.e.$0(),l,y.k)}return new H.a6(new A.lid(d,u,new A.liI(x,d,q,u),x,E.px(m,m,B.h(B.a([v,l],n),C.k,m,C.cQ,C.j,8,C.c),!0,AL.lj,m,I.b4,!0,m,m)),L.iR)},
o96(d){var x=$.du(),w=B.U(B.am(x),B.au(x),B.aF(x)+(1-B.b7(x)),0,0,0,0)
return new H.a6(new A.ll4(d,d.a.c.jd(w),d.a.c.hC(w)),null)},
o8s(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.z.a[4]
l=l==null?n:l.b
x=e.a
w=l===x
v=m.ca(e.d)
m=d.a.c.b.b
u=D.aX(e.b,m)
l=y.O
t=e.y
s=B.d(u,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=B.d(v,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
q=u+", "+v
m=w?q+", "+new D.e(m).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):q
if(t){q=d.c
q.toString
q=E.cG(q)
q=Bm.eh(n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,Bn.aQ,n,new B.aH(B.dk(n,n,(q==null?$.cE():q).a.ch,n,C.kp,n,n,n,n,n,n,n,n,n,n,n,n,!0,n,n,n,n,n,n,n,n),y.aP))}else q=n
p=d.c
p.toString
p=E.cG(p)
if(p==null)p=$.cE()
p=E.fpg(t,new A.lgH(),K.a98,C.m,n,p)
o=w?M.fdQ:n
return new B.cW(B.J(n,n,t,E.vX(!0,!1,new B.a4(!0,new A.Lo(p,new H.aw("today-plan-lead-"+x,l)),n),1,n,new A.lgI(d,e),!1,m,!1,q,r,s,o,n,n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),new H.aw("plan-"+x,l))},
mxj(d){var x=0,w=B.aq(y.l),v
var $async$mxj=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.elI(),$async$mxj)
case 3:v=new A.bMd(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$mxj,w)},
mSV(d){return Az.Ae(new A.lNH(d),C.ac,null,C.ac,y.H)},
bUQ:function bUQ(d,e,f){this.c=d
this.d=e
this.a=f},
bV6:function bV6(){var _=this
_.e=_.d=$
_.c=_.a=null},
imu:function imu(d){this.a=d},
imv:function imv(d){this.a=d},
in3:function in3(d){this.a=d},
in4:function in4(d){this.a=d},
is8:function is8(d){this.a=d},
irw:function irw(d,e){this.a=d
this.b=e},
ird:function ird(d){this.a=d},
ir2:function ir2(d,e){this.a=d
this.b=e},
ir3:function ir3(d,e){this.a=d
this.b=e},
irc:function irc(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
inB:function inB(d,e){this.a=d
this.b=e},
inC:function inC(d,e){this.a=d
this.b=e},
ir4:function ir4(d,e){this.a=d
this.b=e},
ir5:function ir5(d,e){this.a=d
this.b=e},
ir6:function ir6(d,e){this.a=d
this.b=e},
ir7:function ir7(d,e){this.a=d
this.b=e},
ir8:function ir8(d,e){this.a=d
this.b=e},
ira:function ira(d,e){this.a=d
this.b=e},
irb:function irb(d){this.a=d},
bSa:function bSa(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
i1f:function i1f(d,e){this.a=d
this.b=e},
i1l:function i1l(d,e){this.a=d
this.b=e},
i18:function i18(d,e){this.a=d
this.b=e},
i14:function i14(d,e){this.a=d
this.b=e},
i10:function i10(d,e){this.a=d
this.b=e},
i0S:function i0S(d,e){this.a=d
this.b=e},
i0L:function i0L(d,e){this.a=d
this.b=e},
i0T:function i0T(d,e,f){this.a=d
this.b=e
this.c=f},
i0J:function i0J(d){this.a=d},
i0K:function i0K(d,e){this.a=d
this.b=e},
jW3:function jW3(d){this.a=d},
kYM:function kYM(d){this.a=d},
kZ9:function kZ9(d){this.a=d},
kYD:function kYD(d){this.a=d},
kYp:function kYp(d){this.a=d},
kYb:function kYb(d){this.a=d},
kXk:function kXk(d){this.a=d},
kXj:function kXj(d,e){this.a=d
this.b=e},
kXh:function kXh(){},
kXg:function kXg(d,e){this.a=d
this.b=e},
kWS:function kWS(d,e){this.a=d
this.b=e},
kXi:function kXi(d){this.a=d},
kSz:function kSz(d){this.a=d},
kTW:function kTW(){},
kVM:function kVM(d){this.a=d},
kUu:function kUu(d){this.a=d},
kVN:function kVN(d,e){this.a=d
this.b=e},
kUt:function kUt(d){this.a=d},
kVO:function kVO(d){this.a=d},
kUs:function kUs(){},
kVP:function kVP(d,e){this.a=d
this.b=e},
kUr:function kUr(d){this.a=d},
kVQ:function kVQ(d,e){this.a=d
this.b=e},
kUq:function kUq(d){this.a=d},
kVR:function kVR(d){this.a=d},
kVS:function kVS(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
kUp:function kUp(d,e){this.a=d
this.b=e},
kMW:function kMW(d,e){this.a=d
this.b=e},
kMS:function kMS(d){this.a=d},
kNj:function kNj(){},
kNk:function kNk(d,e){this.a=d
this.b=e},
kNl:function kNl(d,e,f){this.a=d
this.b=e
this.c=f},
kN7:function kN7(d,e,f){this.a=d
this.b=e
this.c=f},
kNm:function kNm(d,e){this.a=d
this.b=e},
kMN:function kMN(d){this.a=d},
kMd:function kMd(){},
kMe:function kMe(d,e,f){this.a=d
this.b=e
this.c=f},
kM4:function kM4(d,e,f){this.a=d
this.b=e
this.c=f},
kMf:function kMf(d,e){this.a=d
this.b=e},
kMg:function kMg(d,e){this.a=d
this.b=e},
kO3:function kO3(d){this.a=d},
kTI:function kTI(d,e){this.a=d
this.b=e},
kTx:function kTx(d,e){this.a=d
this.b=e},
kTq:function kTq(d){this.a=d},
kT2:function kT2(d,e){this.a=d
this.b=e},
kTr:function kTr(d,e,f){this.a=d
this.b=e
this.c=f},
kSh:function kSh(d){this.a=d},
kQX:function kQX(d,e){this.a=d
this.b=e},
kQf:function kQf(d,e){this.a=d
this.b=e},
kPS:function kPS(d,e,f){this.a=d
this.b=e
this.c=f},
kPe:function kPe(d,e){this.a=d
this.b=e},
kOC:function kOC(d,e){this.a=d
this.b=e},
kPf:function kPf(d,e){this.a=d
this.b=e},
kP3:function kP3(d,e){this.a=d
this.b=e},
kPg:function kPg(d,e){this.a=d
this.b=e},
kP2:function kP2(d,e){this.a=d
this.b=e},
kPi:function kPi(d,e){this.a=d
this.b=e},
kP1:function kP1(d,e){this.a=d
this.b=e},
kQW:function kQW(d,e){this.a=d
this.b=e},
kQg:function kQg(d,e){this.a=d
this.b=e},
kQh:function kQh(d,e,f){this.a=d
this.b=e
this.c=f},
kPT:function kPT(d){this.a=d},
lFt:function lFt(d){this.a=d},
bmy:function bmy(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lMV:function lMV(d){this.a=d},
lMU:function lMU(d,e){this.a=d
this.b=e},
lMW:function lMW(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lMP:function lMP(d,e){this.a=d
this.b=e},
lMt:function lMt(d){this.a=d},
l9n:function l9n(d,e,f){this.a=d
this.b=e
this.c=f},
l94:function l94(d,e,f){this.a=d
this.b=e
this.c=f},
l3O:function l3O(d){this.a=d},
l3P:function l3P(d,e){this.a=d
this.b=e},
l3m:function l3m(d){this.a=d},
l2L:function l2L(d,e){this.a=d
this.b=e},
l36:function l36(d){this.a=d},
l9u:function l9u(d){this.a=d},
l4P:function l4P(d){this.a=d},
l4g:function l4g(d,e){this.a=d
this.b=e},
l4A:function l4A(d,e){this.a=d
this.b=e},
l47:function l47(d,e){this.a=d
this.b=e},
l4Z:function l4Z(d){this.a=d},
l8O:function l8O(d){this.a=d},
l8H:function l8H(d){this.a=d},
l8I:function l8I(d){this.a=d},
l2E:function l2E(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
l2w:function l2w(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
l2l:function l2l(d,e){this.a=d
this.b=e},
l2v:function l2v(d,e,f){this.a=d
this.b=e
this.c=f},
l2m:function l2m(d,e){this.a=d
this.b=e},
l7e:function l7e(d){this.a=d},
l5r:function l5r(d,e){this.a=d
this.b=e},
l7g:function l7g(d){this.a=d},
l7h:function l7h(d){this.a=d},
l5q:function l5q(d,e){this.a=d
this.b=e},
l7i:function l7i(){},
l7j:function l7j(d){this.a=d},
l5p:function l5p(d,e){this.a=d
this.b=e},
l7k:function l7k(d){this.a=d},
l7l:function l7l(d){this.a=d},
l5o:function l5o(d,e){this.a=d
this.b=e},
l7m:function l7m(d){this.a=d},
l5n:function l5n(d,e){this.a=d
this.b=e},
l7n:function l7n(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aRS:function aRS(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c2K:function c2K(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jmn:function jmn(d){this.a=d},
jmf:function jmf(d,e){this.a=d
this.b=e},
aQA:function aQA(d,e){this.c=d
this.a=e},
bVl:function bVl(){this.d=$
this.c=this.a=null},
iuM:function iuM(d){this.a=d},
iui:function iui(d){this.a=d},
itR:function itR(d,e){this.a=d
this.b=e},
iuj:function iuj(d){this.a=d},
itQ:function itQ(d,e){this.a=d
this.b=e},
iuk:function iuk(d){this.a=d},
itP:function itP(d,e){this.a=d
this.b=e},
loY:function loY(d){this.a=d},
lnW:function lnW(d){this.a=d},
lmO:function lmO(){},
lmP:function lmP(d){this.a=d},
lmQ:function lmQ(d){this.a=d},
lmS:function lmS(d,e){this.a=d
this.b=e},
lmT:function lmT(d,e){this.a=d
this.b=e},
lon:function lon(){},
lgp:function lgp(){},
lia:function lia(d){this.a=d},
liI:function liI(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lji:function lji(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lj6:function lj6(d){this.a=d},
lj7:function lj7(d){this.a=d},
lhO:function lhO(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lib:function lib(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lic:function lic(d){this.a=d},
lid:function lid(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
ll4:function ll4(d,e,f){this.a=d
this.b=e
this.c=f},
lkL:function lkL(d){this.a=d},
lkM:function lkM(d){this.a=d},
lgI:function lgI(d,e){this.a=d
this.b=e},
lgH:function lgH(){},
Lo:function Lo(d,e){this.c=d
this.a=e},
bhS:function bhS(d,e){this.c=d
this.a=e},
jsV:function jsV(d){this.a=d},
c_S:function c_S(d,e,f){this.c=d
this.d=e
this.a=f},
cd7:function cd7(d,e,f){this.b=d
this.c=e
this.a=f},
UC:function UC(d,e,f){this.c=d
this.d=e
this.a=f},
dx6:function dx6(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
iYO:function iYO(){},
dje:function dje(d,e,f){this.c=d
this.d=e
this.a=f},
ifQ:function ifQ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
bn4:function bn4(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lBu:function lBu(){},
lBd:function lBd(d){this.a=d},
lAm:function lAm(d){this.a=d},
lAn:function lAn(d){this.a=d},
lAo:function lAo(d){this.a=d},
lCa:function lCa(d,e){this.a=d
this.b=e},
lzT:function lzT(d){this.a=d},
lyY:function lyY(d){this.a=d},
lz_:function lz_(d){this.a=d},
lyZ:function lyZ(d){this.a=d},
e3d:function e3d(d){this.a=d},
bMd:function bMd(d,e){this.c=d
this.a=e},
e39:function e39(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
ks5:function ks5(d){this.a=d},
ks6:function ks6(d){this.a=d},
ks7:function ks7(d){this.a=d},
ks3:function ks3(d){this.a=d},
ks4:function ks4(d){this.a=d},
ks2:function ks2(d,e){this.a=d
this.b=e},
ks1:function ks1(d){this.a=d},
ks0:function ks0(d){this.a=d},
lNH:function lNH(d){this.a=d},
cfl:function cfl(d,e){this.c=d
this.a=e},
asX(d,e,f,g,h,i){return new E.RB(d,i,e,h,f,g,null)},
mL9(d,e,f,g,h,i){return new E.XV(g,h,i,d,e,null,f,null)}},M,E,K,Az,D,P,AA,Aa,L,AB,AC,N,Y,AD,Ab,AE,S,G,AF,AG,AH,AI,R,AJ,Ac,AK,Ad,Z,AL,AM,AN,AO,Ae,AP,AQ,AR,Q,AS,X,T,AT,AU,AV,Af,A_,AW,AX,Ag,AY,AZ,O,F,B_,I,B0,B1,B2,B3,B4,B5,B6,B7,B8,B9,Ba,Bb,Bc,Ah,Bd,Be,A0,Ai,A1,Bf,Bg,A2,Bh,Bi,Bj,Bk,Bl,Bm,Bn
J=c[1]
B=c[0]
C=c[2]
A3=c[1010]
A4=c[1011]
Aj=c[1012]
Ak=c[1013]
Al=c[1022]
Am=c[362]
H=c[352]
An=c[1021]
Ao=c[1029]
U=c[1026]
Ap=c[1027]
Aq=c[1031]
Ar=c[1018]
A5=c[1025]
As=c[1075]
At=c[399]
A6=c[776]
Au=c[1024]
Av=c[1035]
V=c[351]
Aw=c[984]
A7=c[182]
W=c[410]
Ax=c[726]
A8=c[588]
A9=c[1076]
Ay=c[519]
A=a.updateHolder(c[42],A)
M=c[1074]
E=c[68]
K=c[792]
Az=c[345]
D=c[240]
P=c[230]
AA=c[176]
Aa=c[304]
L=c[948]
AB=c[719]
AC=c[321]
N=c[186]
Y=c[273]
AD=c[377]
Ab=c[443]
AE=c[212]
S=c[320]
G=c[945]
AF=c[552]
AG=c[641]
AH=c[343]
AI=c[447]
R=c[211]
AJ=c[951]
Ac=c[281]
AK=c[950]
Ad=c[170]
Z=c[203]
AL=c[980]
AM=c[680]
AN=c[977]
AO=c[978]
Ae=c[979]
AP=c[736]
AQ=c[956]
AR=c[346]
Q=c[338]
AS=c[166]
X=c[326]
T=c[363]
AT=c[976]
AU=c[954]
AV=c[1001]
Af=c[250]
A_=c[252]
AW=c[969]
AX=c[614]
Ag=c[301]
AY=c[968]
AZ=c[202]
O=c[355]
F=c[350]
B_=c[263]
I=c[372]
B0=c[228]
B1=c[972]
B2=c[973]
B3=c[222]
B4=c[975]
B5=c[201]
B6=c[964]
B7=c[965]
B8=c[370]
B9=c[308]
Ba=c[153]
Bb=c[989]
Bc=c[981]
Ah=c[261]
Bd=c[627]
Be=c[846]
A0=c[997]
Ai=c[1000]
A1=c[998]
Bf=c[999]
Bg=c[210]
A2=c[604]
Bh=c[158]
Bi=c[1003]
Bj=c[1004]
Bk=c[167]
Bl=c[959]
Bm=c[310]
Bn=c[374]
A.cFt.prototype={
h(d){var x,w,v=null,u=E.cG(d)
if(u==null)u=$.cE()
x=B.S(d,C.iU)
x=x==null?v:x.as
w=E.J8(B.a([null,u.as],y.L))
return Q.bH(v,!1,new A.fnd(this,u,x!==!0),v,v,!0,v,!0,v,v,!1,v,!0,C.r,!1,w,v,v,this.f,v,O.af,!1,v,this.r,v,v,v,v)}}
A.cFX.prototype={
h(d){var x=this,w=null,v=x.w,u=x.r,t=E.cG(d)
t=(t==null?$.cE():t).bm
return new B.cW(B.J(w,w,w,new A.b1T(u,E.vX(!0,!1,w,1,w,new A.foR(x,v),!1,w,!1,t,w,x.d,new B.a4(!0,E.n8p(v,w,u),w),w,w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,C.o,w),w)}}
A.cFg.prototype={
h(d){var x,w=this,v=E.cG(d)
if(v==null)v=$.cE()
x=E.cG(d)
x=B.a([null,(x==null?$.cE():x).y1],y.L)
return E.mL4(E.tP(new Aa.w(x,C.m),E.nsA(!0,w.d,w.r,w.f,w.x,w.e)),v.y1)}}
A.b1T.prototype={
aV(d){return d.f!==this.f}}
A.cFl.prototype={
h(d){var x,w,v,u,t,s,r=null,q=E.cG(d)
if(q==null)q=$.cE()
x=q.b.f
w=this.d
v=w.length===0?r:B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
if(v==null)return C.an
u=x.r
if(u==null)u=14
t=x.as
if(t==null)t=1
s=q.a.cy
return new B.n(AF.ee,B.J(r,r,r,F.B(B.a([new B.u(r,u*t,B.Q(B.a9(E.mu(d,Ay.dw,s,16),r,!1,r,new A.do4(s,r),C.r,!1),r,r),r),Ab.aC,F.R(E.lZ(v,r,r,x.u(s),r),1)],y.p),C.v,r,C.b,C.j,0,r,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),r)}}
A.do4.prototype={
M(d,e){var x,w,v=e.dk(C.M),u=e.gb6()
$.A()
x=B.G()
w=this.b
x.r=w.C(w.a*0.45).gt()
x.z=AB.lF
return d.bS(v,u/2+1,x)},
Z(d){return!d.b.i(0,this.b)}}
A.bUQ.prototype={
p(){return new A.bV6()}}
A.bV6.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aX(x.as.b.b,w)
v=this.d=new F.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
giW(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aX(x.as.b.c,w)
v=this.e=new F.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
m(){var x=this.gee(),w=$.a3()
x.k1$=w
x.id$=0
x=this.giW()
x.k1$=w
x.id$=0
this.R()},
ceD(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jO(u.d).length===0)return E.bCc(v,Ar.wO,v,K.T4,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.cG(u)
if(x==null)x=$.cE()
u=w.a
return new P.qY(u.c.a.c,u.d,new A.imu(x),new A.imv(w),L.lf,v)},
ceE(){return new AZ.tm(new A.in3(this),new A.in4(this),null)},
cf(){var x=0,w=B.aq(y.H),v=this
var $async$cf=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cK(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fi(null)
return B.ao(null,w)}})
return B.ap($async$cf,w)},
h(d){return new B.bu(new A.is8(this),null,this.a.c.a.c,null)}}
A.bSa.prototype={
h(d){var x=this,w=null
return E.vX(!0,!1,w,1,w,new A.i1f(x,d),!1,w,w,w,w,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w,B.d(x.c.fV(x.e),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))}}
A.bmy.prototype={
h(d){var x,w,v=null,u=this.c,t=u?0:-48
t=B.dF(this.d?0:-48,M.dB1,v,v,0,0,t,v)
x=y.p
w=B.a([],x)
if(!u)w.push(K.a95)
w.push(this.e)
return B.e7(new B.ad(C.N,v,C.a0,C.C,B.a([t,B.h(w,C.k,v,C.b,C.f,0,C.c)],x),v),C.n,v)}}
A.aRS.prototype={
p(){return new A.c2K(this.$ti.l("c2K<1>"))}}
A.c2K.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.n8h(t,w.e,new A.jmn(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aQA.prototype={
p(){return new A.bVl()}}
A.bVl.prototype={
gcc(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.du()
v=P.ut(x.i(0,B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gcc()
x.k1$=$.a3()
x.id$=0
this.R()},
h(d){return new B.bu(new A.iuM(this),null,this.gcc(),null)}}
A.Lo.prototype={
h(d){return B.bd(B.Q(this.c,null,null),24,null)}}
A.bhS.prototype={
h(d){var x=E.cG(d),w=(x==null?$.cE():x).a,v=C.q.a6(C.d.ey(G.bl,new A.jsV(this)),3)
A:{if(0===v){x=w.as
break A}if(1===v){x=w.Q
break A}x=w.z
break A}return B.bd(new E.Ka(E.fms(x,w).kT(4),K.pW.n_(16),!0,null,null),16,null)}}
A.c_S.prototype={
h(d){var x,w,v,u,t,s=null,r=E.cG(d),q=(r==null?$.cE():r).a
r=Q.bR(d)!==O.a9?C.ac:B8.i6
x=this.d
w=this.c
v=w?q.as.a:q.d
u=Ac.e_(w?q.as.b:q.id,-1,C.L,1)
t=B.a([],y.V)
if(w)t.push(new B.cd(0,C.aM,q.as.a.C(0.45),C.M,x))
return A7.kX(s,s,s,s,C.aJ,new B.ah(v,s,u,s,t,s,s,C.bD),r,s,x,s,s,s,s,s,x)}}
A.cd7.prototype={
M(d,e){var x,w,v,u=this.b
if(u<=0)return
x=$.A()
w=B.G()
v=this.c
w.r=v.C(v.gbl()*u).gt()
w.b=C.a_
w.c=2
w.d=I.aS
w.e=I.bC
x=new B.ab(x.r,C.O,null,null,B.a([],y.v))
u=e.a
v=e.b
x.J(new B.bm(u*0.14,v*0.52))
x.J(new B.al(u*0.4,v*0.76))
x.J(new B.al(u*0.86,v*0.26))
d.ac(x,w)},
Z(d){return d.b!==this.b||!d.c.i(0,this.c)}}
A.UC.prototype={
bic(){var x,w,v,u,t,s=null,r=y.p,q=B.a([],r)
for(x=H.a_(this.d,0,y.l),w=J.P(x.a),x=x.b,v=new H.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.X())
t=B.a([],r)
if(u.a>0)t.push(K.a95)
t.push(u.b)
C.d.D(q,t)}return E.px(s,s,B.h(q,C.k,s,C.b,C.f,0,C.c),!0,this.a,s,C.G,!0,s,s)},
h(d){var x=null
return E.XS(this.d,B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))}}
A.dx6.prototype={
h(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=E.cG(a8)
if(a7==null)a7=$.cE()
x=a7.a
w=$.du()
v=B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0)
u=this.d
t=C.q.cs(C.d.aM(u,480,new A.iYO())+479,480)*480
s=this.c
r=a7.b.w
q=B.d(s.aZ(t),a6,a6,a6,a6,a6,a6,a6,a6,a6,r,a6,a6,a6,a6,a6)
p=y.p
o=B.a([],p)
for(u=H.a_(u,0,y.S),n=J.P(u.a),u=u.b,m=new H.a0(n,u),l=x.ch,k=y.O,j=this.e,i=x.ay,h=s.a===G.ao,g=w.a,f=w.b,w=w.c;m.B();){e=m.c
e=e>=0?new B.v(u+e,n.gF()):B.M(B.X())
d=e.a
a0=e.b
e=B.U(B.am(v),B.au(v),B.aF(v)+d,0,0,0,0)
e=s.gct()[B.b7(e)-1]
a1=s.aZ(a0)
a2=""+d
a3=B.U(B.am(v),B.au(v),B.aF(v)+d,0,0,0,0)
a3=a3.a===g&&a3.b===f&&a3.c===w
if(j){a4=B.U(B.am(v),B.au(v),B.aF(v)+d,0,0,0,0)
a4=(h?G.ci[B.b7(a4)-1]:s.gct()[B.b7(a4)-1])[0]}else{a4=B.U(B.am(v),B.au(v),B.aF(v)+d,0,0,0,0)
a4=h?G.ci[B.b7(a4)-1]:s.gct()[B.b7(a4)-1]}a5=B.U(B.am(v),B.au(v),B.aF(v)+d,0,0,0,0)
a2=B.h(B.a([new F.bo(1,C.a8,new A.dje(a0/t,a3,new H.aw("today-day-slot-"+a2,k)),a6),new B.N(a4,a6,r.zt(a5.a===g&&a5.b===f&&a5.c===w?i:l,0),a6,a6,a6,a6,a6,a6,a6,1,a6,a6,a6,a6,a6,new H.aw("today-day-label-"+a2,k))],p),C.h,a6,C.b,C.j,8,C.c)
o.push(new F.bo(1,C.a8,new B.df(new B.h4(a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,e+", "+a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6,a6,a6,a6),!1,!1,a6,!0,!1,a2,a6),a6))}return E.px(a6,a6,B.h(B.a([q,F.R(F.B(o,C.k,A0.Ap,C.b,C.j,0,a6,a6),1)],p),C.k,a6,C.b,C.j,4,C.c),!0,L.iS,a6,AM.eT,!1,a6,a6)}}
A.dje.prototype={
h(d){var x,w=null,v=E.cG(d),u=(v==null?$.cE():v).a,t=this.d?u.as:u.Q
v=t.a
x=AS.rr(v,B.a([u.d],y.Z),3)
return B.Q(new B.u(14,w,new H.a6(new A.ifQ(this,u,x,x.i(0,v)?t.c:B.dC(I.fS,x)),w),w),w,w)}}
A.bn4.prototype={
gfq(){var x=this.d
return x===$?this.d=AA.Af(new A.lBu()):x},
m(){var x=this.e
x.k1$=$.a3()
x.id$=0
this.R()},
cK(){var x=0,w=B.aq(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cK=B.ar(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghZ())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.cl6(new A.lBd(r),p,y.y),$async$cK)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jH()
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
return B.ap($async$cK,w)},
bA(d){return this.bjG(d)},
bjG(d){var x=0,w=B.aq(y.H),v,u=this,t
var $async$bA=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cK(),$async$bA)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fi(null)
x=6
return B.ae($.aE.gpB(),$async$bA)
case 6:case 5:if(u.c!=null)u.a.c.fg(d)
case 1:return B.ao(v,w)}})
return B.ap($async$bA,w)},
dz(d){return this.cCI(d)},
cCI(d){var x=0,w=B.aq(y.H),v=this,u,t
var $async$dz=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cK(),$async$dz)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fi(d)
return B.ao(null,w)}})
return B.ap($async$dz,w)},
hz(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===G.dd){v=v.as
v=(v==null?w:v.ghZ())===!0&&x.a.c.jH()}else v=u
else v=u
else v=u
if(v){AE.wP()
v=x.gfq()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.mBl(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
eo(){var x=0,w=B.aq(y.H),v=this,u
var $async$eo=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bA(G.bk),$async$eo)
case 2:if(v.c!=null&&v.a.c.r===G.bk){u=v.a.c
u.fg(G.bk)
u.CW=0
u.W()}return B.ao(null,w)}})
return B.ap($async$eo,w)},
ic(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.CW!=null)return
x=p.c
x.toString
n=n.b.b
w=new D.e(n).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
n=B.d(new D.e(n).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=B.a([],y.c)
for(u=0;u<4;++u){t=G.bK[u]
s=new D.e(p.a.c.b.b)
v.push(new S.bW([s.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),s.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),s.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),s.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t.a],o,o,new A.lCa(p,t),o,C.ap,o,!0,o))}v.push(new S.bW(new D.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,A.l4F(p),o,C.ap,o,!0,o))
v.push(new S.bW(new D.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),o,o,p.gis(),o,C.ap,o,!0,o))
s=p.a.c
if(s.as!=null){s=new D.e(s.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
r=p.c
r.toString
q=N.eC()
v.push(new S.bW(s,o,o,p.gij(),o,C.ap,Y.io(r,new B.cF(C.cX,!N.eC(),!1,!1,q,C.aO),!0),!0,o))}E.nC_(v,x,n,w)},
giM(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.ab,y.w).w
x=u.glc()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.XW(E.A7(!1,B.b2(A2.fW,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=N.eC()
v=r+"  "+Y.io(w,new B.cF(C.f9,!N.eC(),!1,!1,v,C.aO),!0)
v=E.XW(E.A7(!1,B.b2(AK.qN,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,v,t),v)
r=v}return r},
kc(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.y.a){case 1:r=d.$0()
break
case 2:x=B.b2(Al.Fs,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=r.b.b
v=B.d(new D.e(w).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=B.d(new D.e(w).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
u=this.c
u.toString
v=E.bCc(E.jG(B.d(Q.T(u).gi0(),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),Bc.uU,!1,s,r.ge_()),x,w,K.a97,v)
r=v
break
case 0:r=new D.e(r.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(t=0;t<4;++t)x.push(M.dAI)
r=B.J(s,s,s,B.h(x,C.k,s,C.b,C.j,8,C.c),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bu(new A.lzT(this),null,this.a.c,null)}}
A.e3d.prototype={
h(d){var x,w,v=null,u=E.cG(d)
if(u==null)u=$.cE()
x=u.a
w=E.fms(x.as,x)
return B.J(v,v,v,F.B(B.a([B.bd(new E.Ka(w,K.pW.n_(40),!0,B.Q(B.b2(B7.qO,v,v,w.e,v,v,v,v,v,v,v,18,v,v),v,v),v),40,v),new F.at(1,C.T,B.d("Stint",v,v,v,v,v,v,v,v,v,u.b.c,v,v,v,v,v),v)],y.p),C.h,v,C.b,C.j,12,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,"Stint",v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)}}
A.bMd.prototype={
p(){return new A.e39(new B.ak(null,y.t))}}
A.e39.prototype={
gfG(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oY()
w=P.uN(x,v.a.c,$.nHm())
w.dn()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfG().m()
this.R()},
h(d){return new B.bu(new A.ks5(this),null,this.gfG().b,null)}}
A.cfl.prototype={
p(){var x=null,w=y.z
return new A.bn4(new F.cA(I.bu,$.a3()),new B.ak(x,y.f),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
var z=a.updateTypes(["~(k7)","a3w(c)","y(h5)","~()","bI<~>()","ex(c,E)","a6()","XU<~>(b(c))","~(eD)","CA(c)","b8(c,cA,~()?)","a6(c,b?)","kj<m>(c,E)","bz(c,W<V>,b?)","RB(c)","ki<a8?>(c,b?)","L3(c)","at_()","zX(c,E)","bmy(c,x)","b1R(c,Y<x>)","b1N(c,cq)","asW(c,+comment,opensDay,position(+at,id,person,status,task,text(aW,m,m,dZ?,m,+(m,m,m,m)),y,jb))","b25(c,cq)","b1Q(c)","fj(c)","~(en)","ho(c,b?)","hr(c,E)","hr(c)","~(W<ep>)","aQA(c)","~(eQ)","m(eg)","~(eg)","UC(c,iD<aW>)","~(bW)","b22(c,~(~()))","a3D(b)","asQ(c,b?)","a3C(dJ)","~(em)"])
A.fnd.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=this.b,j=new Aa.w(B.a([null,k.as],y.L),e),i=E.vY(j,E.uj(k,K.ix,e,this.c,A8.ae,!1,l),k.d.a,A8.ae),h=j.gbe()
h=h==null?l:h.b
if(h==null)h=76
x=k.b
w=x.r
h=E.tx(d,h,w,l)
x=x.x
v=E.tx(d,0,x,l)
u=B.S(d,C.z)
u=u==null?l:u.gT()
if(u==null)u=C.w
t=w.r
t.toString
t=u.a1(t)
u=w.as
if(u==null)u=1
s=B.S(d,C.z)
s=s==null?l:s.gT()
if(s==null)s=C.w
r=j.gap()
q=s.a1(r==null?18:r)
s=j.gdd()
v=E.AQ(j,1/0,1/0,h+v,0)
h=j.gi3()
r=k.c
r=k.e.n_(48+r.b*r.c)
k=j.V(d.q(y.I).w)
if(k==null)k=As.Ra
p=y.p
o=B.a([],p)
n=i.e
m=this.a
C.d.D(o,B.a([new B.u(l,Math.max(q,t*u),B.Q(B.bs(m.e,new B.bb(q,l,l,l,l,n,l,l,l)),l,l),l),Ab.aC],p))
o.push(F.R(E.lZ(m.c,2,C.X,w.I(j.gG()).u(n),l),1))
w=B.a([F.B(o,C.v,l,C.b,C.j,0,l,l)],p)
C.d.D(w,B.a([AD.av,E.lZ(m.d,1,l,x.u(B.z(n,i.a,0.25)),C.bP)],p))
return new Q.bz(s,O.a5,new B.t(v,new E.tj(i,r,!0,h,new B.n(k,B.h(w,C.k,l,C.cQ,C.f,0,C.c),l),l),l),l)},
$S:z+13}
A.foR.prototype={
$0(){return this.b.$1(!this.a.r)},
$S:0}
A.imu.prototype={
$2(d,e){var x=null
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,this.a.b.w,C.a1,x,x,x,x)},
$S:58}
A.imv.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aX(t[5],u)
x=t[2]
v=v.d0(x)
w=t[0]
return E.cFz(!0,null,x==="maya",e.c,v,t[3],u,w)},
$S:z+22}
A.in3.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mn(x.d,d)},
$S:1}
A.in4.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.B(B.a([F.R(E.a3B(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.A7(!1,Aw.pV,x,f,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.co,x,C.b,C.j,8,x,x)},
$S:z+10}
A.is8.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bu(new A.irw(x,v),null,v,null)},
$S:11}
A.irw.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0="Task details",a1="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a2="Estimate (minutes)",a3="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a4="Sch\xe4tzung (Minuten)",a5="Priority",a6="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a7="Priorit\xe4t",a8=this.a,a9=this.b,b0=a8.a.c.a.c.jO(a9.b.a),b1=a8.a.c.a.c,b2=b1.x===G.h7,b3=a9.b,b4=a9.c?a9.js(new D.e(b1.b.b)):C.dI
b1=a8.a
x=b1.c
w=E.b1F(C.aE,a8.git(),B.d(new D.e(x.a.c.b.b).j(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
if(b2){x=a8.ceE()
v=x
x=b1
b1=v}else{b1=x.c
b1.toString
x=N.eC()
x=Y.io(b1,new B.cF(C.cX,!N.eC(),!1,!1,x,C.aO),!0)
b1=a9.ghZ()?a8.a.c.gij():d
u=a8.a
x=E.XW(E.z0(!1,B.d(new D.e(u.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),Au.p4,!1,d,b1),x)
b1=x
x=u}x=x.c.a.c
u=x.b.b
t=new D.e(u).j(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
s=x.x
r=y.Q
q=y.p
s=B.a([E.mLa(x.gUg(),t,B.a([new E.rk(G.xx,B.d(new D.e(u).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r),new E.rk(G.h7,B.d(new D.e(u).pW(b0.length),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r)],y.x),s,y.m)],q)
if(b2)s.push(a8.ceD())
else{x=E.mLb(B.d(b3.a,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.b2(A5.azW,d,d,d,d,d,d,d,d,d,d,d,d,d),d)
u=new D.e(a8.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.a3B(d,!1,a8.gee(),!0,d,b4.v(0,"title"),d,d,d,d,d,d,d,u,d,1,d,!1,new A.ir2(a8,a9),d,d,d,d,d)
t=new D.e(a8.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.a3B(d,!1,a8.giW(),!0,d,d,d,d,d,d,d,d,d,t,d,7,3,!1,new A.ir3(a8,a9),d,d,d,d,d)
r=new D.e(a8.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.U(2020,1,1,0,0,0,0)
o=B.U(2040,12,31,0,0,0,0)
o=E.n85($.du(),b4.v(0,"due"),p,r,o,a9.gqV(),b3.f)
r=B.d(new D.e(a8.a.c.a.c.b.b).j(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
p=C.q.H(b3.r,5,480)
p=B.a([new B.a4(!0,new E.a3y(r,!0,d),d),new B.a7(C.F,d,d,E.n8n(480,5,new A.ir4(a9,b3),new D.e(a8.a.c.a.c.b.b).j(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),5,p),d)],q)
n=b4.v(0,"estimate")
if(n!=null)p.push(A.n88(n))
r=B.h(p,C.k,d,C.b,C.j,0,C.c)
p=a8.a.c.a.c.b.b
m=B.d(new D.e(p).j(a5,a6,"\u512a\u5148\u5ea6",a7),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
p=new D.e(p).j(a5,a6,"\u512a\u5148\u5ea6",a7)
l=y.W
k=B.cs([b3.w],l)
j=B.a([],y.u)
for(i=y.J,h=0;h<3;++h){g=L.jc[h]
f=new D.e(a8.a.c.a.c.b.b)
j.push(new E.rk(g,new B.N([f.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),f.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),f.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][g.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),i))}p=B.h(B.a([new B.a4(!0,new E.a3y(m,!0,d),d),E.mL7(!0,new A.ir5(a9,b3),j,k,p,l)],q),C.k,d,C.b,C.j,0,C.c)
m=B.d(new D.e(a8.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
l=B.a([],q)
for(k=b3.x.a,h=0;h<3;++h){e=G.hU[h]
j=new D.e(a8.a.c.a.c.b.b)
l.push(new E.asT(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][e.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k.k(0,e),new A.ir6(a9,e),d))}m=B.h(B.a([new B.a4(!0,new E.a3y(m,!0,d),d),Ag.i4(l,I.au,8,8)],q),C.v,d,C.b,C.j,0,C.c)
l=b3.y
k=a8.a.c.a.c.b.b
j=b3.z
k=B.a([new B.cW(B.J(d,d,l,E.vX(!0,!1,d,1,d,new A.ir7(a9,b3),!1,d,!1,d,d,B.d(new D.e(k).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.a4(!0,new B.fV(!0,E.cFe(!1,new A.ir8(a9,b3),d,!1,l),d),d),d,d),!1,d,d,d,d,d,!1,d,!1,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,C.o,d),d),new A.cFX(B.d(new D.e(k).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),j,new A.ira(a9,b3),d)],q)
if(j){l=a8.a.c.a.c.b.b
k.push(new A.bSa(new D.e(l),new D.e(l).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b3.Q,new A.irb(a9),d))}C.d.D(s,B.a([new B.a7(C.F,d,d,x,d),u,t,new H.a6(new A.irc(a8,b3,b4,a9),d),o,r,p,m,E.XS(k,d)],q))}return F.pY(!1,A.asX(B.h(s,C.k,d,C.b,C.j,24,C.c),b1,!1,640,!0,w),new A.ird(a8),y.X)},
$S:z+15}
A.ird.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.ir2.prototype={
$1(d){return this.b.pi(d,this.a.a.c.a.c.b.b)},
$S:1}
A.ir3.prototype={
$1(d){return this.b.pd(d,this.a.a.c.a.c.b.b)},
$S:1}
A.irc.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gT()
w=(x==null?C.w:x).a1(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new D.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=y.s
s=B.a([],t)
for(r=0;r<3;++r)s.push(G.bl[r].a)
q=m.c
p=m.d
o=y.N
s=E.mL0(x.a.c.a.c.gl0(),q.v(0,"project"),l,v,new A.inB(p,u),s,!0,u.d,o)
v=x.a.c.a.c.b.b
n=new D.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new D.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=B.a([],t)
for(r=0;r<5;++r)t.push(G.bT[r].a)
return F.bf(I.K,B.a([new B.u(k,l,s,l),new B.u(k,l,E.mL0(x.a.c.a.c.gkZ(),q.v(0,"assignee"),v,n,new A.inC(p,u),t,!0,u.e,o),l)],y.p),I.au,C.y,I.K,24,16,l)},
$S:z+5}
A.inB.prototype={
$1(d){var x=this.a
x.b=this.b.oV(d)
x.W()
return null},
$S:1}
A.inC.prototype={
$1(d){var x=this.a
x.b=this.b.oS(d)
x.W()
return null},
$S:1}
A.ir4.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oT(C.i.a3(d))
x.W()}},
$S:92}
A.ir5.prototype={
$1(d){var x=this.a
x.b=this.b.oU(d.gai(d))
x.W()
return null},
$S:z+30}
A.ir6.prototype={
$1(d){return this.a.nS(this.b)},
$S:3}
A.ir7.prototype={
$0(){var x=this.a,w=this.b
x.b=w.ns(!w.y)
x.W()
return null},
$S:0}
A.ir8.prototype={
$1(d){var x=this.a
x.b=this.b.ns(d===!0)
x.W()
return null},
$S:25}
A.ira.prototype={
$1(d){var x=this.a
x.b=this.b.nJ(d)
x.W()
return null},
$S:3}
A.irb.prototype={
$1(d){var x=this.a
x.b=x.b.oW(d)
x.W()
return null},
$S:2}
A.i1f.prototype={
$0(){return this.biz()},
biz(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new Q.eD(C.q.cs(o,60),C.q.a6(o,60),0)
o=new A.i1l(q,p)
u=v.b
t=y.j
x=B.a2(u,C.ab,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.ae(E.mVX(o,u,B.a([new B.aJ(new A.i0S(q,p),null)],y.p),s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.ae(E.cl6(new A.i0T(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.f.$1(r.a*60+r.b)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.i1l.prototype={
$1(d){return new Af.fj(new A.i18(this.a,this.b),null)},
$S:7}
A.i18.prototype={
$2(d,e){var x=this.a
return E.n8s(this.b.d,1,new A.i14(x,e),null,x.a)},
$S:z+37}
A.i14.prototype={
$1(d){return this.b.$1(new A.i10(this.a,d))},
$S:z+8}
A.i10.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.i0S.prototype={
$1(d){var x=null
return E.z0(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.i0L(this.a,d))},
$S:z+9}
A.i0L.prototype={
$0(){var x=this.a.a
B.aC(this.b,!1).aQ(x)
return null},
$S:0}
A.i0T.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.bBT(B.a([E.asS(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.i0J(d)),E.z0(!1,B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.i0K(this.a,d))],y.p),u,v)},
$S:z+1}
A.i0J.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.i0K.prototype={
$0(){var x=this.a.a
B.aC(this.b,!1).aQ(x)
return null},
$S:0}
A.jW3.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(d))},
$S:4}
A.kYM.prototype={
$1(d){var x=this.a.f.gba()
return x==null?null:x.iQ()},
$S:90}
A.kZ9.prototype={
$1(d){return A.mSV(new A.kYD(this.a))},
$S:97}
A.kYD.prototype={
$1(d){var x=this.a
return new B.bu(new A.kYp(x),null,x.a.c,null)},
$S:136}
A.kYp.prototype={
$2(d,e){return new H.a6(new A.kYb(this.a),null)},
$S:z+11}
A.kYb.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return R.wk(new A.kXg(w,x),new A.kXh(),new A.kXi(w),new A.kXj(w,x),462,new A.kXk(w),v,null,y.N)},
$S:z+12}
A.kXk.prototype={
$1(d){if(d==null)this.a.a.c.fi(null)},
$S:62}
A.kXj.prototype={
$1(d){var x=this.a
return x.gfq().rZ(A.o5H(x),this.b)},
$S:7}
A.kXh.prototype={
$1(d){return E.mL5(d,null,y.H)},
$S:z+7}
A.kXg.prototype={
$2(d,e){var x=this.a
return x.gfq().rP(new H.a6(new A.kWS(e,x),null),this.b)},
$S:87}
A.kWS.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bUQ(this.b,x,new H.aw(x,y.O))}return x},
$S:10}
A.kXi.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.b1F(C.aE,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===L.es&&t.gjx().length!==0
x=B.b2(B6.uP,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.asX(A.obJ(B_.pG(E.n87(v,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,!1,1040,!1,s)},
$S:z+14}
A.kSz.prototype={
$0(){return A.nmF(this.a)},
$S:0}
A.kTW.prototype={
$1(d){return d.lk()},
$S:z+0}
A.kVM.prototype={
$1(d){var x=this.a.a.c
new A.kUu(d).$1(x.c)
x.W()
return null},
$S:1}
A.kUu.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.kVN.prototype={
$1(d){var x,w=null,v=this.a,u=A.o59(v),t=this.b,s=t.gj6(),r=v.a
if(s===0)t=new D.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new D.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(s).dI(t.gj6())+")"}u=E.jG(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),U.Fy,!1,w,u)
t=v.a.c
s=t.e
r=B.b2(s?A2.eh:Ap.tf,w,w,w,w,w,w,w,w,w,w,w,w,w)
t=t.b.b
x=[u,E.jG(B.d(s?new D.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),r,!1,w,new A.kUt(v))]
return Ad.tH(C.d.gai(x),w,w,8,C.d.gb7(x),4)},
$S:z+16}
A.kUt.prototype={
$0(){return this.a.a.c.pk()},
$S:0}
A.kVO.prototype={
$1(d){var x=this.a.a.c
new A.kUs().$1(x.c)
x.W()
return null},
$S:3}
A.kUs.prototype={
$1(d){return d.a=L.fo},
$S:z+0}
A.kVP.prototype={
$1(d){var x=this.a.a.c
new A.kUr(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.kUr.prototype={
$1(d){return d.d=d.d.e3(B.cs([this.a],y.X))},
$S:z+0}
A.kVQ.prototype={
$1(d){var x=this.a.a.c
new A.kUq(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.kUq.prototype={
$1(d){return d.e=d.e.e3(B.cs([this.a],y.X))},
$S:z+0}
A.kVR.prototype={
$0(){return this.a},
$S:z+17}
A.kVS.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=e.b,r=u.a
s=s-2*r>1040?s-r-1040:r
x=B.aL(u.c,y.l)
w=u.d
v=w.length
if(v===0)x.push(u.e)
else x.push(E.asY(B.d(new D.e(u.f.a.c.b.b).oz(v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t))
v=y.p
return B9.tn(0,t,C.n,t,C.u,t,I.h6,t,t,t,!1,t,C.x,!1,B.a([new F.D1(new B.ag(r,8,s,48+u.b.r.d),new Ba.Oq(B.a([new Bg.oa(B.h(x,C.k,t,C.b,C.j,16,C.c),t),Bh.L2(new A.kUp(w,u.f),w.length,t)],v),t),t)],v))},
$S:z+18}
A.kUp.prototype={
$2(d,e){var x=this.a,w=x[e]
return new A.bmy(e===0,e===x.length-1,A.o4z(this.b,w),new H.aw("task-well-row-"+w.a,y.O))},
$S:z+19}
A.kMW.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.r)
for(x=J.P(e),w=this.b;x.B();)t.push(w[x.gF()])
return E.mL3(new A.kMS(v),t,u)},
$S:z+20}
A.kMS.prototype={
$2(d,e){return E.A7(!1,A6.nK,null,e.e,new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),null)},
$S:z+21}
A.kNj.prototype={
$2(d,e){var x=null
return B.a9(x,x,!1,x,new A.cd7(e,d,x),A9.xr,!1)},
$S:475}
A.kNk.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mG(v.a):x.dz(v)},
$S:0}
A.kNl.prototype={
$0(){var x=this.a,w=this.b
return A.blo(x,w,new A.kN7(x,w,this.c))},
$S:0}
A.kN7.prototype={
$0(){return this.a.a.c.iU(this.b,!this.c.y)},
$S:0}
A.kNm.prototype={
$0(){return A.nmu(this.a,this.b)},
$S:0}
A.kMN.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.kMd.prototype={
$1(d){return d.y},
$S:z+2}
A.kMe.prototype={
$0(){var x=this.a,w=this.b
return A.blo(x,w,new A.kM4(x,w,this.c))},
$S:0}
A.kM4.prototype={
$0(){return this.a.a.c.iU(this.b,!this.c)},
$S:0}
A.kMf.prototype={
$0(){return A.e8l(this.a,this.b)},
$S:0}
A.kMg.prototype={
$0(){return A.nmu(this.a,this.b)},
$S:0}
A.kO3.prototype={
$2(d,e){var x=this.a
return E.XW(E.A7(!1,A6.nK,null,e.e,x,null),x)},
$S:z+23}
A.kTI.prototype={
$0(){var x=null,w=this.a,v=w.a.c.p0(this.b),u=w.gfq(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.mBl(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kTx(w,v))},
$S:0}
A.kTx.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pg(this.b)
x.z=w.giY()
x.W()
return null},
$S:0}
A.kTq.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bl[w]
t.push(new E.Kd(new B.N(D.aX(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.Lo(new A.bhS(v.a,u),u),u,u,u,new A.kT2(d,v),!1,u,!1,!0,1,u,u,u))}return E.XS(t,u)},
$S:z+24}
A.kT2.prototype={
$0(){B.aC(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.kTr.prototype={
$0(){return this.a.a.c.oR(this.b,this.c)},
$S:0}
A.kSh.prototype={
$0(){return A.kOt(this.a)},
$S:8}
A.kQX.prototype={
$1(d){return new Af.fj(new A.kQf(this.a,this.b),null)},
$S:z+25}
A.kQf.prototype={
$2(d,e){return B.h(B.a([new H.a6(new A.kPS(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:126}
A.kPS.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.ab,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gT()
w=e.b/(x==null?C.w:x).a1(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.G)
for(q=y.d,p=0;p<3;++p){o=L.j3[p]
n=new D.e(x.a.c.b.b)
r.push(new E.y7(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.fox(r,u,new A.kPe(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.F)
for(m=y.q,p=0;p<3;++p){o=L.j9[p]
l=new D.e(x.a.c.b.b)
n.push(new E.y7(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.fox(n,u,new A.kPf(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(G.bl[p].a)
l=x.a.c
k=y.N
m=E.mL_(j,j,l.gl0(),r,new A.kPg(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(G.bT[p].a)
return F.bf(I.K,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.mL_(j,j,x.a.c.gkZ(),l,new A.kPi(t,q),n,j,t.d,k),j)],y.p),I.au,C.y,I.K,16,24,j)},
$S:z+5}
A.kPe.prototype={
$1(d){return this.b.$1(new A.kOC(this.a,d))},
$S:z+26}
A.kOC.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kPf.prototype={
$1(d){return this.b.$1(new A.kP3(this.a,d))},
$S:z+41}
A.kP3.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kPg.prototype={
$1(d){return this.b.$1(new A.kP2(this.a,d))},
$S:19}
A.kP2.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kPi.prototype={
$1(d){return this.b.$1(new A.kP1(this.a,d))},
$S:19}
A.kP1.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.kQW.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.asS(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.kQg(w,d)),E.z0(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.kQh(this.a,w,d))],y.p)},
$S:214}
A.kQg.prototype={
$0(){A.nmF(this.a)
this.b.$0()},
$S:0}
A.kQh.prototype={
$0(){var x=this.b.a.c
new A.kPT(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.kPT.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.lFt.prototype={
$2(d,e){var x=null
return F.a5(new B.t(new B.E(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.n,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+28}
A.lMV.prototype={
$1(d){var x=null
return F.a5(this.a.$1(d),C.n,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+29}
A.lMU.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lMW.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.lMP(d,u.e))
if(r==null)r=C.aE
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a5(u.c.$1(d),C.n,t,C.u,t,t,t,t,t,t,!1,C.x)
w=B.a([],y.p)
v=J.cH(r)
if(v.gag(r)>1)C.d.D(w,v.qr(r,v.gag(r)-1))
w.push(E.asS(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.lMt(d)))
if(v.gf8(r))w.push(v.gb7(r))
return E.bBT(w,x,s)},
$S:z+1}
A.lMP.prototype={
$1(d){B.aC(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lMt.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.l9n.prototype={
$0(){return new H.a6(new A.l94(this.a,this.b,this.c),null)},
$S:z+6}
A.l94.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=e.b,m=n>=760,l=y.p,k=B.a([],l),j=this.a,i=this.b
if(m)k.push(F.B(B.a([F.R(j,1),new B.u(280,o,A.nn4(i),o)],l),C.h,o,C.b,C.j,32,o,o))
else C.d.D(k,B.a([j,A.nn4(i)],l))
switch(this.c.a){case 0:n=i.c
n.toString
n=E.cG(n)
x=(n==null?$.cE():n).b
n=i.a.c
w=n.jd(n.Q)
n=i.a.c
v=n.b.e
u=B3.vv(n)
n=i.c
n.toString
n=B.S(n,C.z)
n=n==null?o:n.gT()
t=(n==null?C.w:n).a1(1)
n=i.a.c.b.b
j=new D.e(n).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(n).gna()
r=E.n8b(o,j,o,u.b,o,new D.e(n).pI(w,v),160*C.i.H(t,1,1.6),u.a,s)
s=i.a.c.b.b
q=B.h(B.a([B.d(new D.e(s).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),o,o,o,o,o,o,o,o,o,x.w,o,o,o,o,o),B.d(new D.e(s).aZ(v),o,o,o,o,o,o,o,o,o,x.d,o,o,o,o,o),B.d(new D.e(i.a.c.b.b).pj(w,v),o,o,o,o,o,o,o,o,o,x.f,o,o,o,o,o)],l),C.v,o,C.b,C.j,4,C.c)
s=B.a([],l)
if(t>1.4)C.d.D(s,B.a([B.Q(r,o,o),q],l))
else s.push(F.B(B.a([r,F.R(q,1)],l),C.h,o,C.b,C.j,24,o,o))
if(w>0)s.push(A.o7_(i,i.a.c.Q))
n=A.l4F(i)
s.push(E.z0(!1,B.d(new D.e(i.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),W.ed,!1,o,n))
s=B.h(s,C.k,o,C.b,C.j,12,C.c)
i=A.o6g(i,m)
n=m?F.B(B.a([F.R(s,2),F.R(i,3)],l),C.v,o,C.b,C.j,24,o,o):B.h(B.a([s,i],l),C.k,o,C.b,C.j,24,C.c)
break
case 1:n=m?(n-24)/2:o
p=A.o2P(i)
if(n==null){n=B.a([new Z.hS(A.nln(i),150,8,o),A.nl1(i)],l)
if(p!=null)n.push(p)
n.push(A.nkL(i,220))}else{j=B.aL(A.nln(i),y.l)
if(p!=null)j.push(p)
n=B.a([new Z.hS(j,150,8,o),new Z.hS(B.a([A.nl1(i),A.nkL(i,Math.max(220,n*7/12-42))],l),300,24,o)],l)}n=B.h(n,C.k,o,C.b,C.j,24,C.c)
break
default:n=o}k.push(n)
return B.h(k,C.k,o,C.b,C.j,24,C.c)},
$S:16}
A.l3O.prototype={
$0(){return this.a.a.c.jY(-1)},
$S:0}
A.l3P.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.cG(p)
x=(p==null?$.cE():p).b.r
p=this.b
w=B.bc(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gT()
t=B5.k8(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).pn(q.Q,!0)
return B.d(t<=e.b?p:C.A.ka(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:96}
A.l3m.prototype={
$0(){return this.a.a.c.jY(1)},
$S:0}
A.l2L.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:119}
A.l36.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:89}
A.l9u.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(d*60))},
$S:4}
A.l4P.prototype={
$0(){return A.l3X(this.a)},
$S:8}
A.l4g.prototype={
$1(d){return new A.aQA(this.a.a.c,this.b)},
$S:z+31}
A.l4A.prototype={
$1(d){var x=null
return B.a([E.z0(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),W.ed,!1,x,new A.l47(this.a,d))],y.p)},
$S:202}
A.l47.prototype={
$0(){var x=this.a.gba()
x=x==null?null:x.a.c.oO(x.gcc())
if(x===!0)this.b.$1(!0)},
$S:0}
A.l4Z.prototype={
$0(){return A.l8k(this.a)},
$S:8}
A.l8O.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bBT(B.a([E.asS(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.l8H(d)),E.z0(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.l8I(d))],y.p),x,v)},
$S:z+1}
A.l8H.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.l8I.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.l2E.prototype={
$0(){return this.biN()},
biN(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.lMo(new A.l2v(p,u,r),new A.l2w(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.l2w.prototype={
$1(d){var x=this,w=x.f
return new A.aRS(x.b,x.c,x.d,x.e,new A.l2l(x.a,w),null,w.l("aRS<0>"))},
$S(){return this.f.l("aRS<0>(c)")}}
A.l2l.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.l2v.prototype={
$1(d){var x=null
return B.a([E.z0(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.l2m(this.a,d))],y.p)},
$S(){return this.c.l("Y<b>(~([0?]))")}}
A.l2m.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.l7e.prototype={
$1(d){var x=this.a
new A.l5r(x,d).$0()
x.W()
return null},
$S:z+32}
A.l5r.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.l7g.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).wo(d)},
$S:4}
A.l7h.prototype={
$1(d){var x=this.a
new A.l5q(x,d).$0()
x.W()
return null},
$S:9}
A.l5q.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.l7i.prototype={
$1(d){return d.c},
$S:z+33}
A.l7j.prototype={
$1(d){var x=this.a
new A.l5p(x,d).$0()
x.W()
return null},
$S:z+34}
A.l5p.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.l7k.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:304}
A.l7l.prototype={
$1(d){var x=this.a
new A.l5o(x,d).$0()
x.W()
return null},
$S:3}
A.l5o.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.l7m.prototype={
$1(d){var x=this.a
new A.l5n(x,d).$0()
x.W()
return null},
$S:9}
A.l5n.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.l7n.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.B(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.ab,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:47}
A.jmn.prototype={
$1(d){var x=this.a
x.n(new A.jmf(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jmf.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iuM.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gcc(),p=q.f?q.js(r):C.dI,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.r4(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.n86($.du(),p.v(0,"start"),m,o,l,q.gpQ(),n),E.XS(B.a([new A.bSa(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iui(t),u)],k),u)],k)
x=p.v(0,"end")
if(x!=null)k.push(A.n88(x))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.C)
for(m=y.Y,w=0;w<3;++w){v=G.bl[w]
n.push(new E.y7(v.a,new B.N(D.aX(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.fox(n,o,new A.iuj(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.a3B(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,u,s,u,5,2,!1,new A.iuk(t),u,u,u,u,u))
return B.h(k,C.k,u,C.b,C.f,16,C.c)},
$S:85}
A.iui.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.itR(x,d).$0()
w.W()
return null},
$S:2}
A.itR.prototype={
$0(){return this.a.gcc().c=this.b},
$S:0}
A.iuj.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.itQ(x,d).$0()
w.W()
return null},
$S:1}
A.itQ.prototype={
$0(){return this.a.gcc().d=this.b},
$S:0}
A.iuk.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.itP(x,d).$0()
w.W()
return null},
$S:1}
A.itP.prototype={
$0(){return this.a.gcc().e=this.b},
$S:0}
A.loY.prototype={
$0(){return new H.a6(new A.lnW(this.a),null)},
$S:z+6}
A.lnW.prototype={
$2(b6,b7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2=null,b3="\u060c ",b4=" \xb7 ",b5=B.S(b6,C.z)
b5=b5==null?b2:b5.gT()
x=(b5==null?C.w:b5).a1(1)
w=b7.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===G.ao?b3:b4
b5=this.a
t=b5.a.c.gnR()
s=new D.e(b5.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=y.p
q=B.a([],r)
if(t.length===0)q.push(E.vX(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.o8s(b5,t[o]))
p=b5.a.c.b.b
m=B.d(new D.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
p=n===0?b2:new D.e(p).oa(new B.aV(t,new A.lmO(),B.aM(t).l("aV<1>")).gag(0),t.length)
p=p==null?b2:B.d(p,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
q.push(E.vX(!0,!1,M.fdE,1,b2,new A.lmP(b5),!1,b2,b2,b2,p,m,b2,b2,b2))
l=new A.UC(s,q,AU.iT)
k=b5.a.c.god()
q=new D.e(b5.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
s=B.a([],r)
if(k.length===0)s.push(E.vX(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=H.a_(k,0,y._),n=J.P(p.a),p=p.b,m=new H.a0(n,p),j=y.w,i=y.O;m.B();){h=m.c
h=h>=0?new B.v(p+h,n.gF()):B.M(B.X())
g=h.b
f=g.a
e=f[4]
d=b5.a.c.b.b
a0=D.aX(f[3],d)
d=new D.e(d).nQ(g)
a1=b5.c
a1.toString
a1=B.a2(a1,C.z,j)
a1=a1==null?b2:a1.w
a1=a1==null?b2:a1.gT()
if((a1==null?C.w:a1).a1(1)>=1.5)a1="\n"
else a1=b5.a.c.b.b===G.ao?b3:b4
s.push(new E.Kd(new B.N(a0,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.N(d+a1+b5.a.c.ca(f[4]),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.Lo(new A.bhS(e,b2),new H.aw("today-blocks-lead-"+h.a,i)),b2,b2,b2,b2,!1,b2,!1,!0,2,b2,b2,b2))}s.push(E.vX(!0,!1,M.fdN,1,b2,new A.lmQ(b5),!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
a2=new A.UC(q,s,A1.o9)
a3=b5.a.c.gmX()
s=new D.e(b5.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(a3.length===0)q.push(E.vX(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=a3.length,o=0;o<a3.length;a3.length===p||(0,B.H)(a3),++o){a4=a3[o]
n=b5.a.c.b.b
m=D.aX(a4.b,n)
n=new D.e(n).gct()[B.b7(a4.f)-1]
h=b5.c
h.toString
h=B.a2(h,C.z,j)
h=h==null?b2:h.w
h=h==null?b2:h.gT()
if((h==null?C.w:h).a1(1)>=1.5)h="\n"
else h=b5.a.c.b.b===G.ao?b3:b4
q.push(new E.Kd(new B.N(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.N(n+h+b5.a.c.ca(a4.d),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.Lo(Aj.BQ,new H.aw("today-later-lead-"+a4.a,i)),b2,b2,b2,new A.lmS(b5,a4),!1,b2,!1,!0,2,b2,b2,b2))}a5=new A.UC(s,q,A1.oa)
s=new D.e(b5.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
q=B.a([],r)
for(o=0;o<5;++o){a6=G.bT[o]
p=a6.a
n=b5.a.c
m=n.b.b
j=a6.b
h=D.aX(j,m)
m=D.aX(j,m)
a7=n.jq(p)
A:{if(a7!=null){n=b5.a.c.b.b
n=D.aX(a7.b,n)
break A}n=new D.e(b5.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}q.push(new E.Kd(new B.N(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.N(n,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.a4(!0,new E.XO(2,h,36,b2,new H.aw("today-team-lead-"+p,i)),b2),b2,b2,b2,b2,!1,b2,!1,!0,1,b2,b2,b2))}a8=new A.UC(s,q,A1.n5)
s=b5.a.c.jF(G.iX)
a9=P.lr(new A.lmT(b5,u),b5.a.c.a.e.$0(),s,y.k)
s=new A.lon()
b0=new H.co(A.o8N(b5),b5.w)
b1=new H.co(A.o96(b5),b5.y)
q=b5.a.c.b.b
p=$.du()
n=new D.e(q).gct()[B.b7(p)-1]
m=q===G.ao?b3:b4
p=new D.e(q).hK(p)
q=b5.c
q.toString
q=E.cG(q)
if(q==null)q=$.cE()
q=B.d((n+m+p).toUpperCase(),b2,b2,b2,b2,b2,b2,b2,b2,b2,q.b.w,b2,b2,b2,b2,b2)
p=new D.e(b5.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
m=b5.c
m.toString
m=E.cG(m)
q=B.a([B.h(B.a([q,B.J(b2,b2,b2,B.d(p,b2,b2,b2,b2,b2,b2,b2,b2,b2,(m==null?$.cE():m).b.b,b2,b2,b2,b2,b2),!1,b2,b2,b2,b2,b2,!1,b2,!1,b2,b2,!0,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,C.o,b2)],r),C.v,b2,C.b,C.j,4,C.c)],r)
if(v)C.d.D(q,B.a([X.lN(b2,B.a([new X.fn(b2,b2,B.a([b0,C.an,b1],r))],y.T),A0.nR,T.dB,T.fG),A.o85(b5,l,a8,t.length!==0),F.B(B.a([F.R(s.$1(B.a([a2,a5],r)),1),F.R(a9,1)],r),C.v,b2,C.b,C.j,24,b2,b2)],r))
else C.d.D(q,B.a([b0,b1,B.jp(l,b5.x,b2,b2),a2,a8,a9,a5],r))
return s.$1(q)},
$S:10}
A.lmO.prototype={
$1(d){return d.y},
$S:z+2}
A.lmP.prototype={
$0(){return this.a.bA(G.dd)},
$S:0}
A.lmQ.prototype={
$0(){return this.a.bA(G.fm)},
$S:0}
A.lmS.prototype={
$0(){return this.a.dz(this.b)},
$S:0}
A.lmT.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new D.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fd(j.a.c.z.a[0]))h.push(E.vX(!0,!1,k,1,k,k,!1,k,k,k,k,B.d(new D.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k,k))
for(x=H.a_(j.a.c.z.a[0],0,y.b0),w=J.P(x.a),x=x.b,v=new H.a0(w,x),u=this.b,t=e.b,s=y.O;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.X())
q=r.b
p=q.a
switch(p[1].a){case 0:o=A2.cU
break
case 1:o=AP.lt
break
case 2:o=Ak.yW
break
case 3:o=Bb.kc
break
default:o=k}n=j.a.c
n=new D.e(n.b.b).lf(q,n.d0(p[3]))
m=j.a.c.b.b
l=D.aX(p[4],m)
p=p[0]
t.toString
p=new D.e(m).ph(p,t)
h.push(new E.Kd(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,new B.N(l+u+B.kn(p," "," "),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new A.Lo(new B.c1(o,k,k,k,k,k,k,k,k,k,k,k,k,k),new H.aw("today-feed-lead-"+r.a,s)),k,k,k,k,!1,k,!1,!0,3,k,k,k))}return new A.UC(i,h,Bf.qj)},
$S:z+35}
A.lon.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:63}
A.lgp.prototype={
$3$level(d,e,f){var x=f?T.fG:T.mj
return X.lN(null,B.a([new X.fn(null,null,B.a([d,C.an,e],y.p))],y.T),A0.nR,T.dB,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:176}
A.lia.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.liI.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.cl6(new A.lji(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oe(u)
t.z=s.giY()
t.W()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.lji.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a,l=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),k=o.b,j=B.a([E.asS(B.d(new D.e(k.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,new A.lj6(d))],y.p),i=k.a.c.b.b,h=new D.e(i).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
i=B.d(new D.e(i).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
x=o.c
w=C.i.H(x,1,1.6)
x=x>1.4?3:5
v=B.a([],y.c)
for(u=o.d,t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.H)(u),++r){q=u[r]
p=k.a.c
v.push(new S.bW(D.aX(q.b,p.b.b),n,n,n,n,B.a([p.ca(q.d)],s),n,!0,q.a))}return E.bBT(j,B.J(n,n,n,new A.cFg(v,new A.lj7(d),h,i,!0,52*w*x,n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),l)},
$S:z+1}
A.lj6.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lj7.prototype={
$1(d){var x=B.fL(d.x)
B.aC(this.a,!1).aQ(x)
return null},
$S:z+36}
A.lhO.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.e3(s.a)
x=new D.e(t).or(s)
u=new D.e(u.a.c.b.b).p6(x)
t=w.e
t=w.d?t.cx:t.ch
return new B.i5(B.J(v,v,v,AH.cL(C.F,B.d(x,L.ju,v,v,v,v,v,v,v,v,w.c.b.wZ(t,Am.a4,44,1.1),v,C.U,v,v,v),AI.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.lib.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=D.aX(x.c.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,L.jt,w,w,w,w,w,w,w,w,x.d.d.u(e),w,w,w,w,w)},
$S:348}
A.lic.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lid.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.z0(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Ao.Fz,!1,Ae.hN,s.goE())
s=u.b.length===0
x=s?t:u.c
w=E.jG(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.Fv,!1,Ae.i0,x)
if(u.d)v=Ad.tH(q,t,t,8,w,4)
else{s=s?t:u.c
v=E.z0(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.Fu,!1,t,s)}s=e.d<1/0?C.a8:C.T
return B.h(B.a([new F.at(1,s,u.e,t),v],y.p),C.k,t,C.cQ,C.f,12,C.c)},
$S:16}
A.ll4.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Open tasks",l="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",k="Offene Aufgaben",j="Hours this week",i="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",h="Stunden diese Woche",g=B.S(d,C.z)
g=g==null?n:g.gT()
x=(g==null?C.w:g).a1(1)
w=e.b/x
g=this.a
v=g.a.c
u=new D.e(v.b.b).dI(v.gj9().length)
t=new D.e(g.a.c.b.b).aZ(this.b)
v=g.a.c.b.b
s=B.d(new D.e(v).j(m,l,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=B.d(u,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
q=A.n8d(A3.uT,Ai.xN,s,new A.lkL(g),new D.e(v).j(m,l,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",k)+", "+u,r)
r=B.d(new D.e(v).j(j,i,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",h),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
s=B.d(t,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
p=A.n8d(A4.qS,Ai.xO,r,new A.lkM(g),new D.e(v).j(j,i,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",h)+", "+t,s)
o=new A.dx6(new D.e(v),this.c,w<260,n)
v=y.p
s=B.a([],v)
if(x>=1.5&&w<300)s.push(B.h(B.a([q,p],v),C.k,n,C.b,C.j,4,C.c))
else s.push(new AC.e6(F.B(B.a([F.R(q,1),F.R(p,1)],v),C.k,n,C.b,C.j,4,n,n),n))
if(e.d<1/0)s.push(F.R(o,1))
else s.push(new B.u(n,136*C.i.H(x,1,1.5),o,n))
return B.h(s,C.k,n,C.b,C.j,12,C.c)},
$S:16}
A.lkL.prototype={
$0(){return this.a.bA(G.dd)},
$S:0}
A.lkM.prototype={
$0(){return this.a.bA(G.fm)},
$S:0}
A.lgI.prototype={
$0(){var x=this.b
return this.a.a.c.iU(B.a([x.a],y.s),!x.y)},
$S:0}
A.lgH.prototype={
$2(d,e){var x=null
return B.a9(x,x,!1,x,new A.cd7(e,d,x),A9.xr,!1)},
$S:475}
A.jsV.prototype={
$1(d){return d.a===this.a.c},
$S:104}
A.iYO.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ifQ.prototype={
$2(d,e){var x,w=this,v=null,u=w.b,t=Ac.e_(u.go,-1,C.L,1),s=w.a.c
if(s<=0)s=Be.oB
else{x=e.d
x=new B.h7(C.nx,v,C.at,new B.u(14,C.i.H(x*s,14,x),B.h(B.a([F.R(new B.az(w.c,!0,v,v),1),new B.u(v,3,new B.az(w.d,!0,v,v),v)],y.p),C.k,v,C.b,C.j,0,C.c),v),v)
s=x}return new B.ac(new B.ah(u.d,v,t,C.nx,v,v,v,C.V),C.R,new B.a7(At.bh,v,v,s,v),v)},
$S:243}
A.lBu.prototype={
$1(d){return new E.a3D(d,null)},
$S:z+38}
A.lBd.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bBT(B.a([E.asS(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lAm(d)),E.jG(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lAn(d)),E.z0(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lAo(d))],y.p),u,v)},
$S:z+1}
A.lAm.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lAn.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.lAo.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.lCa.prototype={
$0(){return this.a.bA(this.b)},
$S:0}
A.lzT.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Add entry",g="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",f="\u8a18\u9332\u3092\u8ffd\u52a0",e="Eintrag hinzuf\xfcgen",d="maya",a0="Fieldwork Studio",a1=this.a,a2=a1.a.c
if(!a2.f){x=B.b2(A5.azp,i,i,i,i,i,i,i,i,i,i,i,i,i)
a2=a2.b.b
w=B.d(new D.e(a2).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return A.asX(E.bCc(E.z0(!1,B.d(new D.e(a2).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i,new A.lyY(a1)),x,i,K.dAQ,w),i,!1,1040,!0,i)}a2=B.a([],y.D)
for(x=H.a_(B.a([new B.v(a1.w,O.aF),new B.v(a1.x,O.br),new B.v(a1.y,O.br),new B.v(a1.z,O.aF)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new H.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.X())
t=u.a
s=u.b
u=a1.a.c.b.b
a2.push(new E.a3F(s.a,new D.e(u).gkn()[t].a,new B.N(new D.e(u).gkn()[t].b,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),s.b))}x=a1.a.c
w=x.CW
v=B.a([],y.e)
for(r=0;r<4;++r){u=G.bK[r].a
q=An.r8[u]
p=new D.e(a1.a.c.b.b)
v.push(new E.XQ(new B.c1(q,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)))}u=a1.a.c
q=u.r
p=u.as
o=u.b.b
n=new D.e(o).j(h,g,f,e)
m=new D.e(o).j(h,g,f,e)
n=E.XW(E.A7(!0,W.ed,i,A.l4F(a1),m,i),n)
m=A.l4F(a1)
m=E.z0(!1,B.d(new D.e(o).j(h,g,f,e),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),W.ed,!1,i,m)
u=u.d0(d)
o=B.d(a1.a.c.d0(d),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
l=a1.a.c
k=l.b.b
j=B.d(new D.e(k).j(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
o=E.XS(B.a([E.vX(!0,!1,new B.a4(!0,new E.XO(2,u,36,i,i),i),1,i,new A.lyZ(a1),!1,new D.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")+", "+l.d0(d),!1,i,j,o,i,i,i)],y.p),i)
switch(a1.a.c.r.a){case 0:u=A.o9n(a1)
break
case 1:u=A.o5W(a1)
break
case 2:u=A.o6Q(a1)
break
case 3:u=A.o6D(a1)
break
default:u=i}return E.n8t(new E.b1U(v,q.a,new A.lz_(a1),u,i,!1,M.fga,n,m,o,p==null,i),x.gpS(),w,a2)},
$S:142}
A.lyY.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fg(G.bk)
return null},
$S:0}
A.lz_.prototype={
$1(d){return this.a.bA(G.bK[d])},
$S:2}
A.lyZ.prototype={
$0(){return this.a.bA(G.pe)},
$S:0}
A.ks5.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfG().b,u=new A.ks6(w),t=new A.ks7(v),s=t.$1(C.ad),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ad
break
case 2:q=C.I
break}return E.n80(q,new A.ks2(w,v),r,!1,x,new B.lI(v.b.b,x,x),x,new A.ks3(u),new A.ks4(u),L.ib,s,"Stint")},
$S:z+39}
A.ks6.prototype={
$1(d){var x=this.a
return new A.cfl(x.gfG(),x.e)},
$S:7}
A.ks7.prototype={
$1(d){var x=this.a,w=E.nCb(x.r,x.f,d)
if(x.c){x=w.b
return E.DU(w.ax,w.fx,w.R8,w.w,w.p1,w.y2,w.as,w.p3,w.b9,w.p4,w.cd,w.bT,w.a,w.y1,w.x2,Bl.hK,w.go,w.ah,w.x1,w.cv,w.to,w.Q,w.r,w.y,w.ch,w.U,w.dx,w.f,w.k1,w.fr,w.c0,w.xr,w.cy,w.at,w.z,w.c_,w.fy,w.K,w.bf,w.aB,w.c1,w.e,w.k4,w.cG,w.bF,w.aG,w.cj,w.bk,w.cx,w.d,w.cu,w.rx,w.k3,w.RG,w.bb,w.ry,w.b4,w.b0,w.bm,w.cA,w.p2,w.k2,w.x,w.ay,w.CW,x,w.am,w.id,w.db,w.X,w.ok,w.aA,w.dy,w.bN)}return w},
$S:z+40}
A.ks3.prototype={
$1(d){return B.a([A.mSV(this.a)],y.R)},
$S:149}
A.ks4.prototype={
$1(d){return A.mSV(this.a)},
$S:97}
A.ks2.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gT()
if(q==null)q=C.w}else q=new B.c4(q)
q=r.oX(!0,q)
r=this.a
x=B.ay(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a2(0,new B.cF(C.cX,!u,!1,!1,u,C.aO),new A.ks0(r))}e.toString
return new P.ho(s,B.hm(Bk.Ed(new AR.hv(x,e,t),new A.ks1(r)),q),t)},
$S:z+27}
A.ks1.prototype={
$0(){var x=this.a.e.gba()
return x==null?null:x.ic()},
$S:0}
A.ks0.prototype={
$0(){var x=this.a.e.gba()
return x==null?null:x.hz()},
$S:0}
A.lNH.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:130};(function installTearOffs(){var x=a._instance_0u
x(A.bV6.prototype,"git","cf",4)
var w
x(w=A.bn4.prototype,"gij","hz",3)
x(w,"gis","eo",4)
x(w,"glc","ic",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.j,[A.cFt,A.cFX,A.cFg,A.cFl,A.bSa,A.bmy,A.Lo,A.bhS,A.c_S,A.UC,A.dx6,A.dje,A.e3d])
x(B.da,[A.fnd,A.in3,A.in4,A.ir2,A.ir3,A.inB,A.inC,A.ir4,A.ir5,A.ir6,A.ir8,A.ira,A.irb,A.i1l,A.i14,A.i0S,A.i0T,A.jW3,A.kYM,A.kZ9,A.kYD,A.kXk,A.kXj,A.kXh,A.kXi,A.kTW,A.kVM,A.kUu,A.kVN,A.kVO,A.kUs,A.kVP,A.kUr,A.kVQ,A.kUq,A.kMN,A.kMd,A.kTq,A.kQX,A.kPe,A.kPf,A.kPg,A.kPi,A.kQW,A.kPT,A.lMV,A.lMU,A.lMW,A.lMP,A.l2L,A.l36,A.l9u,A.l4g,A.l4A,A.l8O,A.l2w,A.l2l,A.l2v,A.l7e,A.l7g,A.l7h,A.l7i,A.l7j,A.l7k,A.l7l,A.l7m,A.jmn,A.iui,A.iuj,A.iuk,A.lmO,A.lon,A.lgp,A.lia,A.lji,A.lj7,A.lhO,A.lib,A.jsV,A.lBu,A.lBd,A.lz_,A.ks6,A.ks7,A.ks3,A.ks4,A.lNH])
x(B.dS,[A.foR,A.ir7,A.i1f,A.i10,A.i0L,A.i0J,A.i0K,A.kSz,A.kUt,A.kVR,A.kNk,A.kNl,A.kN7,A.kNm,A.kMe,A.kM4,A.kMf,A.kMg,A.kTI,A.kTx,A.kT2,A.kTr,A.kSh,A.kOC,A.kP3,A.kP2,A.kP1,A.kQg,A.kQh,A.lMt,A.l9n,A.l3O,A.l3m,A.l4P,A.l47,A.l4Z,A.l8H,A.l8I,A.l2E,A.l2m,A.l5r,A.l5q,A.l5p,A.l5o,A.l5n,A.jmf,A.itR,A.itQ,A.itP,A.loY,A.lmP,A.lmQ,A.lmS,A.liI,A.lj6,A.lkL,A.lkM,A.lgI,A.lAm,A.lAn,A.lAo,A.lCa,A.lyY,A.lyZ,A.ks1,A.ks0])
w(A.b1T,B.aG)
x(B.hL,[A.do4,A.cd7])
x(B.k,[A.bUQ,A.aRS,A.aQA,A.bMd,A.cfl])
x(B.l,[A.bV6,A.c2K,A.bVl,A.bn4,A.e39])
x(B.dW,[A.imu,A.imv,A.is8,A.irw,A.ird,A.irc,A.i18,A.kYp,A.kYb,A.kXg,A.kWS,A.kVS,A.kUp,A.kMW,A.kMS,A.kNj,A.kO3,A.kQf,A.kPS,A.lFt,A.l94,A.l3P,A.l7n,A.iuM,A.lnW,A.lmT,A.lic,A.lid,A.ll4,A.lgH,A.iYO,A.ifQ,A.lzT,A.ks5,A.ks2])})()
B.ct(b.typeUniverse,JSON.parse('{"cFt":{"j":[],"b":[]},"cFX":{"j":[],"b":[]},"cFg":{"j":[],"b":[]},"b1T":{"aG":[],"aO":[],"b":[]},"cFl":{"j":[],"b":[]},"do4":{"Z":[]},"bUQ":{"k":[],"b":[]},"bmy":{"j":[],"b":[]},"aRS":{"k":[],"b":[]},"aQA":{"k":[],"b":[]},"bVl":{"l":["aQA"]},"UC":{"j":[],"b":[]},"bn4":{"l":["cfl"]},"bMd":{"k":[],"b":[]},"cfl":{"k":[],"b":[]},"bV6":{"l":["bUQ"]},"bSa":{"j":[],"b":[]},"c2K":{"l":["aRS<1>"]},"Lo":{"j":[],"b":[]},"bhS":{"j":[],"b":[]},"c_S":{"j":[],"b":[]},"cd7":{"Z":[]},"dx6":{"j":[],"b":[]},"dje":{"j":[],"b":[]},"e3d":{"j":[],"b":[]},"e39":{"l":["bMd"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eQ"),k:x("aW"),I:x("e5"),V:x("o<cd>"),Z:x("o<f>"),i:x("o<Kb>"),e:x("o<XQ>"),u:x("o<rk<ep>>"),x:x("o<rk<uc>>"),o:x("o<rk<wG>>"),C:x("o<y7<m>>"),F:x("o<y7<em>>"),G:x("o<y7<en>>"),g:x("o<XV>"),D:x("o<a3F>"),v:x("o<el>"),c:x("o<bW>"),r:x("o<cT>"),P:x("o<er>"),U:x("o<+(dO<l<k>>,jv)>"),R:x("o<d6<@>>"),s:x("o<m>"),T:x("o<fn>"),p:x("o<b>"),n:x("o<r>"),L:x("o<b9?>"),J:x("rk<ep>"),Q:x("rk<uc>"),a:x("rk<wG>"),Y:x("y7<m>"),q:x("y7<em>"),d:x("y7<en>"),f:x("ak<fk>"),z:x("ak<l<k>>"),K:x("ak<bVl>"),t:x("ak<bn4>"),w:x("eS"),W:x("ep"),E:x("cT"),j:x("eD"),b:x("+(dO<l<k>>,jv)"),b0:x("+at,kind,minutes,person,subject(aW,p6,x,m,+(m,m,m,m))"),_:x("+date,end,id,note,project,start(aW,x,m,+(m,m,m,m),m,x)"),cl:x("fY"),aa:x("eg"),N:x("m"),B:x("em"),A:x("en"),m:x("uc"),aG:x("wG"),aF:x("lO<m>"),O:x("aw<m>"),cb:x("aw<m?>"),l:x("b"),aP:x("aH<aD?>"),y:x("y"),bk:x("r"),S:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){M.dAI=new E.b1Y(null,56,12,null)
M.dB1=new E.Kf(null,!0,null,null,null,null,C.G,null,!0,null)
M.fdE=new A.Lo(A3.uT,AV.pw)
M.fdN=new A.Lo(A4.qS,null)
M.fdQ=new A.c_S(!0,8,AQ.kZ)
M.fga=new A.e3d(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"oKQ","nHm",()=>{var w,v,u,t,s=B.a([],B.L("o<oD>"))
for(w=$.mYO(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(P.wy(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["i+W28VdkI8QueyrZJfCBlA1WnP4="]=a.current})($__dart_deferred_initializers__);