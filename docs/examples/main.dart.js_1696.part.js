((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A3,A4,Aj,Ak,Al,Am,Y,H,An,Ao,U,Ap,Aq,Ar,A5,As,At,A6,Au,Av,Aw,V,Ax,A7,W,Ay,A8,A9,Az,A={
nBX(d,e,f,g,h,i){return new A.cMW(f,i,d,g,h,e)},
cMW:function cMW(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
fzy:function fzy(d,e,f){this.a=d
this.b=e
this.c=f},
cNp:function cNp(d,e,f,g){var _=this
_.d=d
_.r=e
_.w=f
_.a=g},
fBa:function fBa(d,e){this.a=d
this.b=e},
cMJ:function cMJ(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.a=j},
b5R:function b5R(d,e,f){this.f=d
this.b=e
this.a=f},
nBS(d){return new A.cMO(d,null)},
cMO:function cMO(d,e){this.d=d
this.a=e},
dwP:function dwP(d,e){this.b=d
this.a=e},
nPA(d){var x,w,v,u,t=R.wf(d.a.c).a,s=t[3],r=t[1],q=t[0],p=t[2]
t=d.a.c.b.b
x=new D.e(t).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
t=new D.e(t).aY(s)
w=new D.e(d.a.c.b.b).mK(s)
v=r===0
u=v?null:new D.e(d.a.c.b.b).aY(Math.abs(r))
v=v?null:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche")
w=A.ndb(u,r>0,v,x,t,w)
t=d.a.c.b.b
x=new D.e(t).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
t=new D.e(t).aY(q)
v=new D.e(d.a.c.b.b).mK(q)
return B.a([w,A.ndb(null,!0,new D.e(d.a.c.b.b).q0(p),x,t,v)],y.g)},
oxO(d){var x,w,v,u=d.a.c.glk().length
A:{if(0===u){x=null
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pk(x.gpB(),u)
x=A.ndb(null,!0,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,x,null)
break A}return x},
nPd(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=R.wd(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glb()
r=E.nBW(t.b,60,0,t.a,p,R.we(s),r,t.c)
return B.h(B.a([E.avn(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),E.fyP(r)],y.p),C.k,x,C.b,C.j,0,C.c)},
nOE(d,e){var x,w,v,u,t,s=null,r="Estimate and actual time",q="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",p="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",o="Gesch\xe4tzte und tats\xe4chliche Zeit",n=d.a.c.b.b,m=new D.e(n).j(r,q,p,o)
n=new D.e(n).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.cM(x)
n=B.d(n,s,s,s,s,s,s,s,s,s,(x==null?$.cL():x).b.f,s,s,s,s,s)
x=d.a.c
w=new D.e(x.b.b).j(r,q,p,o)
x=R.wb(x)
v=d.a.c
u=new D.e(v.b.b).glb()
v=R.wc(v)
t=y.p
u=B.h(B.a([n,E.nC2(new D.e(d.a.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.kgu(d),e,w,v,x,u)],t),C.k,s,C.b,C.j,12,C.c)
return B.h(B.a([E.avn(B.d(m,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),s),E.fyP(u)],t),C.k,s,C.b,C.j,0,C.c)},
oBn(d){var x=null
return B0.vH(B.J(x,x,x,B.tT(C.m,x,d.f,C.dZ,B.uL(),new A.lmq(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lmr(d),y.H)},
oAN(d){return new A.lfK(d)},
nQU(d){var x
d.e.fJ(I.dr)
x=d.a.c
new A.lhc().$1(x.c)
x.W()},
oB7(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.c,i=k.gjo(),h=J.hf(d.a.c.z.a[3])&&j.gng()
k=d.a.c
x=k.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b5D(B.a([E.Zp(E.AK(!1,B.b6(AY.qc,l,l,l,l,l,l,l,l,l,l,l,l,l),l,k.gdV(),x,l),x),d.giB()],v),l,w)
w=d.a.c.b.b
w=B.a([E.nC3(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.ljg(d),new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aI(new A.ljh(d,j),l)],v)
if(j.giZ()>0){k=B.a([],v)
x=j.a
if(x!==L.fn)k.push(E.nBN(B.d(new D.e(d.a.c.b.b).tq(x),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),new A.lji(d),!0))
for(x=j.d,x=x.gaN(x);x.B();){v=x.gF()
k.push(new E.avh(new B.N(d.a.c.c7(v),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),!0,new A.ljj(d,v),l))}for(x=j.e,x=x.gaN(x);x.B();){v=x.gF()
k.push(new E.avh(new B.N(d.a.c.cZ(v),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),!0,new A.ljk(d,v),l))}w.push(Ag.hX(k,I.av,C.w,8,8))}if(d.a.c.e)w.push(A.ozF(d))
k=B.b6(h?Aq.zi:U.FX,l,l,l,l,l,l,l,l,l,l,l,l,l)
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
if(h){p=A.oAN(d)
x.toString
p=E.jX(B.d(new D.e(r.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,!1,l,p)
r=p}else r=l
o=E.bH0(r,k,q,K.TY,v)
x.toString
if(t.y!==L.eq){k=B.aL(w,y.l)
k.push(d.jR(new A.ljl(o)))
return E.nd8(A.avm(B.h(k,C.k,l,C.b,C.j,16,C.c),l,!1,1040,!0,u),t.gdV())}k=d.c
k.toString
n=B.a2(k,l,y.w).w
k=n.a.a
if(k>=1024)m=32
else m=k>=600?24:16
k=d.a.c
return E.nd8(A.avm(new H.a5(new A.ljm(m,n,w,i,o,d),l),l,!0,1040,!1,u),k.gdV())},
ozF(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nQn(d,V.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.ndd(B.d(new D.e(m.b.b).or(V.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,K.aDj),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bd(I.L,B.a([m,E.avg(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.goq())],w),I.ax,C.w,I.L,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.aF,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mz(o)
q.D(0,r.d)
r=new V.lD(q,u).gag(0)===0?p:s.d
v.push(new E.Dc(K.b55,r,new B.N(s.a,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,s.x,!1,p))}return B.h(B.a([x,E.nde(v,!1,new A.l9z(d,n),m)],w),C.k,p,C.b,C.j,8,C.c)},
ozU(d,e){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cu([p],o),m=d.a.c
if(m.e)x=V.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
if(o.e){o=d.c
o.toString
o=E.cM(o)
if(o==null)o=$.cL()
o=new A.Ml(E.fBA(x,new A.la1(),K.aax,C.n,q,o),q)}else o=new E.Zh(2,o.cZ(e.e),36,q,q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c7(e.d)
v=d.a.c.b.b
u=v===G.ao?"\u060c ":" \xb7 "
t=E.wJ(!0,!1,new B.a6(!0,o,q),3,4,new A.la2(d,e),x,q,!1,q,B.d(m+u+new D.e(v).hK(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),w,q,q,q)
if(d.a.c.e)t=new B.cV(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=d.c
o.toString
o=E.cM(o)
s=(o==null?$.cL():o).a.x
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
v=B.a([F.R(E.nC7(t,B.a([new Ah.ej(w,q,new A.la3(d,n,e),!1,q),new Ah.ej(new D.e(v.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.la5(d,n),!0,q)],y.P)),1)],y.p)
if(!d.a.c.e)v.push(new B.n(AX.mj,A.oA2(d,n,p),q))
return A7.lr(q,F.D(v,C.h,q,C.b,C.j,0,q,q),o,q,C.dt,q,C.fS,q,q,q,q,q,q,q,q)},
nQn(d,e){var x,w,v,u=null,t=e.gf8(e)&&J.n8(d.a.c.z.a[3],new A.l9q(e)).cK(0,new A.l8R()),s=d.a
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
return B.a([new A0.cW(x,u,u,new A.l8S(d,e,t),u,u,u,u,!1,!1),new A0.cW(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,new A.l8T(d,e),u,u,u,u,!1,!1),new A0.cW(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,new A.l8U(d,e),u,u,u,u,!0,!1)],y.r)},
oA2(d,e,f){var x,w="Task actions",v="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",u="Aufgabenaktionen",t=A.nQn(d,e),s=d.a.c.b.b,r=new D.e(s).j(w,v,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",u),q=s===G.ao?"\u060c ":" \xb7 "
s=new D.e(s).j(w,v,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",u)
x=B.aL(B.fm(t,0,B.jc(2,"count",y.S),B.aN(t).c),y.E)
x.push(AW.HN)
x.push(C.d.gb6(t))
return E.nd5(new A.laM(r+q+f),x,s)},
bq2(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bq2=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cI(),$async$bq2)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bq2,w)},
nQI(d,e){return A.bq2(d,e,new A.lgY(d,e))},
ejF(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ejF=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mbV(null,new A.lgF(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ejF)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bq2(d,e,new A.lgm(d,e,u)),$async$ejF)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ejF,w)},
lbi(d){return A.oAf(d)},
oAf(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$lbi=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.mbV(new A.le4(u,d),new A.ldN(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lbi)
case 2:return B.ap(null,w)}})
return B.aq($async$lbi,w)},
oAw(d){return new A.lfq(d)},
oHn(d){return new H.a5(new A.m4M(d),null)},
mbV(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mcu(x,i))
if(v==null)v=C.aD
return E.nov(new A.mcv(e),g,v,w,i)}return E.csr(new A.mcw(d,h,e,f,i),g,i)},
oCk(d){var x,w,v,u,t,s=null,r="Zeiterfassung",q=d.a.c,p=q.w,o=new D.e(q.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),n=B.a([],y.o)
for(x=y.a,w=0;w<2;++w){v=AJ.eL[w]
u=new D.e(d.a.c.b.b)
n.push(new E.rB(v,new B.N([u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),x))}t=E.ndc(q.gV8(),o,n,p,y.aG)
q=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
q=E.b5D(B.a([d.giB()],y.p),s,q)
return A.avm(d.jR(new A.lyF(t,d,p)),s,!1,1136,!0,q)},
nRl(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qj(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Zp(E.AK(!1,B.b6(B1.r9,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lsE(d),x,v),x)
w=F.R(B.J(v,v,v,new B.a6(!0,new H.a5(new A.lsF(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.D(B.a([x,w,E.Zp(E.AK(!1,B.b6(B2.r8,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lsc(d),u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
oBI(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.mp(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gR()
x=(a0==null?C.x:a0).a_(1)>=1.6
if(a2.length===0)return E.bH0(d,Av.tA,d,K.TY,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pv(a1,a4)
w=y.p
v=B.a([],w)
for(u=a3.a.c.nl(a1),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a3.a.c.b.b).nk(r)
p=a3.a.c
p=new D.e(p.b.b).aY(p.hp(a1)[B.b5(r)-1])
o=B.a([],w)
for(n=C.d.gaN(a2),m=new B.mb(n,new A.lrw(r));m.B();){l=n.gF().a
k=l[4]
j=a3.a.c.b.b
i=D.aW(l[3],j)
j=new D.e(j).fN(l[5])
h=new D.e(a3.a.c.b.b).fN(l[1])
g=a3.a.c
f=g.b.b===G.ao?"\u060c ":" \xb7 "
g=g.c7(l[4])
e=x?"\n"+new D.e(a3.a.c.b.b).aY(l[1]-l[5]):""
l=x?d:new B.N(new D.e(a3.a.c.b.b).aY(l[1]-l[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.L6(new B.N(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),4,new B.N(j+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new A.Ml(new A.bmq(k,d),d),d,l,d,d,!1,d,!1,!0,4,d,d,d))}v.push(new E.a52(r,new B.N(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,d))}return E.nBJ(v,a0,Bd.dF,!0,new A.lrx(a3,a1),y.k)},
oCu(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Hours logged",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",k="\u8a18\u9332\u3057\u305f\u6642\u9593",j="Erfasste Stunden",i=y.k,h=J.kz(7,i)
for(x=0;x<7;++x)h[x]=B.U(B.an(e),B.aw(e),B.aG(e)+x,0,0,0,0)
w=d.a.c.hp(e)
v=y.s
u=B.a([],v)
for(i=H.a_(h,0,i),t=J.P(i.a),i=i.b,s=new H.a0(t,i);s.B();){r=s.c
r=r>=0?new B.v(i+r,t.gF()):B.M(B.Y())
q=d.a.c.b.b
u.push(new D.e(q).gcs()[B.b5(r.b)-1]+" "+new D.e(q).aY(w[r.a]))}i=d.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
i=(i==null?C.x:i).a_(12)
t=d.a.c.b.b
s=new D.e(t).j(m,l,k,j)
t=C.d.aD(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=h[p]
u=d.a.c.b.b
v.push(u===G.ao?G.ce[B.b5(o)-1]:new D.e(u).gcs()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(m,l,k,j)
r=B.a([],y.n)
for(p=0;p<7;++p)r.push(w[p]/60)
u=B.a([new E.L4(u,r)],y.i)
r=new D.e(d.a.c.b.b).j(m,l,k,j)
return B.J(n,n,n,new B.a6(!0,E.nBL(180*C.i.G(i/12,1,1.6),v,r,u,new A.lyM(d)),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,t)},
lsP(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lsP=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.K)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mbV(new A.lt9(u,d),new A.lta(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lsP)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n2U(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$lsP,w)},
ltA(d){return new A.ltM(d)},
oBS(d){return new A.ltW(d)},
lxv(d){var x=0,w=B.ar(y.H),v
var $async$lxv=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.csr(new A.ly1(d),v,y.y),$async$lxv)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fc(G.bj)}return B.ap(null,w)}})
return B.aq($async$lxv,w)},
lqD(d,e,f,g,h,i,j){var x=null
return E.wJ(!0,!1,x,1,x,new A.lro(i,d,e,h,f,g,j),!1,x,x,x,x,B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,B.d(f.$1(i),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
oC6(d){var x,w,v,u,t,s,r,q,p=null,o="Fieldwork Studio",n="Weekly target",m="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",l="Wochenziel",k=d.a.c,j=k.b,i=B.d(new D.e(j.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
k=k.cZ("maya")
x=B.d(d.a.c.cZ("maya"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=d.a.c.b.b
x=E.wJ(!0,!1,new B.a6(!0,new E.Zh(2,k,36,p,p),p),1,p,p,!1,p,p,p,B.d(new D.e(w).j(o,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",o),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x,p,p,p)
w=B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
k=y.p
v=E.Zl(B.a([x,E.wJ(!0,!0,B4.G5,1,p,A.oBS(d),!1,p,!1,p,p,w,p,p,p)],k),i)
i=d.a.c.b.b
w=B.d(new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
i=A.lqD(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gCU(),new A.lww(j),L.ix,j.a,y.h)
x=new D.e(d.a.c.b.b).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
u=j.d
if(u==null)u=0
t=E.Zl(B.a([i,A.lqD(d,x,new A.lwx(d),new A.lwy(j),Bi.xq,u,y.bk),A.lqD(d,new D.e(d.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lwA(),new A.lwB(j),G.i9,j.b,y.aa),A.lqD(d,new D.e(d.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.lwC(d),new A.lwD(j),Bj.GT,j.c,y.y)],k),w)
w=d.a.c.b.b
u=B.d(new D.e(w).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=B.d(new D.e(w).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
i=B.a([B.d(N.et()?"Cmd":"Ctrl",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),B.d("K",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)],k)
i=E.wJ(!0,!1,p,1,p,p,!1,p,p,p,p,w,new E.b5V(p,i,N.et()?"Command K":"Control K",p),p,p)
x=B.d(new D.e(d.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=B.a([B.d(N.et()?"Cmd":"Ctrl",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),B.d("S",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)],k)
s=E.Zl(B.a([i,E.wJ(!0,!1,p,1,p,p,!1,p,p,p,p,x,new E.b5V(p,w,N.et()?"Command S":"Control S",p),p,p)],k),u)
i=d.a.c.b.b
x=E.avn(B.d(new D.e(i).j(n,m,"\u9031\u306e\u76ee\u6a19\u6642\u9593",l),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p)
w=j.e
u=new D.e(i).gn7()
r=B.h(B.a([x,E.nC1(p,5,60,5,new A.lwE(j),new D.e(i).j(n,m,"\u9031\u306e\u76ee\u6a19\u6642\u9593",l),w/60,u)],k),C.k,p,C.b,C.j,0,C.c)
u=d.a.c.b.b
w=B.d(new D.e(u).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
q=E.Zl(B.a([E.wJ(!0,!1,Ay.xb,1,8,p,!1,p,p,p,p,B.d(new D.e(u).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p,p)],k),w)
w=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
return A.avm(new H.a5(new A.lwF(v,r,q,t,s,d),p),p,!1,1136,!0,E.b5D(B.a([d.giB()],k),p,w))},
oEP(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.x:x).a_(1)>=1.5)x="\n"
else x=d.a.c.b.b===G.ao?"\u060c ":" \xb7 "
return x},
oEX(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b5D(B.a([E.Zp(E.AK(!1,B.b6(AT.ow,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.gip(),w,x),w),new H.cp(d.giB(),d.z)],y.p),x,v)
return A.avm(d.jR(new A.lOE(d)),x,!1,1136,!0,v)},
oDA(d,e,f,g){var x=null,w=new A.lFN()
return B.h(B.a([w.$2(E.avn(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),E.avn(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)),w.$3$level(B.iy(e.blj(),d.x,x,x),f.blj(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oEk(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jk("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj7()
v=B.aN(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lHE(k),v),v.l("b7.E"))
w=d.c
w.toString
w=E.cM(w)
t=(w==null?$.cL():w).a
w=d.c
w.toString
w=E.cM(w)
s=(w==null?$.cL():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?m:w.gR()
q=(w==null?C.x:w).a_(1)
w=new A.lHe(d,k,s,x,t)
v=C.i.G(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.cx:t.ch
n=y.p
o=F.D(B.a([new A.c6o(x,8*v,AO.nz),new F.at(1,C.R,B.d(p.toUpperCase(),AP.m9,m,m,m,m,m,m,m,m,s.w.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=j==null?m:j.a
p=d.c
p.toString
p=Q.bS(p)!==O.ab?C.ac:AH.ir
v=B.a([o,Q.fn(new A.lHF(x,d,j,s),m,C.dt,p,new H.ay(v,y.cb),m,new B.k4(t.ch,t.ay),y.d1)],n)
if(x)v.push(B.d(d.a.c.c7(j.d)+A.oEP(d)+new D.e(d.a.c.b.b).os(k.a),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))
else{if(r!=null){p=r.a
p=p[1]===G.ld&&p[3]==="maya"}else p=!1
if(p){p=d.a.c
v.push(B.d(new D.e(p.b.b).l5(r,p.cZ(r.a[3])),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))}else if(u.length===0)v.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))}v=B.h(v,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.e.$0())
else{l=p.c.jv(C.eJ)
l=P.ll(new A.lHG(w),d.a.c.a.e.$0(),l,y.k)}return new H.a5(new A.lHH(d,u,new A.lId(x,d,q,u),x,E.pK(m,m,B.h(B.a([v,l],n),C.k,m,C.cU,C.j,8,C.c),!0,AL.lc,m,I.b3,!0,m,m)),L.iN)},
oEG(d){var x=$.dp(),w=B.U(B.an(x),B.aw(x),B.aG(x)+(1-B.b5(x)),0,0,0,0)
return new H.a5(new A.lKx(d,d.a.c.jc(w),d.a.c.hp(w)),null)},
oDZ(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.z.a[4]
l=l==null?n:l.b
x=e.a
w=l===x
v=m.c7(e.d)
m=d.a.c.b.b
u=D.aW(e.b,m)
l=y.O
t=e.y
s=B.d(u,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=B.d(v,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
q=u+", "+v
m=w?q+", "+new D.e(m).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):q
if(t){q=d.c
q.toString
q=E.cM(q)
q=Bm.eq(n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,Bn.aS,n,new B.aJ(B.dk(n,n,(q==null?$.cL():q).a.ch,n,C.kj,n,n,n,n,n,n,n,n,n,n,n,n,!0,n,n,n,n,n,n,n,n),y.aP))}else q=n
p=d.c
p.toString
p=E.cM(p)
if(p==null)p=$.cL()
p=E.fBA(t,new A.lG6(),K.aax,C.n,n,p)
o=w?M.fqq:n
return new B.cV(B.J(n,n,t,E.wJ(!0,!1,new B.a6(!0,new A.Ml(p,new H.ay("today-plan-lead-"+x,l)),n),1,n,new A.lG7(d,e),!1,m,!1,q,r,s,o,n,n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),new H.ay("plan-"+x,l))},
mZP(d){var x=0,w=B.ar(y.l),v
var $async$mZP=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o31(),$async$mZP)
case 3:v=new A.bRz(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mZP,w)},
nll(d){return AA.zH(new A.mdj(d),C.ac,null,C.ac,y.H)},
c05:function c05(d,e,f){this.c=d
this.d=e
this.a=f},
c0n:function c0n(){var _=this
_.e=_.d=$
_.c=_.a=null},
iEY:function iEY(d){this.a=d},
iEZ:function iEZ(d){this.a=d},
iFz:function iFz(d){this.a=d},
iFA:function iFA(d){this.a=d},
iKX:function iKX(d){this.a=d},
iKi:function iKi(d,e){this.a=d
this.b=e},
iGH:function iGH(d){this.a=d},
iK1:function iK1(d,e){this.a=d
this.b=e},
iK2:function iK2(d,e){this.a=d
this.b=e},
iGG:function iGG(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iG9:function iG9(d,e){this.a=d
this.b=e},
iGa:function iGa(d,e){this.a=d
this.b=e},
iK3:function iK3(d,e){this.a=d
this.b=e},
iK4:function iK4(d,e){this.a=d
this.b=e},
iGB:function iGB(d,e){this.a=d
this.b=e},
iGC:function iGC(d,e){this.a=d
this.b=e},
iGD:function iGD(d,e){this.a=d
this.b=e},
iGE:function iGE(d,e){this.a=d
this.b=e},
iGF:function iGF(d){this.a=d},
bYn:function bYn(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
iiW:function iiW(d,e){this.a=d
this.b=e},
ij1:function ij1(d,e){this.a=d
this.b=e},
iiP:function iiP(d,e){this.a=d
this.b=e},
iiL:function iiL(d,e){this.a=d
this.b=e},
iiH:function iiH(d,e){this.a=d
this.b=e},
iiy:function iiy(d,e){this.a=d
this.b=e},
iir:function iir(d,e){this.a=d
this.b=e},
iiz:function iiz(d,e,f){this.a=d
this.b=e
this.c=f},
iip:function iip(d){this.a=d},
iiq:function iiq(d,e){this.a=d
this.b=e},
kgu:function kgu(d){this.a=d},
lmr:function lmr(d){this.a=d},
lmq:function lmq(d){this.a=d},
lmh:function lmh(d){this.a=d},
lm2:function lm2(d){this.a=d},
llO:function llO(d){this.a=d},
lkW:function lkW(d){this.a=d},
lkV:function lkV(d,e){this.a=d
this.b=e},
lkT:function lkT(){},
lkR:function lkR(d,e){this.a=d
this.b=e},
lko:function lko(d,e){this.a=d
this.b=e},
lkU:function lkU(d){this.a=d},
lfK:function lfK(d){this.a=d},
lhc:function lhc(){},
ljg:function ljg(d){this.a=d},
lhS:function lhS(d){this.a=d},
ljh:function ljh(d,e){this.a=d
this.b=e},
lhR:function lhR(d){this.a=d},
lji:function lji(d){this.a=d},
lhQ:function lhQ(){},
ljj:function ljj(d,e){this.a=d
this.b=e},
lhP:function lhP(d){this.a=d},
ljk:function ljk(d,e){this.a=d
this.b=e},
lhN:function lhN(d){this.a=d},
ljl:function ljl(d){this.a=d},
ljm:function ljm(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lhM:function lhM(d,e){this.a=d
this.b=e},
l9z:function l9z(d,e){this.a=d
this.b=e},
l9v:function l9v(d){this.a=d},
la1:function la1(){},
la2:function la2(d,e){this.a=d
this.b=e},
la3:function la3(d,e,f){this.a=d
this.b=e
this.c=f},
l9M:function l9M(d,e,f){this.a=d
this.b=e
this.c=f},
la5:function la5(d,e){this.a=d
this.b=e},
l9q:function l9q(d){this.a=d},
l8R:function l8R(){},
l8S:function l8S(d,e,f){this.a=d
this.b=e
this.c=f},
l8I:function l8I(d,e,f){this.a=d
this.b=e
this.c=f},
l8T:function l8T(d,e){this.a=d
this.b=e},
l8U:function l8U(d,e){this.a=d
this.b=e},
laM:function laM(d){this.a=d},
lgY:function lgY(d,e){this.a=d
this.b=e},
lgM:function lgM(d,e){this.a=d
this.b=e},
lgF:function lgF(d){this.a=d},
lgd:function lgd(d,e){this.a=d
this.b=e},
lgm:function lgm(d,e,f){this.a=d
this.b=e
this.c=f},
lfq:function lfq(d){this.a=d},
ldN:function ldN(d,e){this.a=d
this.b=e},
ldk:function ldk(d,e){this.a=d
this.b=e},
lcV:function lcV(d,e,f){this.a=d
this.b=e
this.c=f},
lca:function lca(d,e){this.a=d
this.b=e},
lbr:function lbr(d,e){this.a=d
this.b=e},
lcb:function lcb(d,e){this.a=d
this.b=e},
lbT:function lbT(d,e){this.a=d
this.b=e},
lcc:function lcc(d,e){this.a=d
this.b=e},
lbS:function lbS(d,e){this.a=d
this.b=e},
lcd:function lcd(d,e){this.a=d
this.b=e},
lbR:function lbR(d,e){this.a=d
this.b=e},
le4:function le4(d,e){this.a=d
this.b=e},
ldl:function ldl(d,e){this.a=d
this.b=e},
ldm:function ldm(d,e,f){this.a=d
this.b=e
this.c=f},
lcW:function lcW(d){this.a=d},
m4M:function m4M(d){this.a=d},
brf:function brf(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
mcv:function mcv(d){this.a=d},
mcu:function mcu(d,e){this.a=d
this.b=e},
mcw:function mcw(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mc0:function mc0(d,e){this.a=d
this.b=e},
mc1:function mc1(d){this.a=d},
lyF:function lyF(d,e,f){this.a=d
this.b=e
this.c=f},
lym:function lym(d,e,f){this.a=d
this.b=e
this.c=f},
lsE:function lsE(d){this.a=d},
lsF:function lsF(d,e){this.a=d
this.b=e},
lsc:function lsc(d){this.a=d},
lrx:function lrx(d,e){this.a=d
this.b=e},
lrw:function lrw(d){this.a=d},
lyM:function lyM(d){this.a=d},
ltM:function ltM(d){this.a=d},
lta:function lta(d,e){this.a=d
this.b=e},
lt9:function lt9(d,e){this.a=d
this.b=e},
lt0:function lt0(d,e){this.a=d
this.b=e},
ltW:function ltW(d){this.a=d},
ly1:function ly1(d){this.a=d},
lxW:function lxW(d){this.a=d},
lxE:function lxE(d){this.a=d},
lro:function lro(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lrh:function lrh(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lr4:function lr4(d,e){this.a=d
this.b=e},
lrg:function lrg(d,e,f){this.a=d
this.b=e
this.c=f},
lqR:function lqR(d,e){this.a=d
this.b=e},
lww:function lww(d){this.a=d},
lut:function lut(d,e){this.a=d
this.b=e},
lwx:function lwx(d){this.a=d},
lwy:function lwy(d){this.a=d},
lus:function lus(d,e){this.a=d
this.b=e},
lwA:function lwA(){},
lwB:function lwB(d){this.a=d},
luq:function luq(d,e){this.a=d
this.b=e},
lwC:function lwC(d){this.a=d},
lwD:function lwD(d){this.a=d},
lup:function lup(d,e){this.a=d
this.b=e},
lwE:function lwE(d){this.a=d},
luo:function luo(d,e){this.a=d
this.b=e},
lwF:function lwF(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aVs:function aVs(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c9p:function c9p(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jGP:function jGP(d){this.a=d},
jGG:function jGG(d,e){this.a=d
this.b=e},
aU7:function aU7(d,e){this.c=d
this.a=e},
c0C:function c0C(){this.d=$
this.c=this.a=null},
iNI:function iNI(d){this.a=d},
iNd:function iNd(d){this.a=d},
iMJ:function iMJ(d,e){this.a=d
this.b=e},
iNe:function iNe(d){this.a=d},
iMI:function iMI(d,e){this.a=d
this.b=e},
iNf:function iNf(d){this.a=d},
iMH:function iMH(d,e){this.a=d
this.b=e},
lOE:function lOE(d){this.a=d},
lNB:function lNB(d){this.a=d},
lMs:function lMs(){},
lMt:function lMt(d){this.a=d},
lMu:function lMu(d){this.a=d},
lMw:function lMw(d,e){this.a=d
this.b=e},
lMx:function lMx(d,e){this.a=d
this.b=e},
lO2:function lO2(){},
lFN:function lFN(){},
lHE:function lHE(d){this.a=d},
lId:function lId(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lIP:function lIP(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lIB:function lIB(d){this.a=d},
lIC:function lIC(d){this.a=d},
lHe:function lHe(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lHF:function lHF(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHG:function lHG(d){this.a=d},
lHH:function lHH(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lKx:function lKx(d,e,f){this.a=d
this.b=e
this.c=f},
lKm:function lKm(d){this.a=d},
lKn:function lKn(d){this.a=d},
lG7:function lG7(d,e){this.a=d
this.b=e},
lG6:function lG6(){},
Ml:function Ml(d,e){this.c=d
this.a=e},
bmq:function bmq(d,e){this.c=d
this.a=e},
jNC:function jNC(d){this.a=d},
c6o:function c6o(d,e,f){this.c=d
this.d=e
this.a=f},
ckd:function ckd(d,e,f){this.b=d
this.c=e
this.a=f},
VR:function VR(d,e,f){this.c=d
this.d=e
this.a=f},
dGj:function dGj(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
jhC:function jhC(){},
drM:function drM(d,e,f){this.c=d
this.d=e
this.a=f},
ixT:function ixT(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
brO:function brO(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m0I:function m0I(){},
m0q:function m0q(d){this.a=d},
m_x:function m_x(d){this.a=d},
m_y:function m_y(d){this.a=d},
m_z:function m_z(d){this.a=d},
m17:function m17(d,e){this.a=d
this.b=e},
m_1:function m_1(d){this.a=d},
lZ4:function lZ4(d){this.a=d},
lZ6:function lZ6(d){this.a=d},
lZ5:function lZ5(d){this.a=d},
eee:function eee(d){this.a=d},
bRz:function bRz(d,e){this.c=d
this.a=e},
eea:function eea(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kP8:function kP8(d){this.a=d},
kP9:function kP9(d){this.a=d},
kPa:function kPa(d){this.a=d},
kP6:function kP6(d){this.a=d},
kP7:function kP7(d){this.a=d},
kP5:function kP5(d,e){this.a=d
this.b=e},
kP4:function kP4(d){this.a=d},
kP3:function kP3(d){this.a=d},
mdj:function mdj(d){this.a=d},
cmy:function cmy(d,e){this.c=d
this.a=e},
avm(d,e,f,g,h,i){return new E.SJ(d,i,e,h,f,g,null)},
ndb(d,e,f,g,h,i){return new E.Zo(g,h,i,d,e,null,f,null)}},M,E,K,AA,D,P,AB,Aa,L,AC,AD,N,Z,AE,Ab,AF,S,G,AG,AH,AI,R,AJ,Ac,AK,Ad,A_,AL,AM,AN,AO,AP,Ae,AQ,Q,AR,AS,X,T,AT,AU,AV,Af,A0,AW,AX,Ag,AY,AZ,O,F,I,B_,B0,B1,B2,B3,B4,B5,B6,B7,B8,B9,Ba,Bb,Bc,Ah,Bd,Be,A1,Ai,A2,Bf,Bg,Bh,Bi,Bj,Bk,Bl,Bm,Bn
J=c[1]
B=c[0]
C=c[2]
A3=c[1054]
A4=c[1055]
Aj=c[1056]
Ak=c[1057]
Al=c[372]
Am=c[1066]
Y=c[615]
H=c[362]
An=c[1065]
Ao=c[1073]
U=c[1070]
Ap=c[1071]
Aq=c[1075]
Ar=c[1062]
A5=c[1069]
As=c[1121]
At=c[409]
A6=c[793]
Au=c[1068]
Av=c[1079]
Aw=c[457]
V=c[361]
Ax=c[1027]
A7=c[184]
W=c[420]
Ay=c[739]
A8=c[599]
A9=c[1122]
Az=c[530]
A=a.updateHolder(c[43],A)
M=c[1120]
E=c[70]
K=c[810]
AA=c[355]
D=c[246]
P=c[241]
AB=c[185]
Aa=c[307]
L=c[991]
AC=c[732]
AD=c[326]
N=c[192]
Z=c[280]
AE=c[387]
Ab=c[453]
AF=c[222]
S=c[331]
G=c[988]
AG=c[563]
AH=c[652]
AI=c[353]
R=c[221]
AJ=c[994]
Ac=c[285]
AK=c[993]
Ad=c[178]
A_=c[211]
AL=c[1023]
AM=c[693]
AN=c[356]
AO=c[1020]
AP=c[1021]
Ae=c[1022]
AQ=c[750]
Q=c[348]
AR=c[999]
AS=c[171]
X=c[330]
T=c[373]
AT=c[1019]
AU=c[997]
AV=c[1044]
Af=c[255]
A0=c[264]
AW=c[1012]
AX=c[625]
Ag=c[315]
AY=c[1011]
AZ=c[210]
O=c[365]
F=c[360]
I=c[382]
B_=c[276]
B0=c[237]
B1=c[1015]
B2=c[1016]
B3=c[229]
B4=c[1018]
B5=c[202]
B6=c[1007]
B7=c[1008]
B8=c[380]
B9=c[320]
Ba=c[162]
Bb=c[1032]
Bc=c[1024]
Ah=c[273]
Bd=c[638]
Be=c[865]
A1=c[1040]
Ai=c[1043]
A2=c[1041]
Bf=c[1042]
Bg=c[219]
Bh=c[163]
Bi=c[1046]
Bj=c[1047]
Bk=c[173]
Bl=c[1002]
Bm=c[311]
Bn=c[384]
A.cMW.prototype={
h(d){var x,w,v=null,u=E.cM(d)
if(u==null)u=$.cL()
x=B.S(d,C.jk)
x=x==null?v:x.as
w=E.K0(B.a([null,u.as],y.L))
return Q.bC(v,!1,new A.fzy(this,u,x!==!0),v,v,!0,v,!0,v,v,!1,v,!0,C.r,!1,w,v,v,this.f,v,O.ad,!1,v,this.r,v,v,v,v)}}
A.cNp.prototype={
h(d){var x=this,w=null,v=x.w,u=x.r,t=E.cM(d)
t=(t==null?$.cL():t).bo
return new B.cV(B.J(w,w,w,new A.b5R(u,E.wJ(!0,!1,w,1,w,new A.fBa(x,v),!1,w,!1,t,w,x.d,new B.a6(!0,E.nC8(v,w,u),w),w,w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,C.o,w),w)}}
A.cMJ.prototype={
h(d){var x,w=this,v=E.cM(d)
if(v==null)v=$.cL()
x=E.cM(d)
x=B.a([null,(x==null?$.cL():x).y1],y.L)
return E.nd6(E.uc(new Aa.w(x,C.n),E.nX2(!0,w.d,w.r,w.f,w.x,w.e)),v.y1)}}
A.b5R.prototype={
aV(d){return d.f!==this.f}}
A.cMO.prototype={
h(d){var x,w,v,u,t,s,r=null,q=E.cM(d)
if(q==null)q=$.cL()
x=q.b.f
w=this.d
v=w.length===0?r:B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
if(v==null)return C.an
u=x.r
if(u==null)u=14
t=x.as
if(t==null)t=1
s=q.a.cy
return new B.n(AG.ei,B.J(r,r,r,F.D(B.a([new B.u(r,u*t,B.Q(B.a9(E.mT(d,Az.dw,s,16),r,!1,r,new A.dwP(s,r),C.r,!1),r,r),r),Ab.aE,F.R(E.mf(v,r,r,x.u(s),r),1)],y.p),C.v,r,C.b,C.j,0,r,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),r)}}
A.dwP.prototype={
J(d,e){var x,w,v=e.d8(C.J),u=e.gaG()
$.B()
x=B.F()
w=this.b
x.r=w.C(w.a*0.45).gt()
x.z=AC.lS
return d.bV(v,u/2+1,x)},
X(d){return!d.b.i(0,this.b)}}
A.c05.prototype={
p(){return new A.c0n()}}
A.c0n.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
m(){var x=this.gee(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
ciV(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jF(u.d).length===0)return E.bH0(v,Ar.xc,v,K.TY,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.cM(u)
if(x==null)x=$.cL()
u=w.a
return new P.qL(u.c.a.c,u.d,new A.iEY(x),new A.iEZ(w),L.lu,v)},
ciW(){return new AZ.t8(new A.iFz(this),new A.iFA(this),null)},
cf(){var x=0,w=B.ar(y.H),v=this
var $async$cf=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cI(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fg(null)
return B.ap(null,w)}})
return B.aq($async$cf,w)},
h(d){return new B.bx(new A.iKX(this),null,this.a.c.a.c,null)}}
A.bYn.prototype={
h(d){var x=this,w=null
return E.wJ(!0,!1,w,1,w,new A.iiW(x,d),!1,w,w,w,w,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w,B.d(x.c.fN(x.e),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))}}
A.brf.prototype={
h(d){var x,w,v=null,u=this.c,t=u?0:-48
t=B.dJ(this.d?0:-48,M.dHJ,v,v,0,0,t,v)
x=y.p
w=B.a([],x)
if(!u)w.push(K.aau)
w.push(this.e)
return B.ea(new B.ac(C.N,v,C.a0,C.C,B.a([t,B.h(w,C.k,v,C.b,C.f,0,C.c)],x),v),C.m,v)}}
A.aVs.prototype={
p(){return new A.c9p(this.$ti.l("c9p<1>"))}}
A.c9p.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nC0(t,w.e,new A.jGP(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aU7.prototype={
p(){return new A.c0C()}}
A.c0C.prototype={
gc3(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dp()
v=P.uk(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc3()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bx(new A.iNI(this),null,this.gc3(),null)}}
A.Ml.prototype={
h(d){return B.b8(B.Q(this.c,null,null),24,null)}}
A.bmq.prototype={
h(d){var x=E.cM(d),w=(x==null?$.cL():x).a,v=C.q.a5(C.d.ei(G.bh,new A.jNC(this)),3)
A:{if(0===v){x=w.as
break A}if(1===v){x=w.Q
break A}x=w.z
break A}return B.b8(new E.L3(E.fyN(x,w).l3(4),K.qe.nc(16),!0,null,null),16,null)}}
A.c6o.prototype={
h(d){var x,w,v,u,t,s=null,r=E.cM(d),q=(r==null?$.cL():r).a
r=Q.bS(d)!==O.ab?C.ac:B8.iq
x=this.d
w=this.c
v=w?q.as.a:q.d
u=Ac.e4(w?q.as.b:q.id,-1,C.O,1)
t=B.a([],y.V)
if(w)t.push(new B.cf(0,C.aM,q.as.a.C(0.45),C.J,x))
return A7.lr(s,s,s,s,C.aJ,new B.ai(v,s,u,s,t,s,s,C.bD),r,s,x,s,s,s,s,s,x)}}
A.ckd.prototype={
J(d,e){var x,w,v,u=this.b
if(u<=0)return
x=$.B()
w=B.F()
v=this.c
w.r=v.C(v.gbn()*u).gt()
w.b=C.a_
w.c=2
w.d=I.aQ
w.e=I.by
x=new B.ab(x.r,C.P,null,null,B.a([],y.v))
u=e.a
v=e.b
x.K(new B.bp(u*0.14,v*0.52))
x.K(new B.am(u*0.4,v*0.76))
x.K(new B.am(u*0.86,v*0.26))
d.ab(x,w)},
X(d){return d.b!==this.b||!d.c.i(0,this.c)}}
A.VR.prototype={
blj(){var x,w,v,u,t,s=null,r=y.p,q=B.a([],r)
for(x=H.a_(this.d,0,y.l),w=J.P(x.a),x=x.b,v=new H.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Y())
t=B.a([],r)
if(u.a>0)t.push(K.aau)
t.push(u.b)
C.d.D(q,t)}return E.pK(s,s,B.h(q,C.k,s,C.b,C.f,0,C.c),!0,this.a,s,C.H,!0,s,s)},
h(d){var x=null
return E.Zl(this.d,B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))}}
A.dGj.prototype={
h(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=E.cM(a8)
if(a7==null)a7=$.cL()
x=a7.a
w=$.dp()
v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.q.ct(C.d.aM(u,480,new A.jhC())+479,480)*480
s=this.c
r=a7.b.w
q=B.d(s.aY(t),a6,a6,a6,a6,a6,a6,a6,a6,a6,r,a6,a6,a6,a6,a6)
p=y.p
o=B.a([],p)
for(u=H.a_(u,0,y.S),n=J.P(u.a),u=u.b,m=new H.a0(n,u),l=x.ch,k=y.O,j=this.e,i=x.ay,h=s.a===G.ao,g=w.a,f=w.b,w=w.c;m.B();){e=m.c
e=e>=0?new B.v(u+e,n.gF()):B.M(B.Y())
d=e.a
a0=e.b
e=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
e=s.gcs()[B.b5(e)-1]
a1=s.aY(a0)
a2=""+d
a3=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
a3=a3.a===g&&a3.b===f&&a3.c===w
if(j){a4=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
a4=(h?G.ce[B.b5(a4)-1]:s.gcs()[B.b5(a4)-1])[0]}else{a4=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
a4=h?G.ce[B.b5(a4)-1]:s.gcs()[B.b5(a4)-1]}a5=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
a2=B.h(B.a([new F.br(1,C.a9,new A.drM(a0/t,a3,new H.ay("today-day-slot-"+a2,k)),a6),new B.N(a4,a6,r.yt(a5.a===g&&a5.b===f&&a5.c===w?i:l,0),a6,a6,a6,a6,a6,a6,a6,1,a6,a6,a6,a6,a6,new H.ay("today-day-label-"+a2,k))],p),C.h,a6,C.b,C.j,8,C.c)
o.push(new F.br(1,C.a9,new B.dj(new B.fZ(a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,e+", "+a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6,a6,a6,a6),!1,!1,a6,!0,!1,a2,a6),a6))}return E.pK(a6,a6,B.h(B.a([q,F.R(F.D(o,C.k,A1.AK,C.b,C.j,0,a6,a6),1)],p),C.k,a6,C.b,C.j,4,C.c),!0,L.iO,a6,AM.f5,!1,a6,a6)}}
A.drM.prototype={
h(d){var x,w=null,v=E.cM(d),u=(v==null?$.cL():v).a,t=this.d?u.as:u.Q
v=t.a
x=AS.rL(v,B.a([u.d],y.Z),3)
return B.Q(new B.u(14,w,new H.a5(new A.ixT(this,u,x,x.i(0,v)?t.c:B.dI(I.fQ,x)),w),w),w,w)}}
A.brO.prototype={
gfh(){var x=this.d
return x===$?this.d=AB.zK(new A.m0I()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.S()},
cI(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cI=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghY())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.csr(new A.m0q(r),p,y.y),$async$cI)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jy()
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
case 5:case 1:return B.ap(v,w)
case 2:return B.ao(t.at(-1),w)}})
return B.aq($async$cI,w)},
bw(d){return this.bmQ(d)},
bmQ(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bw=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cI(),$async$bw)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fg(null)
x=6
return B.ae($.aE.gpp(),$async$bw)
case 6:case 5:if(u.c!=null)u.a.c.fc(d)
case 1:return B.ap(v,w)}})
return B.aq($async$bw,w)},
du(d){return this.cHz(d)},
cHz(d){var x=0,w=B.ar(y.H),v=this,u,t
var $async$du=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cI(),$async$du)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fg(d)
return B.ap(null,w)}})
return B.aq($async$du,w)},
hl(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===G.d7){v=v.as
v=(v==null?w:v.ghY())===!0&&x.a.c.jy()}else v=u
else v=u
else v=u
if(v){AF.wr()
v=x.gfh()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.n2U(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
ed(){var x=0,w=B.ar(y.H),v=this,u
var $async$ed=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bw(G.bj),$async$ed)
case 2:if(v.c!=null&&v.a.c.r===G.bj){u=v.a.c
u.fc(G.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ed,w)},
i8(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.CW!=null)return
x=p.c
x.toString
n=n.b.b
w=new D.e(n).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
n=B.d(new D.e(n).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=B.a([],y.c)
for(u=0;u<4;++u){t=G.bJ[u]
s=new D.e(p.a.c.b.b)
v.push(new S.bV([s.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),s.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),s.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),s.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t.a],o,o,new A.m17(p,t),o,C.ap,o,!0,o))}v.push(new S.bV(new D.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,A.ltA(p),o,C.ap,o,!0,o))
v.push(new S.bV(new D.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),o,o,p.gip(),o,C.ap,o,!0,o))
s=p.a.c
if(s.as!=null){s=new D.e(s.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
r=p.c
r.toString
q=N.et()
v.push(new S.bV(s,o,o,p.gic(),o,C.ap,Z.ie(r,new B.cH(C.cT,!N.et(),!1,!1,q,C.aO),!0),!0,o))}E.o5G(v,x,n,w)},
giB(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.aa,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Zp(E.AK(!1,B.b6(Y.h4,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=N.et()
v=r+"  "+Z.ie(w,new B.cH(C.fa,!N.et(),!1,!1,v,C.aO),!0)
v=E.Zp(E.AK(!1,B.b6(AK.r6,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,v,t),v)
r=v}return r},
jR(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.y.a){case 1:r=d.$0()
break
case 2:x=B.b6(Am.FY,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=r.b.b
v=B.d(new D.e(w).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=B.d(new D.e(w).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
u=this.c
u.toString
v=E.bH0(E.jX(B.d(Q.T(u).ghV(),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),Bc.v9,!1,s,r.gdV()),x,w,K.aaw,v)
r=v
break
case 0:r=new D.e(r.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(t=0;t<4;++t)x.push(M.dHp)
r=B.J(s,s,s,B.h(x,C.k,s,C.b,C.j,8,C.c),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bx(new A.m_1(this),null,this.a.c,null)}}
A.eee.prototype={
h(d){var x,w,v=null,u=E.cM(d)
if(u==null)u=$.cL()
x=u.a
w=E.fyN(x.as,x)
return B.J(v,v,v,F.D(B.a([B.b8(new E.L3(w,K.qe.nc(40),!0,B.Q(B.b6(B7.r7,v,v,w.e,v,v,v,v,v,v,v,18,v,v),v,v),v),40,v),new F.at(1,C.R,B.d("Stint",v,v,v,v,v,v,v,v,v,u.b.c,v,v,v,v,v),v)],y.p),C.h,v,C.b,C.j,12,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,"Stint",v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)}}
A.bRz.prototype={
p(){return new A.eea(new B.al(null,y.t))}}
A.eea.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oK()
w=P.uz(x,v.a.c,$.obh())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bx(new A.kP8(this),null,this.gfw().b,null)}}
A.cmy.prototype={
p(){var x=null,w=y.z
return new A.brO(new F.cC(I.bw,$.a4()),new B.al(x,y.f),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["~(k0)","a51(c)","A(ha)","~()","bX<~>()","eC(c,C)","a5()","Zn<~>(b(c))","~(ew)","Dc(c)","b9(c,cC,~()?)","a5(c,b?)","kd<l>(c,C)","bj(c,Z<V>,b?)","SJ(c)","kc<a8?>(c,b?)","M_(c)","avp()","yq(c,C)","brf(c,x)","b5P(c,W<x>)","b5L(c,cm)","avl(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","b63(c,cm)","b5O(c)","fg(c)","~(el)","hn(c,b?)","hu(c,C)","hu(c)","~(Z<en>)","aU7(c)","~(eT)","l(ef)","~(ef)","VR(c,iF<aX>)","~(bV)","b60(c,~(~()))","a58(b)","ave(c,b?)","a57(dD)","~(ek)"])
A.fzy.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=this.b,j=new Aa.w(B.a([null,k.as],y.L),e),i=E.wK(j,E.uK(k,K.iV,e,this.c,A8.ai,!1,l),k.d.a,A8.ai),h=j.gbh()
h=h==null?l:h.b
if(h==null)h=76
x=k.b
w=x.r
h=E.tS(d,h,w,l)
x=x.x
v=E.tS(d,0,x,l)
u=B.S(d,C.z)
u=u==null?l:u.gR()
if(u==null)u=C.x
t=w.r
t.toString
t=u.a_(t)
u=w.as
if(u==null)u=1
s=B.S(d,C.z)
s=s==null?l:s.gR()
if(s==null)s=C.x
r=j.gaq()
q=s.a_(r==null?18:r)
s=j.gdk()
v=E.Ag(j,1/0,1/0,h+v,0)
h=j.gig()
r=k.c
r=k.e.nc(48+r.b*r.c)
k=j.V(d.q(y.I).w)
if(k==null)k=As.S0
p=y.p
o=B.a([],p)
n=i.e
m=this.a
C.d.D(o,B.a([new B.u(l,Math.max(q,t*u),B.Q(B.bt(m.e,new B.bb(q,l,l,l,l,n,l,l,l)),l,l),l),Ab.aE],p))
o.push(F.R(E.mf(m.c,2,C.X,w.I(j.gH()).u(n),l),1))
w=B.a([F.D(o,C.v,l,C.b,C.j,0,l,l)],p)
C.d.D(w,B.a([AE.ar,E.mf(m.d,1,l,x.u(B.z(n,i.a,0.25)),C.bV)],p))
return new Q.bj(s,O.a5,new B.t(v,new E.tG(i,r,!0,h,new B.n(k,B.h(w,C.k,l,C.cU,C.f,0,C.c),l),l),l),l)},
$S:z+13}
A.fBa.prototype={
$0(){return this.b.$1(!this.a.r)},
$S:0}
A.iEY.prototype={
$2(d,e){var x=null
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,this.a.b.w,C.a1,x,x,x,x)},
$S:59}
A.iEZ.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
v=v.cZ(x)
w=t[0]
return E.cN1(!0,null,x==="maya",e.c,v,t[3],u,w)},
$S:z+22}
A.iFz.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mo(x.d,d)},
$S:1}
A.iFA.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.D(B.a([F.R(E.a56(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.AK(!1,Ax.qd,x,f,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+10}
A.iKX.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.iKi(x,v),null,v,null)},
$S:12}
A.iKi.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0="Task details",a1="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a2="Estimate (minutes)",a3="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a4="Sch\xe4tzung (Minuten)",a5="Priority",a6="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a7="Priorit\xe4t",a8=this.a,a9=this.b,b0=a8.a.c.a.c.jF(a9.b.a),b1=a8.a.c.a.c,b2=b1.x===G.h8,b3=a9.b,b4=a9.c?a9.jl(new D.e(b1.b.b)):C.dE
b1=a8.a
x=b1.c
w=E.b5D(C.aD,a8.giv(),B.d(new D.e(x.a.c.b.b).j(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
if(b2){x=a8.ciW()
v=x
x=b1
b1=v}else{b1=x.c
b1.toString
x=N.et()
x=Z.ie(b1,new B.cH(C.cT,!N.et(),!1,!1,x,C.aO),!0)
b1=a9.ghY()?a8.a.c.gic():d
u=a8.a
x=E.Zp(E.zy(!1,B.d(new D.e(u.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),Au.pl,!1,d,b1),x)
b1=x
x=u}x=x.c.a.c
u=x.b.b
t=new D.e(u).j(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
s=x.x
r=y.Q
q=y.p
s=B.a([E.ndc(x.gV7(),t,B.a([new E.rB(G.y_,B.d(new D.e(u).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r),new E.rB(G.h8,B.d(new D.e(u).pL(b0.length),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r)],y.x),s,y.m)],q)
if(b2)s.push(a8.ciV())
else{x=E.ndd(B.d(b3.a,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.b6(A5.aC5,d,d,d,d,d,d,d,d,d,d,d,d,d),d)
u=new D.e(a8.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.a56(d,!1,a8.gee(),!0,d,b4.v(0,"title"),d,d,d,d,d,d,d,u,d,1,d,!1,new A.iK1(a8,a9),d,d,d,d,d)
t=new D.e(a8.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.a56(d,!1,a8.giP(),!0,d,d,d,d,d,d,d,d,d,t,d,7,3,!1,new A.iK2(a8,a9),d,d,d,d,d)
r=new D.e(a8.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.U(2020,1,1,0,0,0,0)
o=B.U(2040,12,31,0,0,0,0)
o=E.nBP($.dp(),b4.v(0,"due"),p,r,o,a9.gqJ(),b3.f)
r=B.d(new D.e(a8.a.c.a.c.b.b).j(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
p=C.q.G(b3.r,5,480)
p=B.a([new B.a6(!0,new E.a53(r,!0,d),d),new B.a7(C.F,d,d,E.nC6(480,5,new A.iK3(a9,b3),new D.e(a8.a.c.a.c.b.b).j(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),5,p),d)],q)
n=b4.v(0,"estimate")
if(n!=null)p.push(A.nBS(n))
r=B.h(p,C.k,d,C.b,C.j,0,C.c)
p=a8.a.c.a.c.b.b
m=B.d(new D.e(p).j(a5,a6,"\u512a\u5148\u5ea6",a7),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
p=new D.e(p).j(a5,a6,"\u512a\u5148\u5ea6",a7)
l=y.W
k=B.cu([b3.w],l)
j=B.a([],y.u)
for(i=y.J,h=0;h<3;++h){g=L.j5[h]
f=new D.e(a8.a.c.a.c.b.b)
j.push(new E.rB(g,new B.N([f.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),f.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),f.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][g.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),i))}p=B.h(B.a([new B.a6(!0,new E.a53(m,!0,d),d),E.nd9(!0,new A.iK4(a9,b3),j,k,p,l)],q),C.k,d,C.b,C.j,0,C.c)
m=B.d(new D.e(a8.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
l=B.a([],q)
for(k=b3.x.a,h=0;h<3;++h){e=G.hR[h]
j=new D.e(a8.a.c.a.c.b.b)
l.push(new E.avh(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][e.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k.k(0,e),new A.iGB(a9,e),d))}m=B.h(B.a([new B.a6(!0,new E.a53(m,!0,d),d),Ag.hX(l,I.av,C.w,8,8)],q),C.v,d,C.b,C.j,0,C.c)
l=b3.y
k=a8.a.c.a.c.b.b
j=b3.z
k=B.a([new B.cV(B.J(d,d,l,E.wJ(!0,!1,d,1,d,new A.iGC(a9,b3),!1,d,!1,d,d,B.d(new D.e(k).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.a6(!0,new B.fK(!0,E.cMH(!1,new A.iGD(a9,b3),d,!1,l),d),d),d,d),!1,d,d,d,d,d,!1,d,!1,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,C.o,d),d),new A.cNp(B.d(new D.e(k).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),j,new A.iGE(a9,b3),d)],q)
if(j){l=a8.a.c.a.c.b.b
k.push(new A.bYn(new D.e(l),new D.e(l).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b3.Q,new A.iGF(a9),d))}C.d.D(s,B.a([new B.a7(C.F,d,d,x,d),u,t,new H.a5(new A.iGG(a8,b3,b4,a9),d),o,r,p,m,E.Zl(k,d)],q))}return F.pM(!1,A.avm(B.h(s,C.k,d,C.b,C.j,24,C.c),b1,!1,640,!0,w),new A.iGH(a8),y.X)},
$S:z+15}
A.iGH.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.iK1.prototype={
$1(d){return this.b.oX(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iK2.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGG.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gR()
w=(x==null?C.x:x).a_(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new D.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=y.s
s=B.a([],t)
for(r=0;r<3;++r)s.push(G.bh[r].a)
q=m.c
p=m.d
o=y.N
s=E.nd1(x.a.c.a.c.gkX(),q.v(0,"project"),l,v,new A.iG9(p,u),s,!0,u.d,o)
v=x.a.c.a.c.b.b
n=new D.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new D.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=B.a([],t)
for(r=0;r<5;++r)t.push(G.bS[r].a)
return F.bd(I.L,B.a([new B.u(k,l,s,l),new B.u(k,l,E.nd1(x.a.c.a.c.gkU(),q.v(0,"assignee"),v,n,new A.iGa(p,u),t,!0,u.e,o),l)],y.p),I.av,C.w,I.L,24,16,l)},
$S:z+5}
A.iG9.prototype={
$1(d){var x=this.a
x.b=this.b.oH(d)
x.W()
return null},
$S:1}
A.iGa.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iK3.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oD(C.i.a3(d))
x.W()}},
$S:91}
A.iK4.prototype={
$1(d){var x=this.a
x.b=this.b.oG(d.gai(d))
x.W()
return null},
$S:z+30}
A.iGB.prototype={
$1(d){return this.a.na(this.b)},
$S:3}
A.iGC.prototype={
$0(){var x=this.a,w=this.b
x.b=w.n3(!w.y)
x.W()
return null},
$S:0}
A.iGD.prototype={
$1(d){var x=this.a
x.b=this.b.n3(d===!0)
x.W()
return null},
$S:23}
A.iGE.prototype={
$1(d){var x=this.a
x.b=this.b.ni(d)
x.W()
return null},
$S:3}
A.iGF.prototype={
$1(d){var x=this.a
x.b=x.b.oI(d)
x.W()
return null},
$S:2}
A.iiW.prototype={
$0(){return this.blF()},
blF(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new Q.ew(C.q.ct(o,60),C.q.a5(o,60),0)
o=new A.ij1(q,p)
u=v.b
t=y.j
x=B.a2(u,C.aa,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.ae(E.nov(o,u,B.a([new B.aI(new A.iiy(q,p),null)],y.p),s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.ae(E.csr(new A.iiz(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.f.$1(r.a*60+r.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.ij1.prototype={
$1(d){return new Af.fg(new A.iiP(this.a,this.b),null)},
$S:7}
A.iiP.prototype={
$2(d,e){var x=this.a
return E.nCb(this.b.d,1,new A.iiL(x,e),null,x.a)},
$S:z+37}
A.iiL.prototype={
$1(d){return this.b.$1(new A.iiH(this.a,d))},
$S:z+8}
A.iiH.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.iiy.prototype={
$1(d){var x=null
return E.zy(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.iir(this.a,d))},
$S:z+9}
A.iir.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aR(x)
return null},
$S:0}
A.iiz.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.bGH(B.a([E.avg(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.iip(d)),E.zy(!1,B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.iiq(this.a,d))],y.p),u,v)},
$S:z+1}
A.iip.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.iiq.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aR(x)
return null},
$S:0}
A.kgu.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d))},
$S:4}
A.lmr.prototype={
$1(d){var x=this.a.f.gbd()
return x==null?null:x.iS()},
$S:96}
A.lmq.prototype={
$1(d){return A.nll(new A.lmh(this.a))},
$S:103}
A.lmh.prototype={
$1(d){var x=this.a
return new B.bx(new A.lm2(x),null,x.a.c,null)},
$S:139}
A.lm2.prototype={
$2(d,e){return new H.a5(new A.llO(this.a),null)},
$S:z+11}
A.llO.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return R.vY(new A.lkR(w,x),new A.lkT(),new A.lkU(w),new A.lkV(w,x),462,new A.lkW(w),v,null,y.N)},
$S:z+12}
A.lkW.prototype={
$1(d){if(d==null)this.a.a.c.fg(null)},
$S:63}
A.lkV.prototype={
$1(d){var x=this.a
return x.gfh().rF(A.oB7(x),this.b)},
$S:7}
A.lkT.prototype={
$1(d){return E.nd7(d,null,y.H)},
$S:z+7}
A.lkR.prototype={
$2(d,e){var x=this.a
return x.gfh().rt(new H.a5(new A.lko(e,x),null),this.b)},
$S:85}
A.lko.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c05(this.b,x,new H.ay(x,y.O))}return x},
$S:10}
A.lkU.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.b5D(C.aD,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===L.eq&&t.gjo().length!==0
x=B.b6(B6.v4,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.avm(A.oHn(B_.oY(E.nBR(v,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,!1,1040,!1,s)},
$S:z+14}
A.lfK.prototype={
$0(){return A.nQU(this.a)},
$S:0}
A.lhc.prototype={
$1(d){return d.lm()},
$S:z+0}
A.ljg.prototype={
$1(d){var x=this.a.a.c
new A.lhS(d).$1(x.c)
x.W()
return null},
$S:1}
A.lhS.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.ljh.prototype={
$1(d){var x,w=null,v=this.a,u=A.oAw(v),t=this.b,s=t.giZ(),r=v.a
if(s===0)t=new D.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new D.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(s).dL(t.giZ())+")"}u=E.jX(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),U.G3,!1,w,u)
t=v.a.c
s=t.e
r=B.b6(s?Y.es:Ap.tz,w,w,w,w,w,w,w,w,w,w,w,w,w)
t=t.b.b
x=[u,E.jX(B.d(s?new D.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),r,!1,w,new A.lhR(v))]
return Ad.tr(C.d.gai(x),w,w,8,C.d.gb6(x),4)},
$S:z+16}
A.lhR.prototype={
$0(){return this.a.a.c.p_()},
$S:0}
A.lji.prototype={
$1(d){var x=this.a.a.c
new A.lhQ().$1(x.c)
x.W()
return null},
$S:3}
A.lhQ.prototype={
$1(d){return d.a=L.fn},
$S:z+0}
A.ljj.prototype={
$1(d){var x=this.a.a.c
new A.lhP(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lhP.prototype={
$1(d){return d.d=d.d.dX(B.cu([this.a],y.X))},
$S:z+0}
A.ljk.prototype={
$1(d){var x=this.a.a.c
new A.lhN(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lhN.prototype={
$1(d){return d.e=d.e.dX(B.cu([this.a],y.X))},
$S:z+0}
A.ljl.prototype={
$0(){return this.a},
$S:z+17}
A.ljm.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=e.b,r=u.a
s=s-2*r>1040?s-r-1040:r
x=B.aL(u.c,y.l)
w=u.d
v=w.length
if(v===0)x.push(u.e)
else x.push(E.avn(B.d(new D.e(u.f.a.c.b.b).oo(v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t))
v=y.p
return B9.t9(0,t,C.m,t,C.u,t,I.h6,t,t,t,!1,t,C.y,!1,B.a([new F.Cl(new B.af(r,8,s,48+u.b.r.d),new Ba.LZ(B.a([new Bg.ob(B.h(x,C.k,t,C.b,C.j,16,C.c),t),Bh.Jl(new A.lhM(w,u.f),w.length,t)],v),t),t)],v))},
$S:z+18}
A.lhM.prototype={
$2(d,e){var x=this.a,w=x[e]
return new A.brf(e===0,e===x.length-1,A.ozU(this.b,w),new H.ay("task-well-row-"+w.a,y.O))},
$S:z+19}
A.l9z.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.r)
for(x=J.P(e),w=this.b;x.B();)t.push(w[x.gF()])
return E.nd5(new A.l9v(v),t,u)},
$S:z+20}
A.l9v.prototype={
$2(d,e){return E.AK(!1,A6.nT,null,e.e,new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),null)},
$S:z+21}
A.la1.prototype={
$2(d,e){var x=null
return B.a9(x,x,!1,x,new A.ckd(e,d,x),A9.xU,!1)},
$S:502}
A.la2.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mC(v.a):x.du(v)},
$S:0}
A.la3.prototype={
$0(){var x=this.a,w=this.b
return A.bq2(x,w,new A.l9M(x,w,this.c))},
$S:0}
A.l9M.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.la5.prototype={
$0(){return A.nQI(this.a,this.b)},
$S:0}
A.l9q.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.l8R.prototype={
$1(d){return d.y},
$S:z+2}
A.l8S.prototype={
$0(){var x=this.a,w=this.b
return A.bq2(x,w,new A.l8I(x,w,this.c))},
$S:0}
A.l8I.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l8T.prototype={
$0(){return A.ejF(this.a,this.b)},
$S:0}
A.l8U.prototype={
$0(){return A.nQI(this.a,this.b)},
$S:0}
A.laM.prototype={
$2(d,e){var x=this.a
return E.Zp(E.AK(!1,A6.nT,null,e.e,x,null),x)},
$S:z+23}
A.lgY.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oL(this.b),u=w.gfh(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.n2U(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lgM(w,v))},
$S:0}
A.lgM.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oV(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.lgF.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bh[w]
t.push(new E.L6(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.Ml(new A.bmq(v.a,u),u),u,u,u,new A.lgd(d,v),!1,u,!1,!0,1,u,u,u))}return E.Zl(t,u)},
$S:z+24}
A.lgd.prototype={
$0(){B.aB(this.a,!1).aR(this.b.a)
return null},
$S:0}
A.lgm.prototype={
$0(){return this.a.a.c.oA(this.b,this.c)},
$S:0}
A.lfq.prototype={
$0(){return A.lbi(this.a)},
$S:9}
A.ldN.prototype={
$1(d){return new Af.fg(new A.ldk(this.a,this.b),null)},
$S:z+25}
A.ldk.prototype={
$2(d,e){return B.h(B.a([new H.a5(new A.lcV(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:125}
A.lcV.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gR()
w=e.b/(x==null?C.x:x).a_(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.G)
for(q=y.d,p=0;p<3;++p){o=L.iX[p]
n=new D.e(x.a.c.b.b)
r.push(new E.yC(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.fAR(r,u,new A.lca(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.F)
for(m=y.q,p=0;p<3;++p){o=L.j0[p]
l=new D.e(x.a.c.b.b)
n.push(new E.yC(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.fAR(n,u,new A.lcb(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(G.bh[p].a)
l=x.a.c
k=y.N
m=E.nd0(j,j,l.gkX(),r,new A.lcc(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(G.bS[p].a)
return F.bd(I.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.nd0(j,j,x.a.c.gkU(),l,new A.lcd(t,q),n,j,t.d,k),j)],y.p),I.av,C.w,I.L,16,24,j)},
$S:z+5}
A.lca.prototype={
$1(d){return this.b.$1(new A.lbr(this.a,d))},
$S:z+26}
A.lbr.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lcb.prototype={
$1(d){return this.b.$1(new A.lbT(this.a,d))},
$S:z+41}
A.lbT.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lcc.prototype={
$1(d){return this.b.$1(new A.lbS(this.a,d))},
$S:17}
A.lbS.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lcd.prototype={
$1(d){return this.b.$1(new A.lbR(this.a,d))},
$S:17}
A.lbR.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.le4.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.avg(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.ldl(w,d)),E.zy(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ldm(this.a,w,d))],y.p)},
$S:187}
A.ldl.prototype={
$0(){A.nQU(this.a)
this.b.$0()},
$S:0}
A.ldm.prototype={
$0(){var x=this.b.a.c
new A.lcW(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lcW.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m4M.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.C(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+28}
A.mcv.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+29}
A.mcu.prototype={
$1(d){return this.a.aR(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mcw.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mc0(d,u.e))
if(r==null)r=C.aD
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a3(u.c.$1(d),C.m,t,C.u,t,t,t,t,t,t,!1,C.y)
w=B.a([],y.p)
v=J.cw(r)
if(v.gag(r)>1)C.d.D(w,v.qh(r,v.gag(r)-1))
w.push(E.avg(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.mc1(d)))
if(v.gf8(r))w.push(v.gb6(r))
return E.bGH(w,x,s)},
$S:z+1}
A.mc0.prototype={
$1(d){B.aB(this.a,!1).aR(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mc1.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lyF.prototype={
$0(){return new H.a5(new A.lym(this.a,this.b,this.c),null)},
$S:z+6}
A.lym.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=e.b,m=n>=760,l=y.p,k=B.a([],l),j=this.a,i=this.b
if(m)k.push(F.D(B.a([F.R(j,1),new B.u(280,o,A.nRl(i),o)],l),C.h,o,C.b,C.j,32,o,o))
else C.d.D(k,B.a([j,A.nRl(i)],l))
switch(this.c.a){case 0:n=i.c
n.toString
n=E.cM(n)
x=(n==null?$.cL():n).b
n=i.a.c
w=n.jc(n.Q)
n=i.a.c
v=n.b.e
u=B3.vd(n)
n=i.c
n.toString
n=B.S(n,C.z)
n=n==null?o:n.gR()
t=(n==null?C.x:n).a_(1)
n=i.a.c.b.b
j=new D.e(n).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(n).gn7()
r=E.nBV(o,j,o,u.b,o,new D.e(n).pu(w,v),160*C.i.G(t,1,1.6),u.a,s)
s=i.a.c.b.b
q=B.h(B.a([B.d(new D.e(s).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),o,o,o,o,o,o,o,o,o,x.w,o,o,o,o,o),B.d(new D.e(s).aY(v),o,o,o,o,o,o,o,o,o,x.d,o,o,o,o,o),B.d(new D.e(i.a.c.b.b).oZ(w,v),o,o,o,o,o,o,o,o,o,x.f,o,o,o,o,o)],l),C.v,o,C.b,C.j,4,C.c)
s=B.a([],l)
if(t>1.4)C.d.D(s,B.a([B.Q(r,o,o),q],l))
else s.push(F.D(B.a([r,F.R(q,1)],l),C.h,o,C.b,C.j,24,o,o))
if(w>0)s.push(A.oCu(i,i.a.c.Q))
n=A.ltA(i)
s.push(E.zy(!1,B.d(new D.e(i.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),W.el,!1,o,n))
s=B.h(s,C.k,o,C.b,C.j,12,C.c)
i=A.oBI(i,m)
n=m?F.D(B.a([F.R(s,2),F.R(i,3)],l),C.v,o,C.b,C.j,24,o,o):B.h(B.a([s,i],l),C.k,o,C.b,C.j,24,C.c)
break
case 1:n=m?(n-24)/2:o
p=A.oxO(i)
if(n==null){n=B.a([new A_.hI(A.nPA(i),150,8,o),A.nPd(i)],l)
if(p!=null)n.push(p)
n.push(A.nOE(i,220))}else{j=B.aL(A.nPA(i),y.l)
if(p!=null)j.push(p)
n=B.a([new A_.hI(j,150,8,o),new A_.hI(B.a([A.nPd(i),A.nOE(i,Math.max(220,n*7/12-42))],l),300,24,o)],l)}n=B.h(n,C.k,o,C.b,C.j,24,C.c)
break
default:n=o}k.push(n)
return B.h(k,C.k,o,C.b,C.j,24,C.c)},
$S:16}
A.lsE.prototype={
$0(){return this.a.a.c.jV(-1)},
$S:0}
A.lsF.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.cM(p)
x=(p==null?$.cL():p).b.r
p=this.b
w=B.bf(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gR()
t=B5.ks(r,w,v,u==null?C.x:u)
q=q.a.c
s=new D.e(q.b.b).p6(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:100}
A.lsc.prototype={
$0(){return this.a.a.c.jV(1)},
$S:0}
A.lrx.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:113}
A.lrw.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:92}
A.lyM.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:4}
A.ltM.prototype={
$0(){return A.lsP(this.a)},
$S:9}
A.lta.prototype={
$1(d){return new A.aU7(this.a.a.c,this.b)},
$S:z+31}
A.lt9.prototype={
$1(d){var x=null
return B.a([E.zy(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),W.el,!1,x,new A.lt0(this.a,d))],y.p)},
$S:192}
A.lt0.prototype={
$0(){var x=this.a.gbd()
x=x==null?null:x.a.c.oy(x.gc3())
if(x===!0)this.b.$1(!0)},
$S:0}
A.ltW.prototype={
$0(){return A.lxv(this.a)},
$S:9}
A.ly1.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bGH(B.a([E.avg(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lxW(d)),E.zy(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lxE(d))],y.p),x,v)},
$S:z+1}
A.lxW.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.lxE.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.lro.prototype={
$0(){return this.blU()},
blU(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:p={}
o=v.a
p.a=o
u=v.b
t=u.c
t.toString
s=v.c
r=v.r
x=2
return B.ae(A.mbV(new A.lrg(p,u,r),new A.lrh(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lrh.prototype={
$1(d){var x=this,w=x.f
return new A.aVs(x.b,x.c,x.d,x.e,new A.lr4(x.a,w),null,w.l("aVs<0>"))},
$S(){return this.f.l("aVs<0>(c)")}}
A.lr4.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lrg.prototype={
$1(d){var x=null
return B.a([E.zy(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lqR(this.a,d))],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lqR.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lww.prototype={
$1(d){var x=this.a
new A.lut(x,d).$0()
x.W()
return null},
$S:z+32}
A.lut.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lwx.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vr(d)},
$S:4}
A.lwy.prototype={
$1(d){var x=this.a
new A.lus(x,d).$0()
x.W()
return null},
$S:8}
A.lus.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lwA.prototype={
$1(d){return d.c},
$S:z+33}
A.lwB.prototype={
$1(d){var x=this.a
new A.luq(x,d).$0()
x.W()
return null},
$S:z+34}
A.luq.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lwC.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:315}
A.lwD.prototype={
$1(d){var x=this.a
new A.lup(x,d).$0()
x.W()
return null},
$S:3}
A.lup.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lwE.prototype={
$1(d){var x=this.a
new A.luo(x,d).$0()
x.W()
return null},
$S:8}
A.luo.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.lwF.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.D(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.aa,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:50}
A.jGP.prototype={
$1(d){var x=this.a
x.n(new A.jGG(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jGG.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iNI.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc3(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qN(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.nBQ($.dp(),p.v(0,"start"),m,o,l,q.gpE(),n),E.Zl(B.a([new A.bYn(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iNd(t),u)],k),u)],k)
x=p.v(0,"end")
if(x!=null)k.push(A.nBS(x))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.C)
for(m=y.Y,w=0;w<3;++w){v=G.bh[w]
n.push(new E.yC(v.a,new B.N(D.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.fAR(n,o,new A.iNe(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.a56(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,u,s,u,5,2,!1,new A.iNf(t),u,u,u,u,u))
return B.h(k,C.k,u,C.b,C.f,16,C.c)},
$S:88}
A.iNd.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iMJ(x,d).$0()
w.W()
return null},
$S:2}
A.iMJ.prototype={
$0(){return this.a.gc3().c=this.b},
$S:0}
A.iNe.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iMI(x,d).$0()
w.W()
return null},
$S:1}
A.iMI.prototype={
$0(){return this.a.gc3().d=this.b},
$S:0}
A.iNf.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iMH(x,d).$0()
w.W()
return null},
$S:1}
A.iMH.prototype={
$0(){return this.a.gc3().e=this.b},
$S:0}
A.lOE.prototype={
$0(){return new H.a5(new A.lNB(this.a),null)},
$S:z+6}
A.lNB.prototype={
$2(b6,b7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2=null,b3="\u060c ",b4=" \xb7 ",b5=B.S(b6,C.z)
b5=b5==null?b2:b5.gR()
x=(b5==null?C.x:b5).a_(1)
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
if(t.length===0)q.push(E.wJ(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.oDZ(b5,t[o]))
p=b5.a.c.b.b
m=B.d(new D.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
p=n===0?b2:new D.e(p).o1(new B.aV(t,new A.lMs(),B.aN(t).l("aV<1>")).gag(0),t.length)
p=p==null?b2:B.d(p,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
q.push(E.wJ(!0,!1,M.fqc,1,b2,new A.lMt(b5),!1,b2,b2,b2,p,m,b2,b2,b2))
l=new A.VR(s,q,AU.il)
k=b5.a.c.go2()
q=new D.e(b5.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
s=B.a([],r)
if(k.length===0)s.push(E.wJ(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=H.a_(k,0,y._),n=J.P(p.a),p=p.b,m=new H.a0(n,p),j=y.w,i=y.O;m.B();){h=m.c
h=h>=0?new B.v(p+h,n.gF()):B.M(B.Y())
g=h.b
f=g.a
e=f[4]
d=b5.a.c.b.b
a0=D.aW(f[3],d)
d=new D.e(d).nQ(g)
a1=b5.c
a1.toString
a1=B.a2(a1,C.z,j)
a1=a1==null?b2:a1.w
a1=a1==null?b2:a1.gR()
if((a1==null?C.x:a1).a_(1)>=1.5)a1="\n"
else a1=b5.a.c.b.b===G.ao?b3:b4
s.push(new E.L6(new B.N(a0,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.N(d+a1+b5.a.c.c7(f[4]),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.Ml(new A.bmq(e,b2),new H.ay("today-blocks-lead-"+h.a,i)),b2,b2,b2,b2,!1,b2,!1,!0,2,b2,b2,b2))}s.push(E.wJ(!0,!1,M.fqn,1,b2,new A.lMu(b5),!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
a2=new A.VR(q,s,A2.ny)
a3=b5.a.c.gmO()
s=new D.e(b5.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(a3.length===0)q.push(E.wJ(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=a3.length,o=0;o<a3.length;a3.length===p||(0,B.H)(a3),++o){a4=a3[o]
n=b5.a.c.b.b
m=D.aW(a4.b,n)
n=new D.e(n).gcs()[B.b5(a4.f)-1]
h=b5.c
h.toString
h=B.a2(h,C.z,j)
h=h==null?b2:h.w
h=h==null?b2:h.gR()
if((h==null?C.x:h).a_(1)>=1.5)h="\n"
else h=b5.a.c.b.b===G.ao?b3:b4
q.push(new E.L6(new B.N(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.N(n+h+b5.a.c.c7(a4.d),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.Ml(Aj.Cb,new H.ay("today-later-lead-"+a4.a,i)),b2,b2,b2,new A.lMw(b5,a4),!1,b2,!1,!0,2,b2,b2,b2))}a5=new A.VR(s,q,A2.nA)
s=new D.e(b5.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
q=B.a([],r)
for(o=0;o<5;++o){a6=G.bS[o]
p=a6.a
n=b5.a.c
m=n.b.b
j=a6.b
h=D.aW(j,m)
m=D.aW(j,m)
a7=n.jk(p)
A:{if(a7!=null){n=b5.a.c.b.b
n=D.aW(a7.b,n)
break A}n=new D.e(b5.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}q.push(new E.L6(new B.N(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.N(n,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.a6(!0,new E.Zh(2,h,36,b2,new H.ay("today-team-lead-"+p,i)),b2),b2,b2,b2,b2,!1,b2,!1,!0,1,b2,b2,b2))}a8=new A.VR(s,q,A2.ma)
s=b5.a.c.jv(G.iS)
a9=P.ll(new A.lMx(b5,u),b5.a.c.a.e.$0(),s,y.k)
s=new A.lO2()
b0=new H.cp(A.oEk(b5),b5.w)
b1=new H.cp(A.oEG(b5),b5.y)
q=b5.a.c.b.b
p=$.dp()
n=new D.e(q).gcs()[B.b5(p)-1]
m=q===G.ao?b3:b4
p=new D.e(q).hK(p)
q=b5.c
q.toString
q=E.cM(q)
if(q==null)q=$.cL()
q=B.d((n+m+p).toUpperCase(),b2,b2,b2,b2,b2,b2,b2,b2,b2,q.b.w,b2,b2,b2,b2,b2)
p=new D.e(b5.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
m=b5.c
m.toString
m=E.cM(m)
q=B.a([B.h(B.a([q,B.J(b2,b2,b2,B.d(p,b2,b2,b2,b2,b2,b2,b2,b2,b2,(m==null?$.cL():m).b.b,b2,b2,b2,b2,b2),!1,b2,b2,b2,b2,b2,!1,b2,!1,b2,b2,!0,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,C.o,b2)],r),C.v,b2,C.b,C.j,4,C.c)],r)
if(v)C.d.D(q,B.a([X.lT(b2,B.a([new X.fu(b2,b2,B.a([b0,C.an,b1],r))],y.T),A1.nZ,T.dC,T.fE),A.oDA(b5,l,a8,t.length!==0),F.D(B.a([F.R(s.$1(B.a([a2,a5],r)),1),F.R(a9,1)],r),C.v,b2,C.b,C.j,24,b2,b2)],r))
else C.d.D(q,B.a([b0,b1,B.iy(l,b5.x,b2,b2),a2,a8,a9,a5],r))
return s.$1(q)},
$S:10}
A.lMs.prototype={
$1(d){return d.y},
$S:z+2}
A.lMt.prototype={
$0(){return this.a.bw(G.d7)},
$S:0}
A.lMu.prototype={
$0(){return this.a.bw(G.fb)},
$S:0}
A.lMw.prototype={
$0(){return this.a.du(this.b)},
$S:0}
A.lMx.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new D.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fh(j.a.c.z.a[0]))h.push(E.wJ(!0,!1,k,1,k,k,!1,k,k,k,k,B.d(new D.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k,k))
for(x=H.a_(j.a.c.z.a[0],0,y.b0),w=J.P(x.a),x=x.b,v=new H.a0(w,x),u=this.b,t=e.b,s=y.O;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.Y())
q=r.b
p=q.a
switch(p[1].a){case 0:o=Y.cW
break
case 1:o=AQ.lI
break
case 2:o=Ak.zg
break
case 3:o=Bb.kD
break
default:o=k}n=j.a.c
n=new D.e(n.b.b).l5(q,n.cZ(p[3]))
m=j.a.c.b.b
l=D.aW(p[4],m)
p=p[0]
t.toString
p=new D.e(m).oW(p,t)
h.push(new E.L6(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,new B.N(l+u+B.jG(p," "," "),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new A.Ml(new B.c4(o,k,k,k,k,k,k,k,k,k,k,k,k,k),new H.ay("today-feed-lead-"+r.a,s)),k,k,k,k,!1,k,!1,!0,3,k,k,k))}return new A.VR(i,h,Bf.pM)},
$S:z+35}
A.lO2.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lFN.prototype={
$3$level(d,e,f){var x=f?T.fE:T.m7
return X.lT(null,B.a([new X.fu(null,null,B.a([d,C.an,e],y.p))],y.T),A1.nZ,T.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:175}
A.lHE.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.lId.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.csr(new A.lIP(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o3(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lIP.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a,l=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),k=o.b,j=B.a([E.avg(B.d(new D.e(k.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,new A.lIB(d))],y.p),i=k.a.c.b.b,h=new D.e(i).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
i=B.d(new D.e(i).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
x=o.c
w=C.i.G(x,1,1.6)
x=x>1.4?3:5
v=B.a([],y.c)
for(u=o.d,t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.H)(u),++r){q=u[r]
p=k.a.c
v.push(new S.bV(D.aW(q.b,p.b.b),n,n,n,n,B.a([p.c7(q.d)],s),n,!0,q.a))}return E.bGH(j,B.J(n,n,n,new A.cMJ(v,new A.lIC(d),h,i,!0,52*w*x,n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),l)},
$S:z+1}
A.lIB.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lIC.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aR(x)
return null},
$S:z+36}
A.lHe.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dX(s.a)
x=new D.e(t).of(s)
u=new D.e(u.a.c.b.b).oO(x)
t=w.e
t=w.d?t.cx:t.ch
return new B.he(B.J(v,v,v,AI.cK(C.F,B.d(x,L.ji,v,v,v,v,v,v,v,v,w.c.b.v9(t,Al.a6,44,1.1),v,C.U,v,v,v),Aw.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lHF.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=D.aW(x.c.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,L.jh,w,w,w,w,w,w,w,w,x.d.d.u(e),w,w,w,w,w)},
$S:355}
A.lHG.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lHH.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.zy(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Ao.G4,!1,Ae.hI,s.gou())
s=u.b.length===0
x=s?t:u.c
w=E.jX(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.G0,!1,Ae.i1,x)
if(u.d)v=Ad.tr(q,t,t,8,w,4)
else{s=s?t:u.c
v=E.zy(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.G_,!1,t,s)}s=e.d<1/0?C.a9:C.R
return B.h(B.a([new F.at(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lKx.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Open tasks",l="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",k="Offene Aufgaben",j="Hours this week",i="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",h="Stunden diese Woche",g=B.S(d,C.z)
g=g==null?n:g.gR()
x=(g==null?C.x:g).a_(1)
w=e.b/x
g=this.a
v=g.a.c
u=new D.e(v.b.b).dL(v.gj7().length)
t=new D.e(g.a.c.b.b).aY(this.b)
v=g.a.c.b.b
s=B.d(new D.e(v).j(m,l,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=B.d(u,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
q=A.nBX(A3.v8,Ai.w6,s,new A.lKm(g),new D.e(v).j(m,l,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",k)+", "+u,r)
r=B.d(new D.e(v).j(j,i,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",h),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
s=B.d(t,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
p=A.nBX(A4.rb,Ai.w7,r,new A.lKn(g),new D.e(v).j(j,i,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",h)+", "+t,s)
o=new A.dGj(new D.e(v),this.c,w<260,n)
v=y.p
s=B.a([],v)
if(x>=1.5&&w<300)s.push(B.h(B.a([q,p],v),C.k,n,C.b,C.j,4,C.c))
else s.push(new AD.eb(F.D(B.a([F.R(q,1),F.R(p,1)],v),C.k,n,C.b,C.j,4,n,n),n))
if(e.d<1/0)s.push(F.R(o,1))
else s.push(new B.u(n,136*C.i.G(x,1,1.5),o,n))
return B.h(s,C.k,n,C.b,C.j,12,C.c)},
$S:16}
A.lKm.prototype={
$0(){return this.a.bw(G.d7)},
$S:0}
A.lKn.prototype={
$0(){return this.a.bw(G.fb)},
$S:0}
A.lG7.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.lG6.prototype={
$2(d,e){var x=null
return B.a9(x,x,!1,x,new A.ckd(e,d,x),A9.xU,!1)},
$S:502}
A.jNC.prototype={
$1(d){return d.a===this.a.c},
$S:94}
A.jhC.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ixT.prototype={
$2(d,e){var x,w=this,v=null,u=w.b,t=Ac.e4(u.go,-1,C.O,1),s=w.a.c
if(s<=0)s=Be.oe
else{x=e.d
x=new B.fV(C.nE,v,C.aw,new B.u(14,C.i.G(x*s,14,x),B.h(B.a([F.R(new B.aA(w.c,!0,v,v),1),new B.u(v,3,new B.aA(w.d,!0,v,v),v)],y.p),C.k,v,C.b,C.j,0,C.c),v),v)
s=x}return new B.ad(new B.ai(u.d,v,t,C.nE,v,v,v,C.V),C.S,new B.a7(At.be,v,v,s,v),v)},
$S:257}
A.m0I.prototype={
$1(d){return new E.a58(d,null)},
$S:z+38}
A.m0q.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bGH(B.a([E.avg(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.m_x(d)),E.jX(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.m_y(d)),E.zy(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.m_z(d))],y.p),u,v)},
$S:z+1}
A.m_x.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.m_y.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.m_z.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.m17.prototype={
$0(){return this.a.bw(this.b)},
$S:0}
A.m_1.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Add entry",g="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",f="\u8a18\u9332\u3092\u8ffd\u52a0",e="Eintrag hinzuf\xfcgen",d="maya",a0="Fieldwork Studio",a1=this.a,a2=a1.a.c
if(!a2.f){x=B.b6(A5.aBz,i,i,i,i,i,i,i,i,i,i,i,i,i)
a2=a2.b.b
w=B.d(new D.e(a2).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return A.avm(E.bH0(E.zy(!1,B.d(new D.e(a2).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i,new A.lZ4(a1)),x,i,K.dHx,w),i,!1,1040,!0,i)}a2=B.a([],y.D)
for(x=H.a_(B.a([new B.v(a1.w,O.aG),new B.v(a1.x,O.bq),new B.v(a1.y,O.bq),new B.v(a1.z,O.aG)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new H.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Y())
t=u.a
s=u.b
u=a1.a.c.b.b
a2.push(new E.a5a(s.a,new D.e(u).gkh()[t].a,new B.N(new D.e(u).gkh()[t].b,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),s.b))}x=a1.a.c
w=x.CW
v=B.a([],y.e)
for(r=0;r<4;++r){u=G.bJ[r].a
q=An.rq[u]
p=new D.e(a1.a.c.b.b)
v.push(new E.Zj(new B.c4(q,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)))}u=a1.a.c
q=u.r
p=u.as
o=u.b.b
n=new D.e(o).j(h,g,f,e)
m=new D.e(o).j(h,g,f,e)
n=E.Zp(E.AK(!0,W.el,i,A.ltA(a1),m,i),n)
m=A.ltA(a1)
m=E.zy(!1,B.d(new D.e(o).j(h,g,f,e),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),W.el,!1,i,m)
u=u.cZ(d)
o=B.d(a1.a.c.cZ(d),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
l=a1.a.c
k=l.b.b
j=B.d(new D.e(k).j(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
o=E.Zl(B.a([E.wJ(!0,!1,new B.a6(!0,new E.Zh(2,u,36,i,i),i),1,i,new A.lZ5(a1),!1,new D.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")+", "+l.cZ(d),!1,i,j,o,i,i,i)],y.p),i)
switch(a1.a.c.r.a){case 0:u=A.oEX(a1)
break
case 1:u=A.oBn(a1)
break
case 2:u=A.oCk(a1)
break
case 3:u=A.oC6(a1)
break
default:u=i}return E.nCc(new E.b5S(v,q.a,new A.lZ6(a1),u,i,!1,M.fsM,n,m,o,p==null,i),x.gpH(),w,a2)},
$S:135}
A.lZ4.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fc(G.bj)
return null},
$S:0}
A.lZ6.prototype={
$1(d){return this.a.bw(G.bJ[d])},
$S:2}
A.lZ5.prototype={
$0(){return this.a.bw(G.o4)},
$S:0}
A.kP8.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.kP9(w),t=new A.kPa(v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return E.nBK(q,new A.kP5(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kP6(u),new A.kP7(u),L.ia,s,"Stint")},
$S:z+39}
A.kP9.prototype={
$1(d){var x=this.a
return new A.cmy(x.gfw(),x.e)},
$S:7}
A.kPa.prototype={
$1(d){var x=this.a,w=E.o5T(x.r,x.f,d)
if(x.c){x=w.b
return E.EB(w.ax,w.fx,w.R8,w.w,w.p1,w.y2,w.as,w.p3,w.bc,w.p4,w.cg,w.bX,w.a,w.y1,w.x2,Bl.i_,w.go,w.ah,w.x1,w.cz,w.to,w.Q,w.r,w.y,w.ch,w.U,w.dx,w.f,w.k1,w.fr,w.c_,w.xr,w.cy,w.at,w.z,w.c4,w.fy,w.L,w.bg,w.aE,w.c8,w.e,w.k4,w.cL,w.bH,w.aK,w.cp,w.bm,w.cx,w.d,w.cw,w.rx,w.k3,w.RG,w.be,w.ry,w.b8,w.b4,w.bo,w.cG,w.p2,w.k2,w.x,w.ay,w.CW,x,w.am,w.id,w.db,w.Y,w.ok,w.aC,w.dy,w.bP)}return w},
$S:z+40}
A.kP6.prototype={
$1(d){return B.a([A.nll(this.a)],y.R)},
$S:153}
A.kP7.prototype={
$1(d){return A.nll(this.a)},
$S:103}
A.kP5.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.x}else q=new B.c0(q)
q=r.oJ(!0,q)
r=this.a
x=B.az(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a2(0,new B.cH(C.cT,!u,!1,!1,u,C.aO),new A.kP3(r))}e.toString
return new P.hn(s,B.hx(Bk.Dq(new AN.hw(x,e,t),new A.kP4(r)),q),t)},
$S:z+27}
A.kP4.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.i8()},
$S:0}
A.kP3.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.hl()},
$S:0}
A.mdj.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:131};(function installTearOffs(){var x=a._instance_0u
x(A.c0n.prototype,"giv","cf",4)
var w
x(w=A.brO.prototype,"gic","hl",3)
x(w,"gip","ed",4)
x(w,"gkT","i8",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.i,[A.cMW,A.cNp,A.cMJ,A.cMO,A.bYn,A.brf,A.Ml,A.bmq,A.c6o,A.VR,A.dGj,A.drM,A.eee])
x(B.d8,[A.fzy,A.iFz,A.iFA,A.iK1,A.iK2,A.iG9,A.iGa,A.iK3,A.iK4,A.iGB,A.iGD,A.iGE,A.iGF,A.ij1,A.iiL,A.iiy,A.iiz,A.kgu,A.lmr,A.lmq,A.lmh,A.lkW,A.lkV,A.lkT,A.lkU,A.lhc,A.ljg,A.lhS,A.ljh,A.lji,A.lhQ,A.ljj,A.lhP,A.ljk,A.lhN,A.l9q,A.l8R,A.lgF,A.ldN,A.lca,A.lcb,A.lcc,A.lcd,A.le4,A.lcW,A.mcv,A.mcu,A.mcw,A.mc0,A.lrx,A.lrw,A.lyM,A.lta,A.lt9,A.ly1,A.lrh,A.lr4,A.lrg,A.lww,A.lwx,A.lwy,A.lwA,A.lwB,A.lwC,A.lwD,A.lwE,A.jGP,A.iNd,A.iNe,A.iNf,A.lMs,A.lO2,A.lFN,A.lHE,A.lIP,A.lIC,A.lHe,A.lHF,A.jNC,A.m0I,A.m0q,A.lZ6,A.kP9,A.kPa,A.kP6,A.kP7,A.mdj])
x(B.dR,[A.fBa,A.iGC,A.iiW,A.iiH,A.iir,A.iip,A.iiq,A.lfK,A.lhR,A.ljl,A.la2,A.la3,A.l9M,A.la5,A.l8S,A.l8I,A.l8T,A.l8U,A.lgY,A.lgM,A.lgd,A.lgm,A.lfq,A.lbr,A.lbT,A.lbS,A.lbR,A.ldl,A.ldm,A.mc1,A.lyF,A.lsE,A.lsc,A.ltM,A.lt0,A.ltW,A.lxW,A.lxE,A.lro,A.lqR,A.lut,A.lus,A.luq,A.lup,A.luo,A.jGG,A.iMJ,A.iMI,A.iMH,A.lOE,A.lMt,A.lMu,A.lMw,A.lId,A.lIB,A.lKm,A.lKn,A.lG7,A.m_x,A.m_y,A.m_z,A.m17,A.lZ4,A.lZ5,A.kP4,A.kP3])
w(A.b5R,B.aF)
x(B.hK,[A.dwP,A.ckd])
x(B.k,[A.c05,A.aVs,A.aU7,A.bRz,A.cmy])
x(B.m,[A.c0n,A.c9p,A.c0C,A.brO,A.eea])
x(B.dV,[A.iEY,A.iEZ,A.iKX,A.iKi,A.iGH,A.iGG,A.iiP,A.lm2,A.llO,A.lkR,A.lko,A.ljm,A.lhM,A.l9z,A.l9v,A.la1,A.laM,A.ldk,A.lcV,A.m4M,A.lym,A.lsF,A.lwF,A.iNI,A.lNB,A.lMx,A.lHG,A.lHH,A.lKx,A.lG6,A.jhC,A.ixT,A.m_1,A.kP8,A.kP5])})()
B.cz(b.typeUniverse,JSON.parse('{"cMW":{"i":[],"b":[]},"cNp":{"i":[],"b":[]},"cMJ":{"i":[],"b":[]},"b5R":{"aF":[],"aM":[],"b":[]},"cMO":{"i":[],"b":[]},"dwP":{"X":[]},"c05":{"k":[],"b":[]},"brf":{"i":[],"b":[]},"aVs":{"k":[],"b":[]},"aU7":{"k":[],"b":[]},"c0C":{"m":["aU7"]},"VR":{"i":[],"b":[]},"brO":{"m":["cmy"]},"bRz":{"k":[],"b":[]},"cmy":{"k":[],"b":[]},"c0n":{"m":["c05"]},"bYn":{"i":[],"b":[]},"c9p":{"m":["aVs<1>"]},"Ml":{"i":[],"b":[]},"bmq":{"i":[],"b":[]},"c6o":{"i":[],"b":[]},"ckd":{"X":[]},"dGj":{"i":[],"b":[]},"drM":{"i":[],"b":[]},"eee":{"i":[],"b":[]},"eea":{"m":["bRz"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eT"),k:x("aX"),I:x("e3"),V:x("o<cf>"),Z:x("o<f>"),i:x("o<L4>"),e:x("o<Zj>"),u:x("o<rB<en>>"),x:x("o<rB<uC>>"),o:x("o<rB<xd>>"),C:x("o<yC<l>>"),F:x("o<yC<ek>>"),G:x("o<yC<el>>"),g:x("o<Zo>"),D:x("o<a5a>"),v:x("o<ep>"),c:x("o<bV>"),r:x("o<cW>"),P:x("o<ej>"),U:x("o<+(dO<m<k>>,jv)>"),R:x("o<d5<@>>"),s:x("o<l>"),T:x("o<fu>"),p:x("o<b>"),n:x("o<r>"),L:x("o<bg?>"),J:x("rB<en>"),Q:x("rB<uC>"),a:x("rB<xd>"),Y:x("yC<l>"),q:x("yC<ek>"),d:x("yC<el>"),f:x("al<fk>"),z:x("al<m<k>>"),K:x("al<c0C>"),t:x("al<brO>"),w:x("eU"),W:x("en"),E:x("cW"),j:x("ew"),b:x("+(dO<m<k>>,jv)"),b0:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),cl:x("h_"),aa:x("ef"),N:x("l"),B:x("ek"),A:x("el"),m:x("uC"),aG:x("xd"),aF:x("lD<l>"),O:x("ay<l>"),cb:x("ay<l?>"),l:x("b"),aP:x("aJ<aD?>"),y:x("A"),bk:x("r"),S:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){M.dHp=new E.b5W(null,56,12,null)
M.dHJ=new E.L8(null,!0,null,null,null,null,C.H,null,!0,null)
M.fqc=new A.Ml(A3.v8,AV.oT)
M.fqn=new A.Ml(A4.rb,null)
M.fqq=new A.c6o(!0,8,AR.kR)
M.fsM=new A.eee(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pfM","obh",()=>{var w,v,u,t,s=B.a([],B.L("o<oL>"))
for(w=$.nrs(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(P.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["AMP5W3Q2ZN6scj9Rz9Rm6mISJ4s="]=a.current})($__dart_deferred_initializers__);