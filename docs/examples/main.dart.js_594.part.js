((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ad,G,S,Ae,Af,Y,Ag,T,Z,Ah,Ai,Aj,D,O,Ak,Al,L,A2,Am,An,A3,F,Ao,Ap,A_,Q,A4,Aq,U,Ar,As,At,A5,P,Au,A6,A7,Av,Aw,Ax,Ay,Az,A8,AA,AB,A9,Aa,AC,AD,M,H,K,AE,AF,AG,AH,AI,AJ,A={
eCn(d,e,f){return new A.ctD(d,f,e,null)},
ctD:function ctD(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
eCo:function eCo(d){this.a=d},
cuu:function cuu(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.r=f
_.w=g
_.x=h
_.y=i
_.a=j},
nO8(d){var x,w,v,u,t,s=null,r=Q.we(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aX(q)
w=new D.e(d.a.c.b.b).mF(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aX(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=M.dS
break A}t=M.eR
break A}r=A.n7l(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aX(o)
u=new D.e(d.a.c.b.b).mF(o)
return B.a([r,A.n7l(s,s,new D.e(d.a.c.b.b).pZ(n),w,s,x,u)],y.cR)},
owz(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpz(),t)
x=A.n7l(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nNO(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wc(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glb()
s=Q.wd(s)
return B.h(B.a([E.cuy(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),new E.buX(t.c,t.a,t.b,p,0,60,r,s,x)],y.p),C.k,x,C.b,C.j,12,C.c)},
nNv(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.cf(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.ca():m).b.f,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.cf(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.ca():m).b.f,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wa(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bv5(n,m,new A.kfz(d),new D.e(x.b.b).glb(),Q.wb(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.cuy(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),p],q),C.k,w,C.b,C.j,12,C.c)},
ozT(d){var x=null
return AF.vG(B.J(x,x,x,B.tS(C.m,x,d.e,C.dZ,B.uK(),new A.llB(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.llC(d),y.H)},
nPM(a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g=a0.a.c.gjo(),f=a0.a.c,e=f.c,d=J.hg(f.z.a[3])&&e.gne()
f=a0.a.c
x=a0.ayr(new D.e(f.b.b).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),!0)
w=a0.a.c.b.b
v=new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
u=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
u=E.nrB(new D.e(w).j("Clear","\u0645\u0633\u062d","\u30af\u30ea\u30a2","Leeren"),a0.f,v,h,new A.lj0(a0),u)
v=A.ozg(a0)
w=e.gj_()
t=a0.a
if(w===0)w=new D.e(t.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{w=t.c.b.b
w=new D.e(w).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(w).dI(e.gj_())+")"}v=E.kK(B.d(w,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,v)
w=a0.a.c
t=w.e
w=w.b.b
s=y.p
w=B.a([u,H.bc(K.L,B.a([v,E.kK(B.d(t?new D.e(w).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(w).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,new A.lj2(a0))],s),K.av,C.y,K.L,8,12,h)],s)
v=a0.a.c
if(v.e){u=y.N
v=new D.e(v.b.b).on(T.fI(v.d,u).a.a)
t=a0.c
t.toString
t=E.cf(t)
v=B.J(h,h,h,B.d(v,h,h,h,h,h,h,h,h,h,(t==null?$.ca():t).b.e,h,h,h,h,h),!1,h,h,h,h,h,!1,h,!1,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,!0,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,C.o,h)
t=a0.a.c
r=t.b.b
t=E.eCH(B.d(new D.e(r).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,t.gom())
r=new D.e(r).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
q=B.a([],y.o)
for(p=A.nPh(a0,T.fI(a0.a.c.d,u)),o=y.aF,n=0;n<3;++n){m=p[n].a
l=m[1]
k=m[2]
j=a0.a.c
i=B.mz(u)
i.D(0,j.d)
m=new T.lE(i,o).gaf(0)===0?h:m[3]
q.push(new E.Kc(m,h,new B.c4(l,h,h,h,h,h,h,h,h,h,h,h,h,h),k,h))}w.push(H.bc(K.L,B.a([v,t,E.n7b(q,r)],s),K.ax,C.y,K.L,12,12,h))}if(e.gj_()>0){v=B.a([],s)
u=e.a
if(u!==L.fl)v.push(A.nhq(a0,new D.e(a0.a.c.b.b).tk(u),new A.lj3(a0)))
for(u=e.d,u=u.gaO(u);u.B();){t=u.gF()
v.push(A.nhq(a0,a0.a.c.c4(t),new A.lj4(a0,t)))}for(u=e.e,u=u.gaO(u);u.B();){t=u.gF()
v.push(A.nhq(a0,a0.a.c.cW(t),new A.lj5(a0,t)))}w.push(Aa.i3(v,K.av,8,8))}w.push(a0.aDz(new A.lj6(g,d,a0)))
return E.nrw(A.aYo(B.h(w,C.k,I.fht,C.b,C.j,12,C.c),h,x),f.gdU())},
nhq(d,e,f){var x=null,w=B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.nrh(B.b6(S.es,x,x,x,x,x,x,x,x,x,x,x,x,x),w,new A.la6(f),!0)},
ozk(d){return new A.leB(d)},
nPz(d){var x
d.f.fK(K.ds)
x=d.a.c
new A.lg3().$1(x.c)
x.W()},
ozw(d,e){var x,w,v,u=null,t=e.a,s=y.N,r=B.cs([t],s),q=d.a.c,p=e.b,o=B.d(D.aW(p,q.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=q.c4(e.d)
x=d.a.c.b.b
w=x===F.ao?"\u060c ":" \xb7 "
x=B.d(q+w+new D.e(x).hI(e.f),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=d.a.c
if(q.e)q=T.fI(q.d,s).a.k(0,t)
else{q=q.as
q=(q==null?u:q.b.a)===t}v=E.CO(u,new A.lgg(d,e),q,!1,u,x,o,u,u)
o=d.c
o.toString
o=E.cf(o)
q=o==null?$.ca():o
o=d.a.c
if(o.e)o=v
else{o=o.b.b
x=y._
x=new E.bvc(v,B.a([new E.N9(B.d(e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.lgh(d,r,e),B.b6(S.cW,u,u,u,u,u,u,u,u,u,u,u,u,u),!1)],x),B.a([new E.N9(B.d(new D.e(d.a.c.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.lgi(d,r),B.b6(A9.nj,u,u,u,u,u,u,u,u,u,u,u,u,u),!0)],x),new G.ax(t,y.O))
o=x}o=B.a([H.R(o,1)],y.p)
x=d.a.c
if(x.e){t=T.fI(x.d,s).a.k(0,t)
o.push(new B.n(C.bG,E.n7d(new A.lgj(d,e),D.aW(p,d.a.c.b.b),t),u))}else{s=x.b.b
p=new D.e(s).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
o.push(A.oyA(d,r,p+(s===F.ao?"\u060c ":" \xb7 ")+t))}return new B.aA(q.a.c,!0,H.C(o,C.h,u,C.b,C.j,0,u,u),u)},
bpT(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpT=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cG(),$async$bpT)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpT,w)},
nPn(d,e){return A.bpT(d,e,new A.lfP(d,e))},
nPh(d,e){var x,w,v,u=e.gf9(e)&&J.n8(d.a.c.z.a[3],new A.l9U(e)).cK(0,new A.l9V()),t=d.a
if(u){x=t.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=t.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}t.toString
w=w.b.b
return B.a([new B.bn4([!1,S.cW,x,new A.l9W(d,e,u)]),new B.bn4([!1,AS.v3,new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.l9X(d,e)]),new B.bn4([!0,A9.nj,new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.l9Y(d,e)])],y.q)},
ej_(d,e){var x=0,w=B.ar(y.H),v,u,t,s,r,q,p
var $async$ej_=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:p=d.c
p.toString
v=d.a.c.b.b
u=new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
v=new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen")
t=B.a([],y.d)
for(s=y.P,r=0;r<3;++r){q=F.bh[r]
t.push(new E.QU(new B.N(D.aW(q.b,d.a.c.b.b),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),q.a,s))}x=2
return B.ae(E.o4c(t,v,p,u,y.N),$async$ej_)
case 2:q=g
x=q!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpT(d,e,new A.lfs(d,e,q)),$async$ej_)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ej_,w)},
oyA(d,e,f){var x,w,v,u,t,s,r=null,q=B.a([],y.V)
for(x=A.nPh(d,e),w=0;w<3;++w){v=x[w].a
u=v[2]
t=v[1]
s=v[0]
q.push(new E.CP(new B.N(u,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),v[3],new B.c4(t,r,r,r,r,r,r,r,r,r,r,r,r,r),s))}return E.nro(!0,new A.l9n(f),q,f)},
ld3(d){return A.oz_(d)},
oz_(d){var x=0,w=B.ar(y.H),v,u,t
var $async$ld3=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u={}
t=d.a.c.c
u.a=t.a
u.b=t.d
u.c=t.e
u.d=t.b
v=d.c
v.toString
x=2
return B.ae(A.njY(v,new A.ldZ(u,d),y.H),$async$ld3)
case 2:return B.ap(null,w)}})
return B.aq($async$ld3,w)},
ozg(d){return new A.leu(d)},
njY(d,e,f){if(B.a2(d,C.aa,y.w).w.a.a<600)return E.n_t(e,d,f)
return E.ewU(new A.mbF(e),d,f)},
oBM(d){var x=d.a.c,w=x.w
x=d.a_u(new D.e(x.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"))
return A.aYo(d.aDz(new A.lCu(w,d)),null,x)},
nQn(d){var x=null,w=d.a.c.b.b,v=w===F.ao,u=E.eE1(B.b6(v?A0.mW:Y.nl,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lB3(d),new D.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),t=H.R(new B.n(C.cH,new G.a5(new A.lB4(d),x),x),1)
return H.C(B.a([u,t,E.eE1(B.b6(v?Y.nl:A0.mW,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lB5(d),new D.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,0,x,x)},
oBu(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.ml(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gS()
x=(a0==null?C.w:a0).Z(1)>=1.6
if(a2.length===0)return E.afA(C.aC,d,d,N.Eg,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pt(a1,a4)
w=B.a([],y.Q)
for(v=a3.a.c.nj(a1),u=v.length,t=y.p,s=0;s<v.length;v.length===u||(0,B.H)(v),++s){r=v[s]
q=new D.e(a3.a.c.b.b).ni(r)
p=a3.a.c
p=new D.e(p.b.b).aX(p.hq(a1)[B.b5(r)-1])
o=B.a([],t)
for(n=C.d.gaO(a2),m=new B.mb(n,new A.lAW(r));m.B();){l=n.gF()
k=a3.a.c.b.b
j=l.a
i=D.aW(j[3],k)
k=new D.e(k).fO(j[5])
h=new D.e(a3.a.c.b.b).fO(j[1])
g=a3.a.c
f=g.b.b===F.ao?"\u060c ":" \xb7 "
g=g.c4(j[4])
e=x?"\n"+new D.e(a3.a.c.b.b).aX(j[1]-j[5]):""
j=x?d:new B.N(new D.e(a3.a.c.b.b).aX(j[1]-j[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.E7(new B.N(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(k+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d,j,d,d,!1,d,I.eu_,d))}w.push(new E.N4(new B.N(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,r,d))}return E.nrd(w,a0,AW.dF,!0,new A.lAX(a3,a1),y.k)},
lB9(d){var x=0,w=B.ar(y.H),v,u
var $async$lB9=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=d.c
u.toString
x=2
return B.ae(A.njY(u,new A.lBb(d),y.y),$async$lB9)
case 2:v=f
u=d.c
if(u!=null&&v===!0)E.n_w(u,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)
return B.ap(null,w)}})
return B.aq($async$lB9,w)},
nQp(d){return new A.lBo(d)},
oBH(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0="Fieldwork Studio",a1="Erscheinungsbild",a2="System",a3="Standard",a4="Weekly target",a5="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a6="Wochenziel",a7=a9.a.c.b,a8=a9.c
a8.toString
x=E.cf(a8)
if(x==null)x=$.ca()
a8=a9.a.c.b.b
w=D.aW(C.d.gai(F.bS).b,a8)
a8=a9.a_u(new D.e(a9.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"))
v=x.a
u=x.b
t=v.ax
s=y.p
v=E.buK(B.h(B.a([B.d(new D.e(a9.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto").toUpperCase(),d,d,d,d,d,d,d,d,d,u.r.u(t),d,d,d,d,d),B.d(w,d,d,d,d,d,d,d,d,d,u.b.u(t),d,d,d,d,d),B.d(new D.e(a9.a.c.b.b).j(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),d,d,d,d,d,d,d,d,d,u.d.u(t),d,d,d,d,d)],s),C.v,d,C.b,C.j,6,C.c),v.at,d,!0,d,C.br,d)
t=a9.a.c.b.b
u=B.d(new D.e(t).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
r=B.d("Stint",d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
u=B.h(B.a([v,E.QQ(B.a([E.CO(d,d,!1,d,d,B.d(new D.e(t).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r,d,d)],s),u,d),new B.a7(C.F,d,d,E.kK(B.d(new D.e(a9.a.c.b.b).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),AH.G2,!0,d,new A.lBY(a9)),d)],s),C.k,d,C.b,C.j,16,C.c)
r=a9.a.c.b.b
t=E.cuy(B.d(new D.e(r).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
v=new D.e(r).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de",a1)
r=new D.e(r).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de",a1)
q=a7.a
p=B.a([],y.c)
for(o=y.F,n=0;n<3;++n){m=L.iw[n]
l=new D.e(a9.a.c.b.b)
p.push(new E.Ke(m,new B.N([l.j(a2,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",a2),l.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),l.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][m.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o))}v=E.aYm(E.n7j(new A.lBZ(a7),p,r,q,y.h),!0,d,d,v,!1)
r=a9.a.c.b.b
q=new D.e(r).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
p=a7.d
if(p==null)p=0
o=y.J
r=B.a([new E.qp(0,B.d(new D.e(r).j(a2,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",a2),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o)],y.aZ)
l=y.i
k=B.cs([1,1.5,2],l)
j=a7.d
if(j!=null)k.E(0,j)
k=B.aL(k,k.$ti.c)
C.d.nv(k)
j=k.length
n=0
for(;n<k.length;k.length===j||(0,B.H)(k),++n){i=k[n]
h=new D.e(a9.a.c.b.b)
g=h.dI(C.i.a1(i*100))
f=g+"%"
r.push(new E.qp(i,new B.N(h.j(f,g+"\u066a",f,g+"\xa0%"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o))}r=E.aYq(d,r,q,new A.lC_(a7),p,l)
q=new D.e(a9.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
p=a7.b
o=B.a([],y.a)
for(l=y.Y,n=0;n<4;++n){e=F.i8[n]
o.push(new E.qp(e,new B.N(e.c,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),l))}q=E.aYq(d,o,q,new A.lC0(a7),p,y.aa)
p=a9.a
o=p.c.b.b
l=new D.e(o).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte")
p=p.d
k=y.u
k=B.a([new E.qp(R.xA,B.d(new D.e(o).j(a3,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a3),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k),new E.qp(V.o7,B.d(new D.e(o).j("Comfortable","\u0645\u0631\u064a\u062d\u0629","\u3086\u3063\u305f\u308a","Komfortabel"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k),new E.qp(R.hZ,B.d(new D.e(o).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k)],y.Z)
o=a9.a
p=E.aYq(d,k,l,o.e,p,y.by)
o=o.c.b.b
l=new D.e(o).j(a4,a5,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a6)
k=a7.e
return A.aYo(new A.bi9(!0,u,B.h(B.a([t,v,r,q,p,E.aYm(E.nry(new A.lC2(a9),5,60,5,new A.lC3(a7),new D.e(o).j(a4,a5,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a6),k/60),!0,d,d,l,!1)],s),C.k,d,C.b,C.j,16,C.c),d),d,a8)},
nhB(d,e){var x=e.a===C.I?0.17:0.05
x=B.z(e.r,e.w,x)
x.toString
return x},
oDH(d){var x,w=d.c
w.toString
x=E.cf(w)
if(x==null)x=$.ca()
w=d.cr3(new D.e(d.a.c.b.b).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),!0)
return A.aYo(d.aDz(new A.lNI(d,x)),null,w)},
oCB(d,e){var x,w,v,u,t,s,r,q=null,p="Running timer",o="\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644",n="Timer l\xe4uft",m=d.c
m.toString
x=E.cf(m)
if(x==null)x=$.ca()
m=d.a.c
w=D.aW(e.b,m.b.b)
v=m.c4(e.d)
m=d.a.c.z.a[4]
m=m==null?q:m.b
u=e.a
t=m===u
m=d.c
m.toString
m=B.S(m,C.z)
m=m==null?q:m.gS()
s=(m==null?C.w:m).Z(1)>=1.6
if(t){if(s)m=1/0
else{m=d.c
m.toString
m=B.a2(m,C.aa,y.w).w.a.a/3}r=new B.t(new B.D(0,m,0,1/0),A_.cJ(C.K,E.n7n(B.d(new D.e(d.a.c.b.b).j(p,o,"\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d",n),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),N.bgt),Z.aB),Au.kQ)}else r=q
m=B.a([w,v],y.s)
if(t)m.push(new D.e(d.a.c.b.b).j(p,o,"\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d",n))
return P.bB(q,!1,new A.lFg(e,w,s,r,v,x.a,d),e.y,q,!0,q,!0,q,q,!1,new G.ax("plan-"+u,y.O),!0,C.r,!1,q,q,q,new A.lFh(d,e),q,M.em,!1,q,C.d.aC(m,", "),q,q,q,q)},
oD6(a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1="action-first",a2=a3.c
a2.toString
x=E.cf(a2)
if(x==null)x=$.ca()
w=x.b
a2=a3.a.c
v=a2.z.a[4]
u=a2.jk("maya")
a2=v==null
t=!a2&&u!=null
s=x.a
r=t?s.ax:s.d
q=t?s.z:s.c
p=B.hQ(a3.a.c.z.a[0])
s=!t
o=!1
if(s)if(p!=null){o=p.a
o=o[3]==="maya"&&o[1]===F.lc}n=o?p:a0
o=a3.a.c.gj7()
m=B.aM(o).l("aV<1>")
l=B.aL(new B.aV(o,new A.lIL(v),m),m.l("b7.E"))
o=a3.a
if(t){m=o.c
k=new D.e(m.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln")}else{m=o.c
k=new D.e(m.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")}j=new A.lIQ(a3,k,l,x,w)
i=new A.lIN(n,a3,v,w,r)
h=B.b9(new E.nz(E.fT(a0,r,a0,a0,a0,a0,t?r:q,C.E,r,a0,a0,a0,C.E,a0,a0,C.n,0),a0,a0,As.ny),12,a0)
m=m.b
if(t){o.toString
o=new D.e(m.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")}else{o.toString
o=new D.e(m.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")}m=y.p
g=H.C(B.a([h,H.R(B.d(o.toUpperCase(),At.m7,a0,a0,a0,a0,a0,a0,a0,a0,w.r.u(r),a0,a0,a0,a0,a0),1)],m),C.h,a0,C.b,C.j,8,a0,a0)
o=a3.a
if(a2)f=i.$1(o.c.a.e.$0())
else{a2=o.c.jw(C.eI)
f=O.lm(new A.lIM(i),a3.a.c.a.e.$0(),a2,y.k)}a2=new A.lIO(a3,x,w)
o=t?"action-last":a1
e=a2.$4$primary(o,k,l.length===0?a0:j,s)
o=a3.a.c
d=a2.$4$primary(a1,new D.e(o.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),o.goq(),!0)
if(t){a2=a3.a.c.b.b
a2=D.aW(u.b,a2)}else{a2=a3.a
if(n==null)a2=new D.e(a2.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
else{a2=a2.c.b.b
a2=D.aW(n.a[4],a2)}}a2=B.a([g,f,B.d(a2,L.jg,a0,a0,a0,a0,a0,a0,a0,a0,w.c.u(r),a0,a0,a0,a0,a0)],m)
if(t){o=a3.a.c.c4(u.d)
o=B.jF(o," ","\xa0")
j=a3.a.c.b.b
i=j===F.ao?"\u060c ":" \xb7 "
a2.push(B.d(o+i+new D.e(j).oo(v.a),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))}else if(n!=null){o=a3.a.c
j=o.b.b
i=new D.e(j).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt")
j=j===F.ao?"\u060c ":" \xb7 "
a2.push(B.d(i+j+o.cW(n.a[3]),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))}if(s&&l.length===0)a2.push(B.d(new D.e(a3.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))
a2=B.a([A.nQE(a3,"timer-well",E.buK(B.h(a2,C.k,a0,C.b,C.j,6,C.c),q,a0,!0,a0,a0,a0))],m)
if(s)a2.push(e)
else a2.push(Aq.tq(d,a0,a0,a0,e,8))
return B.h(a2,C.k,L.iL,C.cU,C.j,16,C.c)},
nQE(d,e,f){var x,w=d.c
w.toString
w=E.cf(w)
x=(w==null?$.ca():w).w.a
return new B.n(new B.af(0,0,x.a,x.b),f,new G.ax("today-"+e,y.O))},
nQC(d,e,f,g,h,i){var x,w=null,v=d.c
v.toString
v=E.cf(v)
x=(v==null?$.ca():v).a
return A.nQE(d,e,P.bB(w,!1,new A.lFm(i,x,A.nhB(d,x),h),w,w,!0,w,!0,w,w,!1,w,!0,C.r,!1,w,w,w,g,w,M.ad,!1,w,f,w,w,w,w))},
oDl(d,e){var x,w,v,u,t,s=d.c
s.toString
x=E.cf(s)
if(x==null)x=$.ca()
w=x.b
v=d.a.c.hq(e)
u=C.d.bT(v,new A.lJQ())
s=B.a([],y.bJ)
for(t=0;t<7;++t)s.push(B.U(B.an(e),B.av(e),B.aF(e)+t,0,0,0,0))
return new G.a5(new A.lJR(s,d,v,u,x.a.d,w,new A.lJS(d,w),e),null)},
nKZ(d,e){var x=B.S(d,C.z)
x=x==null?null:x.gS()
return e>=780*C.i.G((x==null?C.w:x).Z(1),1,1.4)},
mYx(d){var x=0,w=B.ar(y.l),v
var $async$mYx=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.nZp(),$async$mYx)
case 3:v=new A.bR0(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mYx,w)},
c_m:function c_m(d,e,f){this.c=d
this.d=e
this.a=f},
c_E:function c_E(){var _=this
_.e=_.d=$
_.c=_.a=null},
iEp:function iEp(d){this.a=d},
iEq:function iEq(d){this.a=d},
iEZ:function iEZ(d){this.a=d},
iF_:function iF_(d){this.a=d},
iJX:function iJX(d,e){this.a=d
this.b=e},
iJA:function iJA(d,e,f){this.a=d
this.b=e
this.c=f},
iHG:function iHG(d){this.a=d},
iHv:function iHv(d){this.a=d},
iHw:function iHw(d,e){this.a=d
this.b=e},
iHx:function iHx(d,e){this.a=d
this.b=e},
iHF:function iHF(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iFx:function iFx(d,e){this.a=d
this.b=e},
iFy:function iFy(d,e){this.a=d
this.b=e},
iHy:function iHy(d,e){this.a=d
this.b=e},
iHz:function iHz(d,e){this.a=d
this.b=e},
iHA:function iHA(d,e){this.a=d
this.b=e},
iHB:function iHB(d,e){this.a=d
this.b=e},
iHC:function iHC(d,e){this.a=d
this.b=e},
iHD:function iHD(d,e){this.a=d
this.b=e},
dtH:function dtH(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
cjB:function cjB(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
lxQ:function lxQ(d,e){this.a=d
this.b=e},
lxP:function lxP(d,e){this.a=d
this.b=e},
lxO:function lxO(d,e){this.a=d
this.b=e},
lxM:function lxM(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lxK:function lxK(d){this.a=d},
lxL:function lxL(d,e,f){this.a=d
this.b=e
this.c=f},
lxJ:function lxJ(d,e,f){this.a=d
this.b=e
this.c=f},
lxN:function lxN(d,e){this.a=d
this.b=e},
kfz:function kfz(d){this.a=d},
llC:function llC(d){this.a=d},
llB:function llB(d){this.a=d},
ll7:function ll7(d){this.a=d},
lkT:function lkT(d){this.a=d},
lkF:function lkF(d){this.a=d},
lkm:function lkm(d){this.a=d},
lkl:function lkl(d,e){this.a=d
this.b=e},
lkj:function lkj(){},
lkh:function lkh(d,e){this.a=d
this.b=e},
lkk:function lkk(d){this.a=d},
lje:function lje(d){this.a=d},
ljf:function ljf(d,e){this.a=d
this.b=e},
lja:function lja(d){this.a=d},
lj0:function lj0(d){this.a=d},
lhn:function lhn(d){this.a=d},
lj2:function lj2(d){this.a=d},
lj3:function lj3(d){this.a=d},
lhm:function lhm(){},
lj4:function lj4(d,e){this.a=d
this.b=e},
lhl:function lhl(d){this.a=d},
lj5:function lj5(d,e){this.a=d
this.b=e},
lhk:function lhk(d){this.a=d},
lj6:function lj6(d,e,f){this.a=d
this.b=e
this.c=f},
la6:function la6(d){this.a=d},
leB:function leB(d){this.a=d},
lg3:function lg3(){},
lgg:function lgg(d,e){this.a=d
this.b=e},
lgh:function lgh(d,e,f){this.a=d
this.b=e
this.c=f},
lgf:function lgf(d,e,f){this.a=d
this.b=e
this.c=f},
lgi:function lgi(d,e){this.a=d
this.b=e},
lgj:function lgj(d,e){this.a=d
this.b=e},
lfP:function lfP(d,e){this.a=d
this.b=e},
lfD:function lfD(d,e){this.a=d
this.b=e},
l9U:function l9U(d){this.a=d},
l9V:function l9V(){},
l9W:function l9W(d,e,f){this.a=d
this.b=e
this.c=f},
l9M:function l9M(d,e,f){this.a=d
this.b=e
this.c=f},
l9X:function l9X(d,e){this.a=d
this.b=e},
l9Y:function l9Y(d,e){this.a=d
this.b=e},
lfs:function lfs(d,e,f){this.a=d
this.b=e
this.c=f},
l9n:function l9n(d){this.a=d},
leu:function leu(d){this.a=d},
ldZ:function ldZ(d,e){this.a=d
this.b=e},
ldT:function ldT(d){this.a=d},
ldS:function ldS(d,e){this.a=d
this.b=e},
ldB:function ldB(d,e){this.a=d
this.b=e},
ldj:function ldj(d,e){this.a=d
this.b=e},
ldC:function ldC(d,e){this.a=d
this.b=e},
ldi:function ldi(d,e){this.a=d
this.b=e},
ldD:function ldD(d,e){this.a=d
this.b=e},
ldh:function ldh(d,e){this.a=d
this.b=e},
ldE:function ldE(d,e){this.a=d
this.b=e},
ldg:function ldg(d,e){this.a=d
this.b=e},
ldG:function ldG(d,e,f){this.a=d
this.b=e
this.c=f},
ldf:function ldf(d){this.a=d},
ldH:function ldH(d,e){this.a=d
this.b=e},
mbF:function mbF(d){this.a=d},
lCu:function lCu(d,e){this.a=d
this.b=e},
lCn:function lCn(d,e){this.a=d
this.b=e},
lCk:function lCk(d){this.a=d},
lB3:function lB3(d){this.a=d},
lB4:function lB4(d){this.a=d},
lB2:function lB2(){},
lB5:function lB5(d){this.a=d},
lAX:function lAX(d,e){this.a=d
this.b=e},
lAW:function lAW(d){this.a=d},
lBo:function lBo(d){this.a=d},
lBb:function lBb(d){this.a=d},
lBa:function lBa(d){this.a=d},
lBY:function lBY(d){this.a=d},
lBZ:function lBZ(d){this.a=d},
lBG:function lBG(d,e){this.a=d
this.b=e},
lC_:function lC_(d){this.a=d},
lBF:function lBF(d,e){this.a=d
this.b=e},
lC0:function lC0(d){this.a=d},
lBE:function lBE(d,e){this.a=d
this.b=e},
lC2:function lC2(d){this.a=d},
lC3:function lC3(d){this.a=d},
lBD:function lBD(d,e){this.a=d
this.b=e},
c_P:function c_P(d,e){this.c=d
this.a=e},
dv7:function dv7(){this.d=$
this.c=this.a=null},
iO8:function iO8(d){this.a=d},
iNG:function iNG(d){this.a=d},
iN9:function iN9(d,e){this.a=d
this.b=e},
iNH:function iNH(d){this.a=d},
iN7:function iN7(d,e){this.a=d
this.b=e},
iNJ:function iNJ(d){this.a=d},
iN6:function iN6(d,e){this.a=d
this.b=e},
iNK:function iNK(d,e,f){this.a=d
this.b=e
this.c=f},
lNI:function lNI(d,e){this.a=d
this.b=e},
lMJ:function lMJ(d,e){this.a=d
this.b=e},
lMj:function lMj(){},
lMk:function lMk(d){this.a=d},
lMl:function lMl(d,e){this.a=d
this.b=e},
lMm:function lMm(d){this.a=d},
lN5:function lN5(){},
lFh:function lFh(d,e){this.a=d
this.b=e},
lFg:function lFg(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lIL:function lIL(d){this.a=d},
lIQ:function lIQ(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lIY:function lIY(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lIX:function lIX(d){this.a=d},
lIW:function lIW(d){this.a=d},
lIT:function lIT(d,e){this.a=d
this.b=e},
lIR:function lIR(d,e,f){this.a=d
this.b=e
this.c=f},
lIU:function lIU(d){this.a=d},
lIV:function lIV(d){this.a=d},
lIS:function lIS(d,e){this.a=d
this.b=e},
lIN:function lIN(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lIM:function lIM(d){this.a=d},
lIO:function lIO(d,e,f){this.a=d
this.b=e
this.c=f},
lIP:function lIP(d,e){this.a=d
this.b=e},
lFm:function lFm(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lJQ:function lJQ(){},
lJS:function lJS(d,e){this.a=d
this.b=e},
lJT:function lJT(d,e){this.a=d
this.b=e},
lJR:function lJR(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
lJP:function lJP(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
bht:function bht(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
chI:function chI(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
bph:function bph(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
kRf:function kRf(){},
kRa:function kRa(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
kR8:function kR8(d){this.a=d},
kR9:function kR9(d){this.a=d},
kRe:function kRe(d){this.a=d},
kRb:function kRb(d){this.a=d},
kRc:function kRc(d){this.a=d},
kRd:function kRd(d){this.a=d},
kRi:function kRi(d){this.a=d},
kRh:function kRh(d){this.a=d},
kRg:function kRg(d,e){this.a=d
this.b=e},
kR7:function kR7(d){this.a=d},
kR4:function kR4(d){this.a=d},
kR6:function kR6(){},
kR5:function kR5(d){this.a=d},
kRj:function kRj(d){this.a=d},
bi9:function bi9(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
iiP:function iiP(d){this.a=d},
bR0:function bR0(d,e){this.c=d
this.a=e},
d8v:function d8v(d){var _=this
_.d=$
_.e=d
_.f=!1
_.c=_.a=null},
hIn:function hIn(d){this.a=d},
hIz:function hIz(d,e){this.a=d
this.b=e},
hI2:function hI2(d,e){this.a=d
this.b=e},
hHV:function hHV(d,e,f){this.a=d
this.b=e
this.c=f},
hI1:function hI1(d,e){this.a=d
this.b=e},
hHI:function hHI(d){this.a=d},
hHJ:function hHJ(d){this.a=d},
doE:function doE(){},
iqI:function iqI(d){this.a=d},
edr:function edr(d){this.a=d},
aYo(d,e,f){return new E.QT(d,f,e,null)},
n7l(d,e,f,g,h,i,j){return new E.QV(g,i,j,d,h,!0,e,null,null,f,null)}},I,E,N,A0,A1,Ab,AK,AL,Ac,AM,AN,AO,AP,AQ,AR,AS,AT,AU,V,AV,AW,R,W,X
J=c[1]
B=c[0]
C=c[2]
Ad=c[371]
G=c[361]
S=c[614]
Ae=c[408]
Af=c[358]
Y=c[1027]
Ag=c[792]
T=c[360]
Z=c[456]
Ah=c[1025]
Ai=c[419]
Aj=c[354]
D=c[245]
O=c[240]
Ak=c[185]
Al=c[306]
L=c[989]
A2=c[192]
Am=c[279]
An=c[221]
A3=c[330]
F=c[986]
Ao=c[517]
Ap=c[314]
A_=c[352]
Q=c[220]
A4=c[992]
Aq=c[178]
U=c[210]
Ar=c[355]
As=c[1018]
At=c[1019]
A5=c[749]
P=c[347]
Au=c[997]
A6=c[329]
A7=c[372]
Av=c[217]
Aw=c[1017]
Ax=c[995]
Ay=c[994]
Az=c[996]
A8=c[254]
AA=c[441]
AB=c[541]
A9=c[894]
Aa=c[308]
AC=c[261]
AD=c[209]
M=c[364]
H=c[359]
K=c[381]
AE=c[275]
AF=c[236]
AG=c[228]
AH=c[1016]
AI=c[335]
AJ=c[1006]
A=a.updateHolder(c[32],A)
I=c[1024]
E=c[58]
N=c[514]
A0=c[1026]
A1=c[1033]
Ab=c[1030]
AK=c[1022]
AL=c[1023]
Ac=c[499]
AM=c[297]
AN=c[626]
AO=c[1032]
AP=c[339]
AQ=c[471]
AR=c[1031]
AS=c[1035]
AT=c[1029]
AU=c[1028]
V=c[1034]
AV=c[115]
AW=c[637]
R=c[1000]
W=c[311]
X=c[383]
A.ctD.prototype={
h(d){var x,w,v=E.cf(d)
if(v==null)v=$.ca()
x=y.L
v=E.zf(new Al.w(B.a([null,v.dx],x),C.n),C.Dz)
w=E.cf(d)
return new B.u(v.a,null,new E.aTj(this.e,!1,this.d,B.a([null,(w==null?$.ca():w).dx],x),new A.eCo(this),null),null)}}
A.cuu.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.cf(d)
if(h==null)h=$.ca()
x=B.a2(d,C.aa,y.w).w.a.a
w=j.r
v=w.length===0
u=!v&&x<600&&j.d
t=G.AJ(B.J(i,i,i,j.c,!0,i,i,i,i,i,!1,i,!0,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,C.o,i),d,u,!1,!1,!1)
s=B.a([],y.p)
s.push(H.R(t,1))
r=B.h(s,C.k,i,C.b,C.j,0,C.c)
if(v)return new B.aA(h.a.b,!0,r,i)
v=E.cf(d)
v=E.rm((v==null?$.ca():v).ay.d)
s=E.cf(d)
s=E.rm((s==null?$.ca():s).ay.d)
if(x<600)q=M.bl
else q=x<1024?M.cx:M.bM
p=B.a([],y.T)
for(o=w.length,n=0;n<w.length;w.length===o||(0,B.H)(w),++n){m=w[n]
l=m.c
k=E.n4(l)
if(k==null)k=""
p.push(new P.dU(k,m.a,l,!0,m))}return new B.aA(h.a.b,!0,AI.ur(r,E.o2P(),p,!1,q,i,i,E.nrA(j.y,i),new P.cg(v.a,s.b),j.x,j.w,j.d),i)}}
A.c_m.prototype={
p(){return new A.c_E()}}
A.c_E.prototype={
ged(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new H.cC(new B.dE(w,C.cK,C.bF),$.a4())}return v},
giQ(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new H.cC(new B.dE(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.ged(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giQ()
x.k1$=w
x.id$=0
this.R()},
cit(){var x=this,w=null,v=x.a
if(v.c.a.c.jG(v.d).length===0)return E.afA(C.aC,w,w,N.Eg,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.qJ(v.c.a.c,v.d,new A.iEp(x),new A.iEq(x),L.lt,w)},
b60(){return new AD.t7(new A.iEZ(this),new A.iF_(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cG(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iJX(this,d),null,this.a.c.a.c,null)}}
A.dtH.prototype={
h(d){var x=this.d.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),w=this.c,v=w.b,u=B.U(2020,1,1,0,0,0,0),t=B.U(2040,12,31,0,0,0,0)
return E.nrl($.dn(),this.e,u,x,t,w.gqG(),v.f)}}
A.cjB.prototype={
h(d){var x,w=this,v=null,u=B.d(w.c,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),t=B.S(d,C.z)
t=t==null?v:t.gS()
t=(t==null?C.w:t).Z(1)>=1.6?B.d(w.e.fO(w.d),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v):v
x=B.S(d,C.z)
x=x==null?v:x.gS()
x=(x==null?C.w:x).Z(1)>=1.6?v:w.e.fO(w.d)
return E.CO(v,new A.lxQ(w,d),!1,v,v,t,u,v,x)}}
A.c_P.prototype={
p(){return new A.dv7()}}
A.dv7.prototype={
gc_(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dn()
v=O.ui(x.i(0,B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc_()
x.k1$=$.a4()
x.id$=0
this.R()},
h(d){return new B.bv(new A.iO8(this),null,this.gc_(),null)}}
A.bht.prototype={
h(d){var x=B.bT([1,new Av.wD(this.e)],y.S,y.bA)
return A6.lT(null,B.a([new A6.fu(null,null,B.a([this.c,C.an,this.d],y.p))],y.aY),x,A7.dC,A7.fE)}}
A.chI.prototype={
p(){var x=null,w=y.z
return new A.bph(new B.al(x,y.r),new H.cC(K.bw,$.a4()),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.bph.prototype={
gfi(){var x=this.d
return x===$?this.d=Ak.zI(new A.kRf()):x},
m(){var x=this.f
x.k1$=$.a4()
x.id$=0
this.R()},
csD(d,e,f,g){var x=this.c
x.toString
return E.ewU(new A.kRa(d,null,f,e,!0),x,y.y)},
cG(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cG=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghT())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.ewU(new A.kRe(r),p,y.y),$async$cG)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jz()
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
return B.aq($async$cG,w)},
bv(d){return this.bmm(d)},
bmm(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bv=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cG(),$async$bv)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fh(null)
x=6
return B.ae($.aE.gpl(),$async$bv)
case 6:case 5:if(u.c!=null)u.a.c.fe(d)
case 1:return B.ap(v,w)}})
return B.aq($async$bv,w)},
dt(d){return this.cGZ(d)},
cGZ(d){var x=0,w=B.ar(y.H),v=this,u,t
var $async$dt=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cG(),$async$dt)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fh(d)
return B.ap(null,w)}})
return B.aq($async$dt,w)},
hl(){var x=this,w=x.a.c,v=!1
if(w.f)if(!x.r)if(w.r===F.d7){w=w.as
w=(w==null?null:w.ghT())===!0&&x.a.c.jz()}else w=v
else w=v
else w=v
if(w){An.wp()
w=x.gfi()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.n_w(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
ec(){var x=0,w=B.ar(y.H),v=this,u
var $async$ec=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(F.bj),$async$ec)
case 2:if(v.c!=null&&v.a.c.r===F.bj){u=v.a.c
u.fe(F.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ec,w)},
i5(){var x=0,w=B.ar(y.H),v,u=this,t,s
var $async$i5=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:s=u.a.c
if(!s.f||u.r||s.CW!=null){x=1
break}s=u.c
s.toString
x=3
return B.ae(E.ewU(new A.kRi(u),s,y.g),$async$i5)
case 3:t=e
if(u.c!=null)if(t!=null)t.b.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$i5,w)},
ays(d,e,f){var x,w,v,u,t,s=this,r=null,q="Commands",p=B.d(d,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),o=B.a([],y.p)
if(e){x=s.a.c
o.push(A.eCn(AK.v7,x.gdU(),new D.e(x.b.b).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")))}if(f)o.push(A.eCn(AL.C5,s.gip(),new D.e(s.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")))
x=f?s.z:r
w=s.c
w.toString
w=B.a2(w,C.aa,y.w).w
v=s.c
v.toString
v=B.S(v,C.z)
v=v==null?r:v.gS()
v=(v==null?C.w:v).Z(1)
u=s.gkT()
t=s.a
o.push(new G.co(w.a.a/v>=240?new B.n(C.bG,E.eCH(B.d(new D.e(t.c.b.b).j(q,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,u),r):A.eCn(Ac.k3,u,new D.e(t.c.b.b).j(q,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")),x))
return E.eCm(o,r,p)},
a_u(d){return this.ays(d,!1,!1)},
ayr(d,e){return this.ays(d,e,!1)},
cr3(d,e){return this.ays(d,!1,e)},
h(d){return new B.bv(new A.kR7(this),null,this.a.c,null)},
aDz(d){var x,w,v,u=null,t=this.a.c
switch(t.y.a){case 1:t=d.$0()
break
case 0:t=B.J(u,u,u,I.ccT,!1,u,u,u,u,u,!1,u,!1,u,u,u,u,u,u,u,u,u,u,u,u,u,new D.e(t.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen"),u,u,!0,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.o,u)
break
case 2:x=t.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=this.c
v.toString
w=E.afA(B.a([E.N3(!1,B.d(P.T(v).ghQ(),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,t.gdU())],y.p),u,x,N.ajg,w)
t=w
break
default:t=u}return t},
aGx(d){var x,w,v,u,t,s=this,r="Hours logged",q="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",p="Erfasste Stunden",o=B.a([],y.s)
for(x=0;x<7;++x){w=s.a.c.b.b
v=B.U(B.an(d),B.av(d),B.aF(d)+x,0,0,0,0)
o.push(w===F.ao?F.cd[B.b5(v)-1]:new D.e(w).gcr()[B.b5(v)-1])}w=new D.e(s.a.c.b.b).j(r,q,"\u8a18\u9332\u3057\u305f\u6642\u9593",p)
v=B.a([],y.cw)
for(u=s.a.c.hq(d),t=0;t<7;++t)v.push(u[t]/60)
u=s.c
u.toString
u=E.cf(u)
w=B.a([new E.CR(w,v,(u==null?$.ca():u).a.d)],y.bO)
v=new D.e(s.a.c.b.b).j(r,q,"\u8a18\u9332\u3057\u305f\u6642\u9593",p)
u=s.c
u.toString
u=B.S(u,C.z)
u=u==null?null:u.gS()
return E.nrf(132+56*C.i.G((u==null?C.w:u).Z(1)-1,0,1),o,v,w,new Af.r8("","",null,new A.kRj(s)))}}
A.bi9.prototype={
h(d){return new G.a5(new A.iiP(this),null)}}
A.bR0.prototype={
p(){return new A.d8v(new B.al(null,y.K))}}
A.d8v.prototype={
gw9(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oG()
w=O.uy(x,v.a.c,$.oab())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gw9().m()
this.R()},
h(d){return new B.bv(new A.hIn(this),null,this.gw9().b,null)}}
A.doE.prototype={
n5(d){return C.d.cg(L.i9,new A.iqI(d))},
ir(d){var x=d.gft()==="en"?N.ajn:new A.edr(new D.e(AV.hp2(d.gft())))
return new B.hU(x,y.ak)},
mQ(d){return!1}}
A.edr.prototype={
a30(d){var x=this.a,w=d===1,v=w?"1 row":""+d+" rows",u=x.dI(d),t=""+d
w=w?"1 Zeile":t+" Zeilen"
return x.j(v,"\u0639\u062f\u062f \u0627\u0644\u0635\u0641\u0648\u0641: "+u,t+"\u884c",w)}}
var z=a.updateTypes(["~(k0)","A(ha)","N7(c)","bX<~>()","a2g(c)","a5()","afv(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","b8(c,cC,~()?)","zE<~>(fD)","a5(c,b?)","ka<l>(c,D)","afw<~>(b(c))","QT(c)","d6(c,f,A,w)","k9<a8?>(c,b?)","afu(c,~(),A)","~(el)","~(ek)","eH(c,D)","~(en)","~(ef)","l(r,ff)","aYn(c,iF<aX>)","E7(c,Y<V>,b?)","~(bV)","ho(c,b?)","nz(c,b?)","CQ(c,bV,Y<V>)","nz(c,Y<V>,b?)","b(l,l,l,vK)","~()","a2l(b)","bv(c,e0)","~(FO)","l(r,l,ff)","afs(c,b?)","HS(dC)","~(r9)","~(eS)"])
A.eCo.prototype={
$4(d,e,f,g){var x=null,w=g.gaq()
if(w==null)w=24
return B.Q(B.bs(this.a.c,new B.bb(w,x,x,x,x,e,x,x,x)),x,x)},
$S:z+13}
A.iEp.prototype={
$2(d,e){var x=null,w=this.a.c
w.toString
w=E.cf(w)
return B.d(e,x,x,x,x,x,x,x,x,x,(w==null?$.ca():w).b.f,C.a1,x,x,x,x)},
$S:59}
A.iEq.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?M.cf:M.eZ
x=v.cW(x)
v=t[0]
return E.odm(null,e.c,x,w,t[3],u,v)},
$S:z+6}
A.iEZ.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iF_.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return H.C(B.a([H.R(E.Na(x,!1,e,x,!0,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.eE1(Ah.qb,f,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,12,x,x)},
$S:z+7}
A.iJX.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iJA(x,v,this.b),null,v,null)},
$S:12}
A.iJA.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2="Erledigt",a3="Reminder",a4="Erinnerung",a5=this.a,a6=this.b,a7=a5.a.c.a.c.jG(a6.b.a),a8=a5.a.c.a.c.x===F.h7,a9=B.a2(this.c,C.aa,y.w).w.a.a>=600,b0=a6.b,b1=a6.c?a6.jl(new D.e(a5.a.c.a.c.b.b)):C.dE,b2=a5.a,b3=b2.c.a.c.b.b,b4=B.d(new D.e(b3).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
b3=E.eCm(C.aC,A.eCn(B.b6(b3===F.ao?A0.mW:Y.nl,h,h,h,h,h,h,h,h,h,h,h,h,h),a5.giv(),new D.e(b3).j("Back","\u0631\u062c\u0648\u0639","\u623b\u308b","Zur\xfcck")),b4)
if(a8){b4=a9?h:a5.b60()
x=b4
b4=b2
b2=x}else{b2=a6.ghT()?a5.a.c.gi9():h
b4=a5.a
b2=E.N3(!1,B.d(new D.e(b4.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,h,b2)}b4=b4.c.a.c
w=b4.x
b4=b4.b.b
v=y.p
b4=B.a([E.n7m(new A.iHv(a5),w.a,B.a([B.d(new D.e(b4).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new D.e(b4).pJ(a7.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a8){a6=B.a([a5.cit()],v)
if(a9)a6.push(a5.b60())
C.d.D(b4,a6)}else{w=E.n7n(B.d(b0.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),N.ajh)
u=new D.e(a5.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.Na(h,!1,a5.ged(),h,!0,b1.v(0,"title"),h,h,h,h,h,h,h,h,u,1,h,!1,new A.iHw(a5,a6),h,h,h,h,h,h,h)
t=new D.e(a5.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.Na(h,!1,a5.giQ(),h,!0,h,h,h,h,h,h,h,h,h,t,5,3,!1,new A.iHx(a5,a6),h,h,h,h,h,h,h)
s=a5.a.c.a.c.b.b
r=b1.v(0,"due")
q=new D.e(a5.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e)
p=b1.v(0,"estimate")
o=a5.a.c.a.c.b.b
q=E.aYm(new B.a7(C.F,h,h,E.nrE(480,5,new A.iHy(a6,b0),new D.e(o).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),b0.r),h),!0,p,h,q,!1)
p=new D.e(o).j(d,a0,"\u512a\u5148\u5ea6",a1)
o=new D.e(o).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.G)
for(m=y.X,l=0;l<3;++l){k=L.j3[l]
j=new D.e(a5.a.c.a.c.b.b)
n.push(new E.Ke(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}p=E.aYm(E.n7j(new A.iHz(a6,b0),n,o,b0.w,y.W),!0,h,h,p,!1)
o=new D.e(a5.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
n=B.a([],v)
for(m=b0.x.a,l=0;l<3;++l){i=F.hQ[l]
j=new D.e(a5.a.c.a.c.b.b)
n.push(new E.buO(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iHA(a6,i),h,h))}o=E.aYm(Aa.i3(n,K.av,8,8),!0,h,h,o,!1)
n=a5.a.c.a.c.b.b
m=b0.z
n=B.a([E.CO(h,h,!1,h,h,h,B.d(new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),E.n7d(new A.iHB(a6,b0),new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),b0.y),h),E.CO(h,h,!1,h,h,h,B.d(new D.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),E.nrG(new A.iHC(a6,b0),new D.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),m),h)],v)
if(m){m=a5.a.c.a.c.b.b
n.push(new A.cjB(new D.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b0.Q,new D.e(m),new A.iHD(a6,b0),h))}C.d.D(b4,B.a([new B.a7(C.F,h,h,w,h),u,t,new G.a5(new A.iHF(a5,b0,b1,a6),h),new A.dtH(a6,new D.e(s),r,h),q,p,o,E.QQ(n,h,h)],v))}return H.pL(!1,A.aYo(B.h(b4,C.k,h,C.b,C.j,16,C.c),b2,b3),new A.iHG(a5),y.cM)},
$S:z+14}
A.iHG.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iHv.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=AU.ln[d]
x.W()
return null},
$S:2}
A.iHw.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iHx.prototype={
$1(d){return this.b.oP(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iHF.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=B.a2(d,C.aa,y.w).w,j=e.b
if(j>=600){x=B.S(d,C.z)
x=x==null?l:x.gS()
w=(x==null?C.w:x).Z(1)<1.5}else w=!1
if(!(k.a.a<600))j=C.i.G(w?(j-16)/2:j,0,320)
k=m.a
x=new D.e(k.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
v=y.s
u=B.a([],v)
for(t=0;t<3;++t)u.push(F.bh[t].a)
s=m.b
r=m.c
q=m.d
p=y.N
u=E.n7f(k.a.c.a.c.gkX(),l,r.v(0,"project"),l,x,new A.iFx(q,s),u,s.d,p)
x=k.a.c.a.c.b.b
o=new D.e(x).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=new D.e(x).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
x=new D.e(x).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder")
v=B.a([],v)
for(t=0;t<5;++t)v.push(F.bS[t].a)
return H.bc(K.L,B.a([new B.u(j,l,u,l),new B.u(j,l,E.n7f(k.a.c.a.c.gkU(),x,r.v(0,"assignee"),n,o,new A.iFy(q,s),v,s.e,p),l)],y.p),K.av,C.y,K.L,16,16,l)},
$S:z+18}
A.iFx.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:1}
A.iFy.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:1}
A.iHy.prototype={
$1(d){var x=this.a
x.b=this.b.oz(d)
x.W()
return null},
$S:2}
A.iHz.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:z+19}
A.iHA.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iHB.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d)
x.W()
return null},
$S:23}
A.iHC.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iHD.prototype={
$1(d){var x=this.a
x.b=this.b.oE(d)
x.W()
return null},
$S:2}
A.lxQ.prototype={
$0(){return this.blM()},
blM(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.d
t.a=new E.Nc(C.q.cs(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.ae(E.n_t(new A.lxP(t,s),r,y.j),$async$$0)
case 2:u=e
if(r.e!=null&&u!=null)s.f.$1(u.a*60+u.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lxP.prototype={
$1(d){var x=null,w=this.b
return E.cuz(new A8.fg(new A.lxO(this.a,w),x),x,x,B.d(w.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
$S:z+2}
A.lxO.prototype={
$2(d,e){var x,w,v,u,t=null,s=y.p,r=B.a([],s)
for(x=[!0,!1],w=this.a,v=this.b,u=0;u<2;++u)r.push(new B.aI(new A.lxM(w,v,x[u],e),t))
return B.h(B.a([H.bc(K.L,r,K.av,C.y,K.L,8,16,t),E.N3(!1,B.d(P.T(d).gm4(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,t,new A.lxN(w,d))],s),C.k,t,C.b,C.j,16,C.c)},
$S:126}
A.lxM.prototype={
$1(d){var x,w,v,u=this,t=null,s=P.T(d),r=u.c,q=r?s.geB():s.geH(),p=B.d(q,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),o=r?24:60,n=y.S,m=J.kz(o,n)
for(x=0;x<o;++x)m[x]=x
w=u.a
v=w.a
v=r?v.a:v.b
return B.h(B.a([new E.aYj(p,!0,t,t),E.nrJ(m,new A.lxK(u.b),new A.lxL(w,u.d,r),q,v,100,n)],y.p),C.v,t,C.b,C.f,0,C.c)},
$S:182}
A.lxK.prototype={
$1(d){var x=this.a.e
return C.A.dY(x.dI(d),2,x.dI(0))},
$S:21}
A.lxL.prototype={
$1(d){return this.b.$1(new A.lxJ(this.a,this.c,d))},
$S:2}
A.lxJ.prototype={
$0(){var x=this,w=x.b,v=w?x.c:x.a.a.a
w=w?x.a.a.b:x.c
return x.a.a=new E.Nc(v,w)},
$S:0}
A.lxN.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.kfz.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d))},
$S:4}
A.llC.prototype={
$1(d){var x=this.a.e.gbc()
return x==null?null:x.iT()},
$S:96}
A.llB.prototype={
$1(d){return Aj.zF(new A.ll7(this.a),C.ac,null,C.ac,y.H)},
$S:z+8}
A.ll7.prototype={
$3(d,e,f){var x=this.a
return new B.bv(new A.lkT(x),null,x.a.c,null)},
$S:254}
A.lkT.prototype={
$2(d,e){return new G.a5(new A.lkF(this.a),null)},
$S:z+9}
A.lkF.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vX(new A.lkh(w,x),new A.lkj(),new A.lkk(w),new A.lkl(w,x),484,new A.lkm(w),v,null,y.N)},
$S:z+10}
A.lkm.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:61}
A.lkl.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.gfi()
if(AC.P8(B.a2(d,C.aa,y.w).w.a.a).a>=2){x=E.cf(d)
if(x==null)x=$.ca()
w=E.cf(d)
if(w==null)w=$.ca()
u=new B.ad(new B.ai(v,v,new B.iS(C.p,C.p,new B.at(x.a.d,w.e,C.O,-1),C.p),v,v,v,v,C.V),C.cM,A.nPM(u),v)}else u=A.nPM(u)
return t.rB(u,this.b)},
$S:7}
A.lkj.prototype={
$1(d){return E.n7i(d,null,y.H)},
$S:z+11}
A.lkh.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new A.c_m(x,e,new G.ax(e,y.O)),this.b)},
$S:89}
A.lkk.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=null,n=this.a,m=n.a.c,l=E.eCm(C.aC,o,B.d(new D.e(m.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o))
m=m.y===L.eq&&m.gjo().length!==0
x=n.a.c.b.b
w=B.d(new D.e(x).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=y.p
m=B.a([AE.oY(E.afA(C.aC,I.dDU,B.d(new D.e(x).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),N.Eg,w),!1,!1,!1,m)],v)
x=n.a.c
if(x.y===L.eq&&x.gj7().length!==0){x=B.d(new D.e(n.a.c.b.b).j("By project","\u062d\u0633\u0628 \u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u5225","Nach Projekt"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=B.a([],v)
for(w=y.R,u=0;u<3;++u){t=F.bh[u]
s=n.a.c
r=s.b.b
q=D.aW(t.b,r)
p=new D.e(r).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben")
s=s.gj7()
s=new D.e(r).dI(new B.aV(s,new A.lje(t),B.aM(s).l("aV<1>")).gaf(0))
r=n.c.q(w)
r=r==null?o:r.w.c
if(r==null)r=$.ca()
v.push(new E.E7(new B.N(q,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),new B.N(p,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,new B.N(s,o,r.b.b,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,new A.ljf(n,t),!1,o,o,o))}m.push(E.QQ(v,x,o))}return A.aYo(B.h(m,C.k,o,C.b,C.j,24,C.c),o,l)},
$S:z+12}
A.lje.prototype={
$1(d){return d.d===this.a.a},
$S:z+1}
A.ljf.prototype={
$0(){var x=this.a.a.c
new A.lja(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lja.prototype={
$1(d){d.a=L.Ih
d.d=B.cs([this.a.a],y.N)},
$S:z+0}
A.lj0.prototype={
$1(d){var x=this.a.a.c
new A.lhn(d).$1(x.c)
x.W()
return null},
$S:1}
A.lhn.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lj2.prototype={
$0(){return this.a.a.c.oW()},
$S:0}
A.lj3.prototype={
$0(){var x=this.a.a.c
new A.lhm().$1(x.c)
x.W()
return null},
$S:0}
A.lhm.prototype={
$1(d){return d.a=L.fl},
$S:z+0}
A.lj4.prototype={
$0(){var x=this.a.a.c
new A.lhl(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lhl.prototype={
$1(d){var x=B.aR(d.d,y.N)
x.az(0,this.a)
return d.d=x},
$S:z+0}
A.lj5.prototype={
$0(){var x=this.a.a.c
new A.lhk(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lhk.prototype={
$1(d){var x=B.aR(d.e,y.N)
x.az(0,this.a)
return d.e=x},
$S:z+0}
A.lj6.prototype={
$0(){var x,w,v,u,t,s=this,r=null,q=s.a,p=q.length
if(p===0){q=s.b
p=s.c
x=p.a
if(q){w=new D.e(x.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=w
w=x
x=v}else{w=new D.e(x.c.b.b).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
v=w
w=x
x=v}x=B.d(x,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=w.c
w=B.d(q?new D.e(w.b.b).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."):new D.e(w.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
u=B.a([],y.p)
if(q){q=A.ozk(p)
u.push(E.kK(B.d(new D.e(p.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,!1,r,q))}q=E.afA(u,r,w,N.Eg,x)}else{x=s.c
p=B.d(new D.e(x.a.c.b.b).oj(p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=B.a([],y.p)
for(u=q.length,t=0;t<q.length;q.length===u||(0,B.H)(q),++t)w.push(A.ozw(x,q[t]))
q=E.QQ(w,p,AT.ah8)}return q},
$S:289}
A.la6.prototype={
$1(d){return this.a.$0()},
$S:3}
A.leB.prototype={
$0(){return A.nPz(this.a)},
$S:0}
A.lg3.prototype={
$1(d){return d.lm()},
$S:z+0}
A.lgg.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.lgh.prototype={
$0(){var x=this.a,w=this.b
return A.bpT(x,w,new A.lgf(x,w,this.c))},
$S:0}
A.lgf.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c.y)},
$S:0}
A.lgi.prototype={
$0(){return A.nPn(this.a,this.b)},
$S:0}
A.lgj.prototype={
$1(d){return this.a.a.c.mz(this.b.a)},
$S:23}
A.lfP.prototype={
$0(){var x=this.a,w=x.a.c.oH(this.b),v=x.gfi(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.n_w(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.lfD(x,w))},
$S:0}
A.lfD.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oR(this.b)
x.z=w.giV()
x.W()
return null},
$S:0}
A.l9U.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.l9V.prototype={
$1(d){return d.y},
$S:z+1}
A.l9W.prototype={
$0(){var x=this.a,w=this.b
return A.bpT(x,w,new A.l9M(x,w,this.c))},
$S:0}
A.l9M.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c)},
$S:0}
A.l9X.prototype={
$0(){return A.ej_(this.a,this.b)},
$S:0}
A.l9Y.prototype={
$0(){return A.nPn(this.a,this.b)},
$S:0}
A.lfs.prototype={
$0(){return this.a.a.c.ow(this.b,this.c)},
$S:0}
A.l9n.prototype={
$3(d,e,f){return new E.afu(e,Ag.nS,this.a,N.b5i,null)},
$S:z+15}
A.leu.prototype={
$0(){return A.ld3(this.a)},
$S:9}
A.ldZ.prototype={
$1(d){var x=null,w=this.b
return E.cuz(new A8.fg(new A.ldS(this.a,w),x),x,new A.ldT(d),B.d(new D.e(w.a.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
$S:z+2}
A.ldT.prototype={
$0(){return B.aB(this.a,!1).eG()},
$S:0}
A.ldS.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=this.b,n=new D.e(o.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status"),m=B.a([],y.f)
for(x=y.m,w=0;w<3;++w){v=L.iV[w]
u=new D.e(o.a.c.b.b)
m.push(new E.qp(v,new B.N([u.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),u.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),u.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][v.a],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x))}x=this.a
n=E.aYq(p,m,n,new A.ldB(x,e),x.a,y.A)
m=new D.e(o.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
u=B.a([],y.n)
for(t=y.e,w=0;w<3;++w){v=L.iZ[w]
s=new D.e(o.a.c.b.b)
u.push(new E.qp(v,new B.N([s.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),s.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),s.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][v.a],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),t))}t=y.p
m=B.a([n,E.aYq(p,u,m,new A.ldC(x,e),x.d,y.B)],t)
u=new D.e(o.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
s=B.a([],n)
for(w=0;w<3;++w)s.push(F.bh[w].a)
r=o.a.c
q=y.N
s=E.n7e(p,p,r.gkX(),u,new A.ldD(x,e),s,p,x.b,q)
r=new D.e(r.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(w=0;w<5;++w)n.push(F.bS[w].a)
n=B.a([s,E.n7e(p,p,o.a.c.gkU(),r,new A.ldE(x,e),n,p,x.c,q)],t)
u=o.a.c.b.b
return B.h(B.a([new U.hI(m,180,16,p),new U.hI(n,180,16,p),H.bc(K.L,B.a([E.N3(!1,B.d(new D.e(u).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p,new A.ldG(x,o,d)),E.kK(B.d(new D.e(u).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,new A.ldH(o,d))],t),K.av,C.y,K.L,8,12,p)],t),C.k,p,C.b,C.j,16,C.c)},
$S:126}
A.ldB.prototype={
$1(d){return this.b.$1(new A.ldj(this.a,d))},
$S:z+16}
A.ldj.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ldC.prototype={
$1(d){return this.b.$1(new A.ldi(this.a,d))},
$S:z+17}
A.ldi.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.ldD.prototype={
$1(d){return this.b.$1(new A.ldh(this.a,d))},
$S:17}
A.ldh.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.ldE.prototype={
$1(d){return this.b.$1(new A.ldg(this.a,d))},
$S:17}
A.ldg.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.ldG.prototype={
$0(){var x=this.b.a.c
new A.ldf(this.a).$1(x.c)
x.W()
B.aB(this.c,!1).aQ(null)},
$S:0}
A.ldf.prototype={
$1(d){var x=this.a
d.a=x.a
d.d=x.b
d.e=x.c
d.b=x.d},
$S:z+0}
A.ldH.prototype={
$0(){A.nPz(this.a)
B.aB(this.b,!1).aQ(null)},
$S:0}
A.mbF.prototype={
$1(d){return new B.t(new B.D(0,480,0,B.a2(d,C.aa,y.w).w.a.b*0.8),this.a.$1(d),null)},
$S:214}
A.lCu.prototype={
$0(){return new G.a5(new A.lCn(this.a,this.b),null)},
$S:z+5}
A.lCn.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=a0.b,i=A.nKZ(d,j),h=this.a.a,g=this.b,f=y.p,e=B.a([],f)
for(x=0;x<2;++x){w=A4.eL[x]
v=new D.e(g.a.c.b.b)
e.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k))}u=E.n7m(new A.lCk(g),h,e)
e=B.a([],f)
if(i){v=H.R(u,1)
t=B.S(d,C.z)
t=t==null?k:t.gS()
e.push(H.C(B.a([v,new B.u(200+(t==null?C.w:t).Z(120),k,A.nQn(g),k)],f),C.h,k,C.b,C.j,32,k,k))}else e.push(B.h(B.a([u,A.nQn(g)],f),C.k,k,C.b,C.j,16,C.c))
switch(h){case 0:j=g.a.c
s=j.jc(j.Q)
j=g.a.c
r=j.b.e
q=AG.vc(j)
j=g.c
j.toString
j=B.S(j,C.z)
j=j==null?k:j.gS()
p=(j==null?C.w:j).Z(1)
j=g.c
j.toString
j=E.cf(j)
o=(j==null?$.ca():j).b
j=g.a.c.b.b
h=new D.e(j).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
v=new D.e(j).gn4()
n=E.nrn(k,h,k,q.b,k,new D.e(j).ps(s,r),168*C.i.G(p,1,1.6),q.a,v)
v=g.a.c.b.b
m=B.h(B.a([B.d(new D.e(v).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),k,k,k,k,k,k,k,k,k,o.r,k,k,k,k,k),B.d(new D.e(v).aX(r),k,k,k,k,k,k,k,k,k,o.b,k,k,k,k,k),B.d(new D.e(g.a.c.b.b).oV(s,r),k,k,k,k,k,k,k,k,k,o.f,k,k,k,k,k)],f),C.v,k,C.b,C.j,4,C.c)
j=B.a([E.buK(p>1.4?B.h(B.a([B.Q(n,k,k),m],f),C.k,k,C.b,C.j,16,C.c):H.C(B.a([n,H.R(m,1)],f),C.h,k,C.b,C.j,16,k,k),k,k,!1,k,k,k)],f)
if(s>0)j.push(g.aGx(g.a.c.Q))
h=A.nQp(g)
j.push(new B.a7(C.F,k,k,E.N3(!1,B.d(new D.e(g.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),Ai.el,k,h),k))
g=new A.bi9(!1,B.h(j,C.k,k,C.b,C.j,16,C.c),A.oBu(g,i),k)
j=g
break
case 1:j=i?(j-32)/2:k
l=A.owz(g)
if(j==null){j=B.a([new U.hI(A.nO8(g),150,12,k),A.nNO(g)],f)
if(l!=null)j.push(l)
j.push(A.nNv(g,220))}else{h=B.aL(A.nO8(g),y.l)
if(l!=null)h.push(l)
j=B.a([new U.hI(h,150,12,k),new A.bi9(!1,A.nNO(g),A.nNv(g,Math.max(220,j*7/12-31)),k)],f)}j=B.h(j,C.k,k,C.b,C.j,24,C.c)
break
default:j=k}e.push(j)
return B.h(e,C.k,k,C.b,C.j,24,C.c)},
$S:16}
A.lCk.prototype={
$1(d){var x=this.a.a.c
x.w=A4.eL[d]
x.W()
return null},
$S:2}
A.lB3.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lB4.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.a.c,t=u.b.b
u=u.Q
x=B.S(d,C.z)
x=x==null?w:x.gS()
u=new B.b2(B.a(new D.e(t).oZ(u,e.b<(x==null?C.w:x).Z(320)).split(" \u2013 "),y.s),new A.lB2(),y.c_).aC(0," \u2013 ")
t=v.a.c
t=new D.e(t.b.b).qg(t.Q)
v=v.c
v.toString
v=E.cf(v)
return B.d(u,w,w,w,w,w,w,t,w,w,(v==null?$.ca():v).b.c,C.a1,w,w,w,w)},
$S:98}
A.lB2.prototype={
$1(d){return B.jF(d," ","\xa0")},
$S:11}
A.lB5.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lAX.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:113}
A.lAW.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:90}
A.lBo.prototype={
$0(){return A.lB9(this.a)},
$S:9}
A.lBb.prototype={
$1(d){var x=null,w=this.a.a.c,v=w.b.b,u=B.d(new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cuz(new A.c_P(w,x),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),new A.lBa(d),u)},
$S:z+2}
A.lBa.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lBY.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:u=v.a
t=u.a.c.b.b
x=2
return B.ae(u.csD(new D.e(t).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),new D.e(t).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),!0),$async$$0)
case 2:if(e===!0&&u.c!=null){u=u.a.c
u.f=!1
u.fe(F.bj)}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lBZ.prototype={
$1(d){var x=this.a
new A.lBG(x,d).$0()
x.W()
return null},
$S:z+38}
A.lBG.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lC_.prototype={
$1(d){var x=this.a
new A.lBF(x,d).$0()
x.W()
return null},
$S:8}
A.lBF.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lC0.prototype={
$1(d){var x=this.a
new A.lBE(x,d).$0()
x.W()
return null},
$S:z+20}
A.lBE.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lC2.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+21}
A.lC3.prototype={
$1(d){var x=this.a
new A.lBD(x,d).$0()
x.W()
return null},
$S:8}
A.lBD.prototype={
$0(){return this.a.e=C.i.a1(this.b*60)},
$S:0}
A.iO8.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c,r=s.b.b,q=new D.e(r),p=t.gc_(),o=p.f?p.jl(q):C.dE,n=q.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),m=p.r?u:D.qL(p.a,p.b),l=B.U(2020,1,1,0,0,0,0),k=B.U(2040,12,31,0,0,0,0),j=y.p
j=B.a([E.nrm($.dn(),o.v(0,"start"),l,u,n,k,p.gpC(),m),E.QQ(B.a([new A.cjB(q.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),p.c,q,new A.iNG(t),u)],j),u,u)],j)
x=o.v(0,"end")
if(x!=null)j.push(E.ctY(u,x,u,u,u))
n=q.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
p=p.d
m=B.a([],y.M)
for(l=y.t,w=0;w<3;++w){v=F.bh[w]
m.push(new E.qp(v.a,new B.N(D.aW(v.b,r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),l))}j.push(E.aYq(o.v(0,"project"),m,n,new A.iNH(t),p,y.N))
r=q.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
p=q.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
j.push(E.Na(u,!1,u,u,!0,o.v(0,"note"),u,u,u,u,p,u,u,u,r,4,2,!1,new A.iNJ(t),u,u,u,u,u,u,u))
j.push(E.N3(!1,B.d(q.j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.iNK(t,s,d)))
return B.h(j,C.k,u,C.b,C.j,16,C.c)},
$S:85}
A.iNG.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iN9(x,d).$0()
w.W()
return null},
$S:2}
A.iN9.prototype={
$0(){return this.a.gc_().c=this.b},
$S:0}
A.iNH.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iN7(x,d).$0()
w.W()
return null},
$S:1}
A.iN7.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iNJ.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iN6(x,d).$0()
w.W()
return null},
$S:1}
A.iN6.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.iNK.prototype={
$0(){if(this.b.ou(this.a.gc_()))B.aB(this.c,!1).aQ(!0)},
$S:0}
A.lNI.prototype={
$0(){return new G.a5(new A.lMJ(this.a,this.b),null)},
$S:z+5}
A.lMJ.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=null,b1="\u060c ",b2=" \xb7 ",b3="Fieldwork Studio",b4=B.S(b5,C.z)
b4=b4==null?b0:b4.gS()
b4=b6.b/(b4==null?C.w:b4).Z(1)
x=b4>=540
w=this.a
v=w.a.c.gnN()
u=$.dn()
t=B.U(B.an(u),B.av(u),B.aF(u)+(1-B.b5(u)),0,0,0,0)
u=B.d(new D.e(w.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
s=y.p
r=B.a([],s)
for(q=y.O,p=this.b,o=p.a.c,n=y.x,m=0;m<5;++m){l=F.bS[m]
k=l.a
j=w.a.c
i=j.b.b
h=l.b
g=Ap.i8(new AP.GN(C.K,b0,32,b0,32,AQ.eE,new E.X0(D.aW(h,i),b0,32,W.ep(b0,b0,new B.aJ(o,n),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,X.aS,b0,b0),new G.ax("today-team-lead-"+k,q)),b0),1.15,0)
i=D.aW(h,i)
f=j.jk(k)
A:{if(f!=null){k=w.a.c.b.b
k=D.aW(f.b,k)
break A}k=new D.e(w.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}r.push(new E.E7(new B.N(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.N(k,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.a6(!0,g,b0),b0,b0,b0,!1,b0,b0,b0))}e=E.QQ(r,u,b0)
u=B.d(new D.e(w.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r=B.a([],s)
if(v.length===0){o=w.a.c.b.b
n=B.d(new D.e(o).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r.push(E.CO(b0,b0,!1,b0,b0,B.d(new D.e(o).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),n,b0,b0))}for(o=v.length,m=0;n=v.length,m<n;v.length===o||(0,B.H)(v),++m)r.push(A.oCB(w,v[m]))
o=w.a.c.b.b
k=B.d(new D.e(o).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
o=n===0?b0:new D.e(o).nY(new B.aV(v,new A.lMj(),B.aM(v).l("aV<1>")).gaf(0),v.length)
o=o==null?b0:B.d(o,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r.push(E.CO(Ay.TH,new A.lMk(w),!1,b0,b0,o,k,b0,b0))
d=E.QQ(r,u,Ax.ik)
u=w.a.c.b.b
r=new D.e(u).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
o=u===F.ao?b1:b2
u=B.d(r+o+new D.e(u).j(b3,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",b3),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
o=B.a([],s)
if(w.a.c.gnZ().length===0)o.push(E.CO(b0,b0,!1,b0,b0,b0,B.d(new D.e(w.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),b0,b0))
for(r=G.a_(w.a.c.gnZ(),0,y.a5),n=J.P(r.a),r=r.b,k=new G.a0(n,r);k.B();){j=k.c
j=j>=0?new B.v(r+j,n.gF()):B.M(B.Z())
a0=j.b
i=new D.e(w.a.c.b.b).nM(a0)
h=w.a.c
g=h.b.b
a1=a0.a
a2=D.aW(a1[3],g)
g=g===F.ao?b1:b2
a1=h.c4(a1[4])
o.push(new E.E7(new B.N(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.N(a2+g+B.jF(a1," ","\xa0"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.c4(Ab.kC,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,new G.ax("today-blocks-lead-"+j.a,q)),b0,b0,b0,!1,b0,b0,b0))}a3=E.QQ(o,u,b0)
u=B.d(new D.e(w.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r=B.a([],s)
if(w.a.c.gmJ().length===0)r.push(E.CO(b0,b0,!1,b0,b0,b0,B.d(new D.e(w.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),b0,b0))
for(o=w.a.c.gmJ(),n=o.length,m=0;m<o.length;o.length===n||(0,B.H)(o),++m){a4=o[m]
k=w.a.c
j=k.b.b
i=D.aW(a4.b,j)
h=new D.e(j).gcr()[B.b5(a4.f)-1]
j=j===F.ao?b1:b2
k=k.c4(a4.d)
r.push(new E.E7(new B.N(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.N(h+j+B.jF(k," ","\xa0"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.c4(Az.q9,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,new G.ax("today-later-lead-"+a4.a,q)),b0,b0,new A.lMl(w,a4),!1,b0,b0,b0))}a5=E.QQ(r,u,b0)
u=w.a.c.jw(F.iQ)
a6=O.lm(new A.lMm(w),w.a.c.a.e.$0(),u,y.k)
u=new A.lN5()
a7=new G.co(A.oD6(w),w.w)
a8=new G.co(A.oDl(w,t),w.y)
a9=new G.co(d,w.x)
r=w.a.c.b.b
q=$.dn()
o=new D.e(r).gcr()[B.b5(q)-1]
n=r===F.ao?b1:b2
p=p.b
q=B.d((o+n+new D.e(r).hI(q)).toUpperCase(),b0,b0,b0,b0,b0,b0,b0,b0,b0,p.r,b0,b0,b0,b0,b0)
w=new D.e(w.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
w=B.a([B.h(B.a([q,B.J(b0,b0,b0,B.d(w,b0,b0,b0,b0,b0,b0,b0,b0,b0,b4<260?p.b:p.a,b0,b0,b0,b0,b0),!1,b0,b0,b0,b0,b0,!1,b0,!1,b0,b0,!0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,C.o,b0)],s),C.v,b0,C.b,C.j,4,C.c)],s)
if(x)w.push(new A.bht(a7,a8,24,b0))
else C.d.D(w,B.a([a7,a8],s))
if(x)C.d.D(w,B.a([new A.bht(a9,e,24,b0),H.C(B.a([H.R(u.$1(B.a([a3,a5],s)),1),H.R(a6,1)],s),C.v,b0,C.b,C.j,24,b0,b0)],s))
else C.d.D(w,B.a([a9,a3,e,a6,a5],s))
return u.$1(w)},
$S:10}
A.lMj.prototype={
$1(d){return d.y},
$S:z+1}
A.lMk.prototype={
$0(){return this.a.bv(F.d7)},
$S:0}
A.lMl.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lMm.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=B.d(new D.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),h=B.a([],y.p)
if(J.fh(j.a.c.z.a[0]))h.push(E.CO(k,k,!1,k,k,k,B.d(new D.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k))
for(x=G.a_(j.a.c.z.a[0],0,y.b0),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=e.b,t=y.O;v.B();){s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
r=s.b
q=r.a
switch(q[1].a){case 0:p=S.cW
break
case 1:p=A5.lG
break
case 2:p=AR.TA
break
case 3:p=Ab.kC
break
default:p=k}o=j.a.c
o=new D.e(o.b.b).l5(r,o.cW(q[3]))
n=j.a.c.b.b
m=D.aW(q[4],n)
l=n===F.ao?"\u060c ":" \xb7 "
q=q[0]
u.toString
q=new D.e(n).oS(q,u)
h.push(new E.E7(new B.N(o,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N(m+l+B.jF(q," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.c4(p,k,k,k,k,k,k,k,k,k,k,k,k,new G.ax("today-feed-lead-"+s.a,t)),k,k,k,!1,k,k,k))}return E.QQ(h,i,k)},
$S:z+22}
A.lN5.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,20,C.c)},
$S:60}
A.lFh.prototype={
$0(){var x=this.b
return this.a.a.c.iP(B.a([x.a],y.s),!x.y)},
$S:0}
A.lFg.prototype={
$3(d,e,f){var x,w,v,u,t=this,s=null,r=e.k(0,C.B),q=e.k(0,C.t),p=t.a,o=p.y,n=o!==r,m=B.d(t.b,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),l=t.c,k=l&&t.d!=null,j=t.e
k=k?B.h(B.a([B.d(j,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),t.d],y.p),C.v,s,C.b,C.j,4,C.c):B.d(j,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
l=l?s:t.d
j=W.ep(s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,X.aS,s,new B.aJ(B.dl(s,s,s,s,o?C.ki:C.aL,s,s,s,s,s,s,s,s,s,s,s,s,!0,s,s,s,s,s,s,s,s),y.aP))
o=t.f
x=n?o.d:o.c
w=n?o.b:o.d
v=q||e.k(0,C.T)?A.nhB(t.r,o):C.E
u=r?1:0
u=E.fT(s,o.d,s,s,s,s,x,C.E,w,s,s,s,v,s,s,C.n,u)
return E.CO(new E.nz(u,s,B.Q(n?B.b6(S.cW,s,s,o.b,s,s,s,s,s,s,s,17,s,s):s,s,s),new G.ax("today-plan-lead-"+p.a,y.O)),s,!1,s,j,k,m,l,s)},
$S:z+23}
A.lIL.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.lIQ.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.a
s=t.c
s.toString
x=2
return B.ae(A.njY(s,new A.lIY(v.b,t,v.c,v.d,v.e),y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giV()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lIY.prototype={
$1(d){var x,w,v,u,t,s=this,r=null,q=s.a,p=B.d(q,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),o=s.b,n=new D.e(o.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),m=B.a([],y.b8)
for(x=s.c,w=x.length,v=0;v<x.length;x.length===w||(0,B.H)(x),++v){u=x[v]
t=o.a.c
m.push(new A3.bV(D.aW(u.b,t.b.b),r,r,r,t.c4(u.d),C.ap,r,!0,u.a))}x=s.d
w=s.e
return E.cuz(A3.qA(!0,m,r,new A.lIS(o,w),new A.lIT(x,o),r,new A.lIU(w),new A.lIV(x),r,360,r,new A.lIW(d),r,q),n,new A.lIX(d),p)},
$S:z+2}
A.lIX.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lIW.prototype={
$1(d){var x=d.x
x.toString
B.fS(x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+24}
A.lIT.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=e.b,s=this.b,r=s.a.c.b.b
return new B.bv(new A.lIR(this.a,e,s),B.ea(E.Na(x,!1,e.a,x,!0,x,x,t,x,x,new D.e(r).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,x,1,x,!1,x,e.c,x,Ac.k3,new D.e(r).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x),C.m,x),t,x)},
$S:z+32}
A.lIR.prototype={
$2(d,e){var x=null,w=this.a.a,v=w.d,u=this.b.b.gbz()?A.nhB(this.c,w):C.E
return new E.nz(E.fT(x,v,0,x,x,x,w.c,C.E,v,x,x,x,u,x,x,C.n,0),x,e,x)},
$S:z+26}
A.lIU.prototype={
$2(d,e){var x=null
return new B.n(I.cnL,B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,this.a.r,x,x,x,x,x),x)},
$S:97}
A.lIV.prototype={
$3(d,e,f){var x=null,w=f.k(0,C.t),v=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.b6(A5.lG,x,x,x,x,x,x,x,x,x,x,x,x,x),t=B.aR(f.dW(AB.xQ),y.cD)
if(w)t.E(0,C.Y)
return E.QR(!1,u,!1,v,t,w?W.ep(x,x,new B.aJ(this.a.a.z,y.x),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,X.aS,x,x):x,x)},
$S:z+27}
A.lIS.prototype={
$1(d){var x=null
return new B.n(Ao.aX,B.d(new D.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,this.b.f,x,x,x,x,x),x)},
$S:27}
A.lIN.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u==null,s=w.b,r=s.a
if(t){u=r.c.b.b
r=w.c
r=r==null?C.ac:d.dW(r.a)
x=new D.e(u).ob(r)}else x=new D.e(r.c.b.b).aX(u.a[2])
u=s.a
u=t?new D.e(u.c.b.b).oK(x):new D.e(u.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt")+", "+x
t=t?C.U:s.c.q(y.I).w
return B.J(v,v,v,A_.cJ(C.F,B.d(x,L.jh,v,v,v,v,v,v,v,v,w.d.a.v6(w.e,Ad.a5,48,1),v,t,v,v,v),Z.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)},
$S:95}
A.lIM.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:76}
A.lIO.prototype={
$4$primary(d,e,f,g){var x=null,w=this.b,v=w.d
return A.nQC(this.a,d,e,f,new B.t(new B.D(0,1/0,48+v.b*v.c-2*w.e,1/0),B.Q(new B.n(C.hw,new B.aI(new A.lIP(e,this.c),x),x),x,x),x),g)},
$S:1565}
A.lIP.prototype={
$1(d){var x=null,w=d.q(y.D)
if(w==null)w=C.bt
return B.d(this.a,x,x,x,x,x,x,x,x,x,this.b.e.u(w.w.b),C.a1,x,x,x,x)},
$S:37}
A.lFm.prototype={
$3(d,e,f){var x,w,v,u,t,s,r=this,q=null,p=e.k(0,C.G),o=e.k(0,C.t),n=e.k(0,C.T),m=r.a&&!o
if(p){x=r.b
w=x.c
v=w
w=x
x=v}else{x=r.b
w=m?x.r:x.c
v=w
w=x
x=v}if(p)u=w.f
else u=m?w.w:w.d
t=p?w.f:w.d
if(p)w=C.E
else w=o?r.c:w.d
if(e.k(0,C.B))s=1
else s=n&&!o?0.5:0
return new E.nz(E.fT(q,t,q,q,q,q,x,C.E,u,q,q,q,w,q,q,C.n,s),q,r.d,q)},
$S:z+28}
A.lJQ.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.lJS.prototype={
$4(d,e,f,g){var x=null,w=this.a,v=this.b
return A.nQC(w,"stat-"+d,e+", "+f,new A.lJT(w,g),new B.n(AN.z_,B.h(B.a([B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,v.r,x,x,x,x,x),A_.cJ(C.F,B.d(f,x,x,x,x,x,x,x,!1,x,v.b,x,x,x,x,x),Z.aB)],y.p),C.k,x,C.cU,C.j,4,C.c),x),!1)},
$S:z+29}
A.lJT.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lJR.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=null,a7="Open tasks",a8="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",a9="Offene Aufgaben",b0="Hours this week",b1="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",b2="Stunden diese Woche",b3=b6.b,b4=B.S(b5,C.z)
b4=b4==null?a6:b4.gS()
x=b3/(b4==null?C.w:b4).Z(1)<260
b4=y.p
w=B.a([],b4)
for(v=a5.a,u=y.k,t=G.a_(v,0,u),s=J.P(t.a),t=t.b,r=new G.a0(s,t),q=y.O,p=a5.f,o=p.r,n=a5.e,m=a5.b,l=a5.c,k=a5.d;r.B();){j=r.c
j=j>=0?new B.v(t+j,s.gF()):B.M(B.Z())
i=j.a
h=j.b
j=m.a.c.b.b
g=new D.e(j).gcr()[B.b5(h)-1]
f=j===F.ao?"\u060c ":" \xb7 "
j=new D.e(j).aX(l[i])
e=l[i]
d=e===0
e=d?a6:e/k
a0=""+i
d=d?n.C(0.4):n
a1=l[i]===0?2:a6
a2=m.a
if(x){a2=a2.c.b.b
a2=(a2===F.ao?F.cd[B.b5(h)-1]:new D.e(a2).gcr()[B.b5(h)-1])[0]}else{a2=a2.c.b.b
a2=a2===F.ao?F.cd[B.b5(h)-1]:new D.e(a2).gcr()[B.b5(h)-1]}w.push(new H.bn(1,C.a8,new E.bvh(g+f+j,B.h(B.a([new H.bn(1,C.a8,new B.a7(Ae.be,a6,a6,new AM.uY(0.72,e,C.K,new B.aA(d,!0,new B.u(a6,a1,a6,a6),new G.ax("today-day-slot-"+a0,q)),a6),a6),a6),new B.d6(C.K,a6,a6,new B.N(a2,a6,o.u(n),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,new G.ax("today-day-label-"+a0,q)),a6)],b4),C.k,a6,C.b,C.j,4,C.c),a6),a6))}a3=H.C(w,C.h,a6,C.b,C.j,0,a6,a6)
w=B.a([new D.e(m.a.c.b.b).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")],y.s)
for(v=G.a_(v,0,u),u=J.P(v.a),v=v.b,t=new G.a0(u,v);t.B();){s=t.c
s=s>=0?new B.v(v+s,u.gF()):B.M(B.Z())
r=m.a.c.b.b
w.push(new D.e(r).gcr()[B.b5(s.b)-1]+" "+new D.e(r).aX(l[s.a]))}w=C.d.aC(w,", ")
a4=B.J(a6,a6,a6,E.buK(new G.a5(new A.lJP(k,m,p,a3),a6),a6,L.iM,!1,a6,AO.axe,a6),!1,a6,a6,a6,a6,a6,!0,a6,!1,a6,a6,a6,a6,a6,a6,a6,!0,a6,a6,a6,a6,a6,w,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6)
w=B.a([],b4)
v=B.S(b5,C.z)
v=v==null?a6:v.gS()
v=(v==null?C.w:v).Z(1)
u=a5.r
t=a5.w
s=m.a
if(b3/v<210){b3=s.c
v=b3.b.b
b3=u.$4("tasks",new D.e(v).j(a7,a8,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",a9),new D.e(v).dI(b3.gj7().length),F.d7)
m=m.a.c
v=m.b.b
w.push(B.h(B.a([b3,u.$4("hours",new D.e(v).j(b0,b1,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",b2),new D.e(v).aX(m.jc(t)),F.f9)],b4),C.k,a6,C.b,C.j,8,C.c))}else{b3=s.c
b4=b3.b.b
b3=u.$4("tasks",new D.e(b4).j(a7,a8,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",a9),new D.e(b4).dI(b3.gj7().length),F.d7)
m=m.a.c
b4=m.b.b
w.push(new A.bht(b3,u.$4("hours",new D.e(b4).j(b0,b1,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",b2),new D.e(b4).aX(m.jc(t)),F.f9),8,a6))}if(b6.d<1/0)w.push(H.R(a4,1))
else w.push(a4)
return B.h(w,C.k,a6,C.b,C.j,14,C.c)},
$S:16}
A.lJP.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=u.a
if(v===0)v=new D.e(t.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst")
else{t=t.c.b.b
v=new D.e(t).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden").toUpperCase()+"\xa0\xb7\xa0"+new D.e(t).aX(0)+"\u2060\u2013\u2060"+new D.e(u.a.c.b.b).aX(v)}v=B.a([B.d(v,w,w,w,w,w,w,w,w,w,x.c.r,w,w,w,w,w)],y.p)
if(e.d<1/0)v.push(H.R(x.d,1))
else{u=B.S(d,C.z)
u=u==null?w:u.gS()
v.push(new B.u(w,62+(u==null?C.w:u).Z(24),x.d,w))}return B.h(v,C.k,w,C.b,C.j,4,C.c)},
$S:16}
A.kRf.prototype={
$1(d){return new E.a2l(d,null)},
$S:z+31}
A.kRa.prototype={
$1(d){var x=this,w=null,v=B.d(x.a,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return E.n7g(B.a([E.buT(!1,!1,B.d(x.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),new A.kR8(d)),E.buT(!0,x.e,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),new A.kR9(d))],y.p),w,v)},
$S:z+4}
A.kR8.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.kR9.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.kRe.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.n7g(B.a([E.buT(!1,!1,B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kRb(d)),E.buT(!1,!0,B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kRc(d)),E.buT(!0,!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kRd(d))],y.p),u,v)},
$S:z+4}
A.kRb.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.kRc.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.kRd.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.kRi.prototype={
$1(d){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new D.e(p).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),n=new D.e(p).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
p=new D.e(p).j("No matching commands","\u0644\u0627 \u062a\u0648\u062c\u062f \u0623\u0648\u0627\u0645\u0631 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30b3\u30de\u30f3\u30c9\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Befehle")
x=B.a([],y.E)
for(w=0;w<4;++w){v=F.bJ[w]
u=new D.e(q.a.c.b.b)
t=v.a
x.push(new E.FO([u.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),u.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),u.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),u.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],new A.kRg(q,v),new B.c4(A1.U1[t],r,r,r,r,r,r,r,r,r,r,r,r,r),r))}u=new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
t=B.b6(AJ.r7,r,r,r,r,r,r,r,r,r,r,r,r,r)
x.push(new E.FO(u,A.nQp(q),t,r))
x.push(new E.FO(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.gip(),B.b6(Aw.ow,r,r,r,r,r,r,r,r,r,r,r,r,r),r))
u=q.a.c
if(u.as!=null){u=new D.e(u.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
t=q.c
t.toString
s=A2.et()
x.push(new E.FO(u,q.gi9(),r,Am.ie(t,new B.cG(C.cT,!A2.et(),!1,!1,s,C.aO),!0)))}return B.J(r,r,r,new B.t(I.bbk,E.nrj(!0,x,p,n,new A.kRh(d),r),r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,o,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r)},
$S:341}
A.kRh.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$S:z+33}
A.kRg.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.kR7.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=this.a,m=n.a.c
if(!m.f){m=m.b.b
x=B.d(new D.e(m).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
return A.aYo(E.afA(B.a([E.N3(!1,B.d(new D.e(m).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,o,new A.kR4(n))],y.p),o,o,N.bgq,x),o,o)}m=B.a([],y.cF)
for(x=G.a_(B.a([new B.v(n.w,M.aG),new B.v(n.x,M.bp),new B.v(n.y,M.bp),new B.v(n.z,M.aG)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=u.a
s=u.b
u=n.a.c.b.b
m.push(new E.a2m(s.a,new D.e(u).gkh()[t].a,new D.e(u).gkh()[t].b,s.b))}x=n.a.c
w=x.CW
v=B.a([],y.v)
for(r=0;r<4;++r){u=F.bJ[r].a
q=A1.U1[u]
p=new D.e(n.a.c.b.b)
v.push(new E.X1(new B.c4(q,o,o,o,o,o,o,o,o,o,o,o,o,o),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)))}u=n.a.c
q=u.as
u=u.r.a
switch(u){case 0:p=A.oDH(n)
break
case 1:p=A.ozT(n)
break
case 2:p=A.oBM(n)
break
case 3:p=A.oBH(n)
break
default:p=o}return E.nrI(new A.cuu(p,q==null,v,u,new A.kR5(n),new G.a5(new A.kR6(),o),o),x.gpF(),w,m)},
$S:135}
A.kR4.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fe(F.bj)
return null},
$S:0}
A.kR6.prototype={
$2(d,e){var x,w=null,v=e.b<100,u=v?C.K:C.F
v=v?"S":"Stint"
x=E.cf(d)
return new B.n(C.bG,new B.a7(u,w,w,B.J(w,w,w,B.d(v,w,w,w,w,w,w,w,w,w,(x==null?$.ca():x).b.c,w,w,w,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),w),w)},
$S:150}
A.kR5.prototype={
$1(d){return this.a.bv(F.bJ[d])},
$S:2}
A.kRj.prototype={
$3(d,e,f){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+34}
A.iiP.prototype={
$2(d,e){var x,w,v,u,t=null
if(A.nKZ(d,e.b)){x=this.a
return H.C(B.a([H.R(x.d,1),H.R(x.e,1)],y.p),C.v,t,C.b,C.j,32,t,t)}x=this.a
w=y.p
v=x.e
u=x.d
return B.h(x.c?B.a([v,u],w):B.a([u,v],w),C.k,t,C.b,C.j,24,C.c)},
$S:47}
A.hIn.prototype={
$2(d,e){var x,w,v,u,t,s=null,r=this.a,q=r.gw9(),p=q.b
if(p.c)x=R.hZ
else x=r.f?V.o7:R.xA
w=new A.hIz(r,p)
v=w.$1(C.ae)
u=w.$1(C.I)
t=s
switch(p.a.a){case 0:break
case 1:t=C.ae
break
case 2:t=C.I
break}return E.nre(t,new A.hI1(r,p),u,!1,new A.chI(q,x,new A.hI2(r,p),r.e),new B.lN(p.b.b,s,s),I.dU7,s,L.i9,v,"Stint")},
$S:z+35}
A.hIz.prototype={
$1(d){var x=this.b,w=E.o4M(x.r,x.f,d)
if(x.c)return w.lD(R.hZ)
if(this.a.f)return w.lD(V.o7)
return w},
$S:z+36}
A.hI2.prototype={
$1(d){var x=this.b
new A.hHV(this.a,x,d).$0()
x.W()
return null},
$S:z+37}
A.hHV.prototype={
$0(){var x=this.c
this.b.c=x.i(0,R.hZ)
this.a.f=x.i(0,V.o7)},
$S:0}
A.hI1.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.b,o=B.a2(d,q,y.w).w,n=p.d
if(n==null){n=B.S(d,C.z)
n=n==null?q:n.gS()
if(n==null)n=C.w}else n=new B.c0(n)
n=o.oF(!0,n)
o=y.C
x=y.aI
w=B.az(o,x)
for(v=[!1,!0],u=this.a,t=0;t<2;++t){s=v[t]
r=!s
w.D(0,B.bT([new B.cG(C.f8,r,!1,!1,s,C.aO),new A.hHI(u),new B.cG(C.cT,r,!1,!1,s,C.aO),new A.hHJ(u)],o,x))}return new O.ho(p,B.hy(new Ar.hx(w,e,q),n),q)},
$S:z+25}
A.hHI.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.hHJ.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.iqI.prototype={
$1(d){return d.gft()===this.a.gft()},
$S:486};(function installTearOffs(){var x=a._instance_0u
x(A.c_E.prototype,"giv","cd",3)
var w
x(w=A.bph.prototype,"gi9","hl",30)
x(w,"gip","ec",3)
x(w,"gkT","i5",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.i,[A.ctD,A.cuu,A.dtH,A.cjB,A.bht,A.bi9])
x(B.d7,[A.eCo,A.iEZ,A.iF_,A.iHv,A.iHw,A.iHx,A.iFx,A.iFy,A.iHy,A.iHz,A.iHA,A.iHB,A.iHC,A.iHD,A.lxP,A.lxM,A.lxK,A.lxL,A.kfz,A.llC,A.llB,A.ll7,A.lkm,A.lkl,A.lkj,A.lkk,A.lje,A.lja,A.lj0,A.lhn,A.lhm,A.lhl,A.lhk,A.la6,A.lg3,A.lgj,A.l9U,A.l9V,A.l9n,A.ldZ,A.ldB,A.ldC,A.ldD,A.ldE,A.ldf,A.mbF,A.lCk,A.lB2,A.lAX,A.lAW,A.lBb,A.lBZ,A.lC_,A.lC0,A.lC3,A.iNG,A.iNH,A.iNJ,A.lMj,A.lN5,A.lFg,A.lIL,A.lIY,A.lIW,A.lIV,A.lIS,A.lIN,A.lIO,A.lIP,A.lFm,A.lJS,A.kRf,A.kRa,A.kRe,A.kRi,A.kRh,A.kR5,A.kRj,A.hIz,A.hI2,A.iqI])
x(B.k,[A.c_m,A.c_P,A.chI,A.bR0])
x(B.m,[A.c_E,A.dv7,A.bph,A.d8v])
x(B.dV,[A.iEp,A.iEq,A.iJX,A.iJA,A.iHG,A.iHF,A.lxO,A.lkT,A.lkF,A.lkh,A.ldS,A.lCn,A.lB4,A.lC2,A.iO8,A.lMJ,A.lMm,A.lIT,A.lIR,A.lIU,A.lIM,A.lJQ,A.lJR,A.lJP,A.kR7,A.kR6,A.iiP,A.hIn,A.hI1])
x(B.dR,[A.lxQ,A.lxJ,A.lxN,A.ljf,A.lj2,A.lj3,A.lj4,A.lj5,A.lj6,A.leB,A.lgg,A.lgh,A.lgf,A.lgi,A.lfP,A.lfD,A.l9W,A.l9M,A.l9X,A.l9Y,A.lfs,A.leu,A.ldT,A.ldj,A.ldi,A.ldh,A.ldg,A.ldG,A.ldH,A.lCu,A.lB3,A.lB5,A.lBo,A.lBa,A.lBY,A.lBG,A.lBF,A.lBE,A.lBD,A.iN9,A.iN7,A.iN6,A.iNK,A.lNI,A.lMk,A.lMl,A.lFh,A.lIQ,A.lIX,A.lJT,A.kR8,A.kR9,A.kRb,A.kRc,A.kRd,A.kRg,A.kR4,A.hHV,A.hHI,A.hHJ])
w(A.doE,B.eh)
w(A.edr,E.Kd)})()
B.cy(b.typeUniverse,JSON.parse('{"ctD":{"i":[],"b":[]},"cuu":{"i":[],"b":[]},"c_m":{"k":[],"b":[]},"c_P":{"k":[],"b":[]},"chI":{"k":[],"b":[]},"bph":{"m":["chI"]},"bR0":{"k":[],"b":[]},"c_E":{"m":["c_m"]},"dtH":{"i":[],"b":[]},"cjB":{"i":[],"b":[]},"dv7":{"m":["c_P"]},"bht":{"i":[],"b":[]},"bi9":{"i":[],"b":[]},"d8v":{"m":["bR0"]},"doE":{"eh":["Kd"],"eh.T":"Kd"},"edr":{"Kd":[]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eS"),g:x("FO"),F:x("Ke<eS>"),X:x("Ke<en>"),u:x("qp<r9>"),Y:x("qp<ef>"),t:x("qp<l>"),e:x("qp<ek>"),m:x("qp<el>"),J:x("qp<r>"),P:x("QU<l>"),j:x("Nc"),k:x("aX"),D:x("jg"),I:x("e2"),o:x("o<Kc>"),E:x("o<FO>"),v:x("o<X1>"),Q:x("o<N4>"),V:x("o<CP>"),c:x("o<Ke<eS>>"),G:x("o<Ke<en>>"),Z:x("o<qp<r9>>"),a:x("o<qp<ef>>"),M:x("o<qp<l>>"),n:x("o<qp<ek>>"),f:x("o<qp<el>>"),aZ:x("o<qp<r>>"),bO:x("o<CR>"),d:x("o<QU<l>>"),cR:x("o<QV>"),_:x("o<N9>"),cF:x("o<a2m>"),bJ:x("o<aX>"),b8:x("o<bV>"),T:x("o<dU>"),U:x("o<+(dN<m<k>>,jv)>"),q:x("o<+destructive,glyph,name,run(A,j,l,~())>"),s:x("o<l>"),aY:x("o<fu>"),p:x("o<b>"),cw:x("o<r>"),L:x("o<bf?>"),r:x("al<fk>"),z:x("al<m<k>>"),K:x("al<bph>"),c_:x("b2<l,l>"),w:x("eT"),W:x("en"),by:x("r9"),b:x("+(dN<m<k>>,jv)"),b0:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),a5:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),C:x("h_"),aa:x("ef"),N:x("l"),ak:x("hU<Kd>"),bA:x("pi"),B:x("ek"),A:x("el"),aF:x("lE<l>"),O:x("ax<l>"),l:x("b"),cD:x("V"),x:x("aJ<f?>"),aP:x("aJ<aD?>"),R:x("aUl"),y:x("A"),i:x("r"),S:x("x"),cM:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){var x=a.makeConstList
I.bbk=new B.D(0,560,0,460)
I.bgi=new E.a2h(null,54,null)
I.a2A=new E.a2h(null,64,null)
I.dRi=x([I.bgi,I.a2A,I.a2A,I.a2A],y.p)
I.ccT=new B.cw(C.x,C.b,C.j,C.k,null,C.c,null,12,I.dRi,null)
I.cnL=new B.K(12,16,12,4)
I.dDU=new B.c4(A1.aC_,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.bim=new A.doE()
I.dU7=x([I.bim],B.L("o<eh<@>>"))
I.fjs=new B.aJ(AA.ch,B.L("aJ<h3?>"))
I.eu_=new W.bf(null,null,null,null,null,null,null,null,null,I.fjs,null,null,null,null,null,null,null,null,null,null,null,null,null,X.aS)
I.fht=new G.ax("task-column",y.O)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pej","oab",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.nq6(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["BcS8ScWNKwdxfffxOCDjWXAG+i4="]=a.current})($__dart_deferred_initializers__);