((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ad,G,Y,Ae,Af,Ag,S,Ah,Ai,Aj,D,O,Ak,Al,L,A2,Am,An,A3,F,Ao,Ap,Z,A_,Q,A4,Aq,U,Ar,As,A5,At,Au,P,A6,A7,Av,Aw,Ax,Ay,Az,A8,AA,AB,A9,Aa,AC,AD,M,H,AE,K,AF,AG,AH,AI,AJ,A={
erx(d,e,f){return new A.cmW(d,f,e,null)},
cmW:function cmW(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ery:function ery(d){this.a=d},
cnN:function cnN(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.r=f
_.w=g
_.x=h
_.y=i
_.a=j},
nlf(d){var x,w,v,u,t,s=null,r=Q.wD(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aZ(q)
w=new D.e(d.a.c.b.b).mz(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aZ(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=M.e4
break A}t=M.eY
break A}r=A.mGB(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aZ(o)
u=new D.e(d.a.c.b.b).mz(o)
return B.a([r,A.mGB(s,s,new D.e(d.a.c.b.b).q4(n),w,s,x,u)],y.cR)},
o2H(d){var x,w,v,u=null,t=d.a.c.glu().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pz(x.gpN(),t)
x=A.mGB(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nkV(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wB(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).gkY()
s=Q.wC(s)
return B.h(B.a([E.cnR(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),new E.bqt(t.c,t.a,t.b,p,0,60,r,s,x)],y.p),C.k,x,C.b,C.j,12,C.c)},
nkC(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glu().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.cc(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c8():m).b.f,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.cc(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c8():m).b.f,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wz(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bqC(n,m,new A.jWe(d),new D.e(x.b.b).gkY(),Q.wA(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.cnR(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),p],q),C.k,w,C.b,C.j,12,C.c)},
o5S(d){var x=null
return AF.w3(B.J(x,x,x,B.u0(C.n,x,d.e,C.e0,B.uY(),new A.kZ1(d),x,x,C.jb,!1,x,C.jr),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kZ2(d),y.H)},
nmQ(a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g=a0.a.c.gjx(),f=a0.a.c,e=f.c,d=J.hf(f.z.a[3])&&e.gno()
f=a0.a.c
x=a0.awY(new D.e(f.b.b).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),!0)
w=a0.a.c.b.b
v=new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
u=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
u=E.n_b(new D.e(w).j("Clear","\u0645\u0633\u062d","\u30af\u30ea\u30a2","Leeren"),a0.f,v,h,new A.kWD(a0),u)
v=A.o5j(a0)
w=e.gj6()
t=a0.a
if(w===0)w=new D.e(t.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{w=t.c.b.b
w=new D.e(w).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(w).dI(e.gj6())+")"}v=E.ko(B.d(w,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,v)
w=a0.a.c
t=w.e
w=w.b.b
s=y.p
w=B.a([u,H.bf(K.K,B.a([v,E.ko(B.d(t?new D.e(w).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(w).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,new A.kWE(a0))],s),K.au,C.y,K.K,8,12,h)],s)
v=a0.a.c
if(v.e){u=y.N
v=new D.e(v.b.b).oC(S.fJ(v.d,u).a.a)
t=a0.c
t.toString
t=E.cc(t)
v=B.J(h,h,h,B.d(v,h,h,h,h,h,h,h,h,h,(t==null?$.c8():t).b.e,h,h,h,h,h),!1,h,h,h,h,h,!1,h,!1,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,!0,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,C.o,h)
t=a0.a.c
r=t.b.b
t=E.erR(B.d(new D.e(r).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,t.goB())
r=new D.e(r).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
q=B.a([],y.o)
for(p=A.nmn(a0,S.fJ(a0.a.c.d,u)),o=y.aF,n=0;n<3;++n){m=p[n].a
l=m[1]
k=m[2]
j=a0.a.c
i=B.ml(u)
i.D(0,j.d)
m=new S.lO(i,o).gag(0)===0?h:m[3]
q.push(new E.Jn(m,h,new B.c1(l,h,h,h,h,h,h,h,h,h,h,h,h,h),k,h))}w.push(H.bf(K.K,B.a([v,t,E.mGr(q,r)],s),K.az,C.y,K.K,12,12,h))}if(e.gj6()>0){v=B.a([],s)
u=e.a
if(u!==L.fo)v.push(A.mQl(a0,new D.e(a0.a.c.b.b).tU(u),new A.kWF(a0)))
for(u=e.d,u=u.gaO(u);u.B();){t=u.gF()
v.push(A.mQl(a0,a0.a.c.ca(t),new A.kWG(a0,t)))}for(u=e.e,u=u.gaO(u);u.B();){t=u.gF()
v.push(A.mQl(a0,a0.a.c.d0(t),new A.kWH(a0,t)))}w.push(Aa.i4(v,K.au,8,8))}w.push(a0.aBY(new A.kWI(g,d,a0)))
return E.n_6(A.aUU(B.h(w,C.k,I.f6w,C.b,C.j,12,C.c),h,x),f.ge_())},
mQl(d,e,f){var x=null,w=B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.mZS(B.b2(T.eh,x,x,x,x,x,x,x,x,x,x,x,x,x),w,new A.kOo(f),!0)},
o5u(d){return new A.kSF(d)},
nmL(d){var x
d.f.fN(K.dt)
x=d.a.c
new A.kU1().$1(x.c)
x.W()},
o5y(d,e){var x,w,v,u=null,t=e.a,s=y.N,r=B.cs([t],s),q=d.a.c,p=e.b,o=B.d(D.aX(p,q.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=q.ca(e.d)
x=d.a.c.b.b
w=x===F.ao?"\u060c ":" \xb7 "
x=B.d(q+w+new D.e(x).hK(e.f),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=d.a.c
if(q.e)q=S.fJ(q.d,s).a.k(0,t)
else{q=q.as
q=(q==null?u:q.b.a)===t}v=E.Ce(u,new A.kU5(d,e),q,!1,u,x,o,u,u)
o=d.c
o.toString
o=E.cc(o)
q=o==null?$.c8():o
o=d.a.c
if(o.e)o=v
else{o=o.b.b
x=y._
x=new E.bqJ(v,B.a([new E.M8(B.d(e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.kU6(d,r,e),B.b2(T.cU,u,u,u,u,u,u,u,u,u,u,u,u,u),!1)],x),B.a([new E.M8(B.d(new D.e(d.a.c.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.kU7(d,r),B.b2(A9.nh,u,u,u,u,u,u,u,u,u,u,u,u,u),!0)],x),new G.aw(t,y.O))
o=x}o=B.a([H.R(o,1)],y.p)
x=d.a.c
if(x.e){t=S.fJ(x.d,s).a.k(0,t)
o.push(new B.n(C.bH,E.mGt(new A.kU8(d,e),D.aX(p,d.a.c.b.b),t),u))}else{s=x.b.b
p=new D.e(s).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
o.push(A.o4F(d,r,p+(s===F.ao?"\u060c ":" \xb7 ")+t))}return new B.az(q.a.c,!0,H.B(o,C.h,u,C.b,C.j,0,u,u),u)},
blu(d,e,f){var x=0,w=B.aq(y.H),v,u,t
var $async$blu=B.ar(function(g,h){if(g===1)return B.an(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cK(),$async$blu)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$blu,w)},
nmA(d,e){return A.blu(d,e,new A.kTO(d,e))},
nmn(d,e){var x,w,v,u=e.gf8(e)&&J.nl(d.a.c.z.a[3],new A.kOn(e)).cJ(0,new A.kOc()),t=d.a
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
return B.a([new B.biL([!1,T.cU,x,new A.kOd(d,e,u)]),new B.biL([!1,AS.uQ,new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.kOe(d,e)]),new B.biL([!0,A9.nh,new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.kOf(d,e)])],y.q)},
e8r(d,e){var x=0,w=B.aq(y.H),v,u,t,s,r,q,p
var $async$e8r=B.ar(function(f,g){if(f===1)return B.an(g,w)
for(;;)switch(x){case 0:p=d.c
p.toString
v=d.a.c.b.b
u=new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
v=new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen")
t=B.a([],y.d)
for(s=y.P,r=0;r<3;++r){q=F.bl[r]
t.push(new E.PO(new B.N(D.aX(q.b,d.a.c.b.b),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),q.a,s))}x=2
return B.ae(E.nBN(t,v,p,u,y.N),$async$e8r)
case 2:q=g
x=q!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.blu(d,e,new A.kTk(d,e,q)),$async$e8r)
case 5:case 4:return B.ao(null,w)}})
return B.ap($async$e8r,w)},
o4F(d,e,f){var x,w,v,u,t,s,r=null,q=B.a([],y.V)
for(x=A.nmn(d,e),w=0;w<3;++w){v=x[w].a
u=v[2]
t=v[1]
s=v[0]
q.push(new E.Cf(new B.N(u,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),v[3],new B.c1(t,r,r,r,r,r,r,r,r,r,r,r,r,r),s))}return E.mZZ(!0,new A.kNL(f),q,f)},
kR2(d){return A.o53(d)},
o53(d){var x=0,w=B.aq(y.H),v,u,t
var $async$kR2=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u={}
t=d.a.c.c
u.a=t.a
u.b=t.d
u.c=t.e
u.d=t.b
v=d.c
v.toString
x=2
return B.ae(A.mSJ(v,new A.kRY(u,d),y.H),$async$kR2)
case 2:return B.ao(null,w)}})
return B.ap($async$kR2,w)},
o5j(d){return new A.kSr(d)},
mSJ(d,e,f){if(B.a2(d,C.ab,y.w).w.a.a<600)return E.mz4(e,d,f)
return E.em3(new A.lNa(e),d,f)},
o7H(d){var x=d.a.c,w=x.w
x=d.ZD(new D.e(x.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"))
return A.aUU(d.aBY(new A.leb(w,d)),null,x)},
nno(d){var x=null,w=d.a.c.b.b,v=w===F.ao,u=E.etb(B.b2(v?A0.mL:Y.nj,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lcL(d),new D.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),t=H.R(new B.n(C.cC,new G.a6(new A.lcM(d),x),x),1)
return H.B(B.a([u,t,E.etb(B.b2(v?Y.nj:A0.mL,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lcN(d),new D.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,0,x,x)},
o7p(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.mA(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gT()
x=(a0==null?C.w:a0).a1(1)>=1.6
if(a2.length===0)return E.adS(C.aE,d,d,N.DU,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pJ(a1,a4)
w=B.a([],y.Q)
for(v=a3.a.c.nt(a1),u=v.length,t=y.p,s=0;s<v.length;v.length===u||(0,B.H)(v),++s){r=v[s]
q=new D.e(a3.a.c.b.b).nK(r)
p=a3.a.c
p=new D.e(p.b.b).aZ(p.hC(a1)[B.b7(r)-1])
o=B.a([],t)
for(n=C.d.gaO(a2),m=new B.m3(n,new A.lcD(r));m.B();){l=n.gF()
k=a3.a.c.b.b
j=l.a
i=D.aX(j[3],k)
k=new D.e(k).fV(j[5])
h=new D.e(a3.a.c.b.b).fV(j[1])
g=a3.a.c
f=g.b.b===F.ao?"\u060c ":" \xb7 "
g=g.ca(j[4])
e=x?"\n"+new D.e(a3.a.c.b.b).aZ(j[1]-j[5]):""
j=x?d:new B.N(new D.e(a3.a.c.b.b).aZ(j[1]-j[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.Dt(new B.N(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(k+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d,j,d,d,!1,d,I.emD,d))}w.push(new E.M3(new B.N(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,r,d))}return E.mZO(w,a0,AW.dK,!0,new A.lcE(a3,a1),y.k)},
lcR(d){var x=0,w=B.aq(y.H),v,u
var $async$lcR=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=d.c
u.toString
x=2
return B.ae(A.mSJ(u,new A.lcT(d),y.y),$async$lcR)
case 2:v=f
u=d.c
if(u!=null&&v===!0)E.mz7(u,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)
return B.ao(null,w)}})
return B.ap($async$lcR,w)},
nnq(d){return new A.ld5(d)},
o7C(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0="Fieldwork Studio",a1="Erscheinungsbild",a2="System",a3="Standard",a4="Weekly target",a5="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a6="Wochenziel",a7=a9.a.c.b,a8=a9.c
a8.toString
x=E.cc(a8)
if(x==null)x=$.c8()
a8=a9.a.c.b.b
w=D.aX(C.d.gai(F.bT).b,a8)
a8=a9.ZD(new D.e(a9.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"))
v=x.a
u=x.b
t=v.ax
s=y.p
v=E.bqg(B.h(B.a([B.d(new D.e(a9.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto").toUpperCase(),d,d,d,d,d,d,d,d,d,u.r.u(t),d,d,d,d,d),B.d(w,d,d,d,d,d,d,d,d,d,u.b.u(t),d,d,d,d,d),B.d(new D.e(a9.a.c.b.b).j(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),d,d,d,d,d,d,d,d,d,u.d.u(t),d,d,d,d,d)],s),C.v,d,C.b,C.j,6,C.c),v.at,d,!0,d,C.bq,d)
t=a9.a.c.b.b
u=B.d(new D.e(t).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
r=B.d("Stint",d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
u=B.h(B.a([v,E.PJ(B.a([E.Ce(d,d,!1,d,d,B.d(new D.e(t).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r,d,d)],s),u,d),new B.a7(C.F,d,d,E.ko(B.d(new D.e(a9.a.c.b.b).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),AH.FA,!0,d,new A.ldF(a9)),d)],s),C.k,d,C.b,C.j,16,C.c)
r=a9.a.c.b.b
t=E.cnR(B.d(new D.e(r).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
v=new D.e(r).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de",a1)
r=new D.e(r).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de",a1)
q=a7.a
p=B.a([],y.c)
for(o=y.F,n=0;n<3;++n){m=L.iB[n]
l=new D.e(a9.a.c.b.b)
p.push(new E.Jo(m,new B.N([l.j(a2,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",a2),l.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),l.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][m.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o))}v=E.aUS(E.mGz(new A.ldG(a7),p,r,q,y.h),!0,d,d,v,!1)
r=a9.a.c.b.b
q=new D.e(r).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
p=a7.d
if(p==null)p=0
o=y.J
r=B.a([new E.qa(0,B.d(new D.e(r).j(a2,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",a2),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o)],y.aZ)
l=y.i
k=B.cs([1,1.5,2],l)
j=a7.d
if(j!=null)k.E(0,j)
k=B.aL(k,k.$ti.c)
C.d.nl(k)
j=k.length
n=0
for(;n<k.length;k.length===j||(0,B.H)(k),++n){i=k[n]
h=new D.e(a9.a.c.b.b)
g=h.dI(C.i.a3(i*100))
f=g+"%"
r.push(new E.qa(i,new B.N(h.j(f,g+"\u066a",f,g+"\xa0%"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o))}r=E.aUW(d,r,q,new A.ldH(a7),p,l)
q=new D.e(a9.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
p=a7.b
o=B.a([],y.a)
for(l=y.Y,n=0;n<4;++n){e=F.i9[n]
o.push(new E.qa(e,new B.N(e.c,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),l))}q=E.aUW(d,o,q,new A.ldI(a7),p,y.aa)
p=a9.a
o=p.c.b.b
l=new D.e(o).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte")
p=p.d
k=y.u
k=B.a([new E.qa(R.xd,B.d(new D.e(o).j(a3,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a3),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k),new E.qa(V.o_,B.d(new D.e(o).j("Comfortable","\u0645\u0631\u064a\u062d\u0629","\u3086\u3063\u305f\u308a","Komfortabel"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k),new E.qa(R.hK,B.d(new D.e(o).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k)],y.Z)
o=a9.a
p=E.aUW(d,k,l,o.e,p,y.by)
o=o.c.b.b
l=new D.e(o).j(a4,a5,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a6)
k=a7.e
return A.aUU(new A.bdZ(!0,u,B.h(B.a([t,v,r,q,p,E.aUS(E.n_8(new A.ldK(a9),5,60,5,new A.ldL(a7),new D.e(o).j(a4,a5,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a6),k/60),!0,d,d,l,!1)],s),C.k,d,C.b,C.j,16,C.c),d),d,a8)},
mQv(d,e){var x=e.a===C.I?0.17:0.05
x=B.z(e.r,e.w,x)
x.toString
return x},
o9x(d){var x,w=d.c
w.toString
x=E.cc(w)
if(x==null)x=$.c8()
w=d.cmI(new D.e(d.a.c.b.b).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),!0)
return A.aUU(d.aBY(new A.lp7(d,x)),null,w)},
o8v(d,e){var x,w,v,u,t,s,r,q=null,p="Running timer",o="\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644",n="Timer l\xe4uft",m=d.c
m.toString
x=E.cc(m)
if(x==null)x=$.c8()
m=d.a.c
w=D.aX(e.b,m.b.b)
v=m.ca(e.d)
m=d.a.c.z.a[4]
m=m==null?q:m.b
u=e.a
t=m===u
m=d.c
m.toString
m=B.S(m,C.z)
m=m==null?q:m.gT()
s=(m==null?C.w:m).a1(1)>=1.6
if(t){if(s)m=1/0
else{m=d.c
m.toString
m=B.a2(m,C.ab,y.w).w.a.a/3}r=new B.t(new B.E(0,m,0,1/0),Z.cL(C.J,E.mGD(B.d(new D.e(d.a.c.b.b).j(p,o,"\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d",n),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),N.bdH),A_.aB),At.kZ)}else r=q
m=B.a([w,v],y.s)
if(t)m.push(new D.e(d.a.c.b.b).j(p,o,"\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d",n))
return P.bH(q,!1,new A.lgX(e,w,s,r,v,x.a,d),e.y,q,!0,q,!0,q,q,!1,new G.aw("plan-"+u,y.O),!0,C.r,!1,q,q,q,new A.lgY(d,e),q,M.ev,!1,q,C.d.aE(m,", "),q,q,q,q)},
o8Z(a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1="action-first",a2=a3.c
a2.toString
x=E.cc(a2)
if(x==null)x=$.c8()
w=x.b
a2=a3.a.c
v=a2.z.a[4]
u=a2.jq("maya")
a2=v==null
t=!a2&&u!=null
s=x.a
r=t?s.ax:s.d
q=t?s.z:s.c
p=B.hQ(a3.a.c.z.a[0])
s=!t
o=!1
if(s)if(p!=null){o=p.a
o=o[3]==="maya"&&o[1]===F.lk}n=o?p:a0
o=a3.a.c.gj9()
m=B.aM(o).l("aV<1>")
l=B.aL(new B.aV(o,new A.lkf(v),m),m.l("b4.E"))
o=a3.a
if(t){m=o.c
k=new D.e(m.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln")}else{m=o.c
k=new D.e(m.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")}j=new A.lkk(a3,k,l,x,w)
i=new A.lkh(n,a3,v,w,r)
h=B.bd(new E.n9(E.fG(a0,r,a0,a0,a0,a0,t?r:q,C.E,r,a0,a0,a0,C.E,a0,a0,C.m,0),a0,a0,Ar.nt),12,a0)
m=m.b
if(t){o.toString
o=new D.e(m.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")}else{o.toString
o=new D.e(m.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")}m=y.p
g=H.B(B.a([h,H.R(B.d(o.toUpperCase(),As.mo,a0,a0,a0,a0,a0,a0,a0,a0,w.r.u(r),a0,a0,a0,a0,a0),1)],m),C.h,a0,C.b,C.j,8,a0,a0)
o=a3.a
if(a2)f=i.$1(o.c.a.e.$0())
else{a2=o.c.jF(C.eD)
f=O.lr(new A.lkg(i),a3.a.c.a.e.$0(),a2,y.k)}a2=new A.lki(a3,x,w)
o=t?"action-last":a1
e=a2.$4$primary(o,k,l.length===0?a0:j,s)
o=a3.a.c
d=a2.$4$primary(a1,new D.e(o.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),o.goE(),!0)
if(t){a2=a3.a.c.b.b
a2=D.aX(u.b,a2)}else{a2=a3.a
if(n==null)a2=new D.e(a2.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
else{a2=a2.c.b.b
a2=D.aX(n.a[4],a2)}}a2=B.a([g,f,B.d(a2,L.jt,a0,a0,a0,a0,a0,a0,a0,a0,w.c.u(r),a0,a0,a0,a0,a0)],m)
if(t){o=a3.a.c.ca(u.d)
o=B.kn(o," ","\xa0")
j=a3.a.c.b.b
i=j===F.ao?"\u060c ":" \xb7 "
a2.push(B.d(o+i+new D.e(j).oD(v.a),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))}else if(n!=null){o=a3.a.c
j=o.b.b
i=new D.e(j).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt")
j=j===F.ao?"\u060c ":" \xb7 "
a2.push(B.d(i+j+o.d0(n.a[3]),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))}if(s&&l.length===0)a2.push(B.d(new D.e(a3.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))
a2=B.a([A.nnF(a3,"timer-well",E.bqg(B.h(a2,C.k,a0,C.b,C.j,6,C.c),q,a0,!0,a0,a0,a0))],m)
if(s)a2.push(e)
else a2.push(Aq.tH(d,a0,a0,a0,e,8))
return B.h(a2,C.k,L.iR,C.cQ,C.j,16,C.c)},
nnF(d,e,f){var x,w=d.c
w.toString
w=E.cc(w)
x=(w==null?$.c8():w).w.a
return new B.n(new B.ag(0,0,x.a,x.b),f,new G.aw("today-"+e,y.O))},
nnD(d,e,f,g,h,i){var x,w=null,v=d.c
v.toString
v=E.cc(v)
x=(v==null?$.c8():v).a
return A.nnF(d,e,P.bH(w,!1,new A.lh2(i,x,A.mQv(d,x),h),w,w,!0,w,!0,w,w,!1,w,!0,C.r,!1,w,w,w,g,w,M.af,!1,w,f,w,w,w,w))},
o9c(d,e){var x,w,v,u,t,s=d.c
s.toString
x=E.cc(s)
if(x==null)x=$.c8()
w=x.b
v=d.a.c.hC(e)
u=C.d.bU(v,new A.llh())
s=B.a([],y.bJ)
for(t=0;t<7;++t)s.push(B.U(B.am(e),B.au(e),B.aF(e)+t,0,0,0,0))
return new G.a6(new A.lli(s,d,v,u,x.a.d,w,new A.llj(d,w),e),null)},
nia(d,e){var x=B.S(d,C.z)
x=x==null?null:x.gT()
return e>=780*C.i.H((x==null?C.w:x).a1(1),1,1.4)},
mx9(d){var x=0,w=B.aq(y.l),v
var $async$mx9=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.nw6(),$async$mx9)
case 3:v=new A.bM1(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$mx9,w)},
bUJ:function bUJ(d,e,f){this.c=d
this.d=e
this.a=f},
bV_:function bV_(){var _=this
_.e=_.d=$
_.c=_.a=null},
imO:function imO(d){this.a=d},
imP:function imP(d){this.a=d},
ink:function ink(d){this.a=d},
inm:function inm(d){this.a=d},
is1:function is1(d,e){this.a=d
this.b=e},
irG:function irG(d,e,f){this.a=d
this.b=e
this.c=f},
ipK:function ipK(d){this.a=d},
ipz:function ipz(d){this.a=d},
ipA:function ipA(d,e){this.a=d
this.b=e},
ipC:function ipC(d,e){this.a=d
this.b=e},
ipJ:function ipJ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
inQ:function inQ(d,e){this.a=d
this.b=e},
inR:function inR(d,e){this.a=d
this.b=e},
ipD:function ipD(d,e){this.a=d
this.b=e},
ipE:function ipE(d,e){this.a=d
this.b=e},
ipF:function ipF(d,e){this.a=d
this.b=e},
ipG:function ipG(d,e){this.a=d
this.b=e},
ipH:function ipH(d,e){this.a=d
this.b=e},
ipI:function ipI(d,e){this.a=d
this.b=e},
dly:function dly(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
cd9:function cd9(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
l9E:function l9E(d,e){this.a=d
this.b=e},
l9D:function l9D(d,e){this.a=d
this.b=e},
l9C:function l9C(d,e){this.a=d
this.b=e},
l9A:function l9A(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
l9y:function l9y(d){this.a=d},
l9z:function l9z(d,e,f){this.a=d
this.b=e
this.c=f},
l9x:function l9x(d,e,f){this.a=d
this.b=e
this.c=f},
l9B:function l9B(d,e){this.a=d
this.b=e},
jWe:function jWe(d){this.a=d},
kZ2:function kZ2(d){this.a=d},
kZ1:function kZ1(d){this.a=d},
kYA:function kYA(d){this.a=d},
kYm:function kYm(d){this.a=d},
kY9:function kY9(d){this.a=d},
kXR:function kXR(d){this.a=d},
kXQ:function kXQ(d,e){this.a=d
this.b=e},
kXO:function kXO(){},
kXN:function kXN(d,e){this.a=d
this.b=e},
kXP:function kXP(d){this.a=d},
kWY:function kWY(d){this.a=d},
kWQ:function kWQ(d,e){this.a=d
this.b=e},
kWM:function kWM(d){this.a=d},
kWD:function kWD(d){this.a=d},
kV6:function kV6(d){this.a=d},
kWE:function kWE(d){this.a=d},
kWF:function kWF(d){this.a=d},
kV5:function kV5(){},
kWG:function kWG(d,e){this.a=d
this.b=e},
kV4:function kV4(d){this.a=d},
kWH:function kWH(d,e){this.a=d
this.b=e},
kV2:function kV2(d){this.a=d},
kWI:function kWI(d,e,f){this.a=d
this.b=e
this.c=f},
kOo:function kOo(d){this.a=d},
kSF:function kSF(d){this.a=d},
kU1:function kU1(){},
kU5:function kU5(d,e){this.a=d
this.b=e},
kU6:function kU6(d,e,f){this.a=d
this.b=e
this.c=f},
kU4:function kU4(d,e,f){this.a=d
this.b=e
this.c=f},
kU7:function kU7(d,e){this.a=d
this.b=e},
kU8:function kU8(d,e){this.a=d
this.b=e},
kTO:function kTO(d,e){this.a=d
this.b=e},
kTD:function kTD(d,e){this.a=d
this.b=e},
kOn:function kOn(d){this.a=d},
kOc:function kOc(){},
kOd:function kOd(d,e,f){this.a=d
this.b=e
this.c=f},
kO8:function kO8(d,e,f){this.a=d
this.b=e
this.c=f},
kOe:function kOe(d,e){this.a=d
this.b=e},
kOf:function kOf(d,e){this.a=d
this.b=e},
kTk:function kTk(d,e,f){this.a=d
this.b=e
this.c=f},
kNL:function kNL(d){this.a=d},
kSr:function kSr(d){this.a=d},
kRY:function kRY(d,e){this.a=d
this.b=e},
kRS:function kRS(d){this.a=d},
kRR:function kRR(d,e){this.a=d
this.b=e},
kRA:function kRA(d,e){this.a=d
this.b=e},
kRi:function kRi(d,e){this.a=d
this.b=e},
kRB:function kRB(d,e){this.a=d
this.b=e},
kRh:function kRh(d,e){this.a=d
this.b=e},
kRC:function kRC(d,e){this.a=d
this.b=e},
kRg:function kRg(d,e){this.a=d
this.b=e},
kRD:function kRD(d,e){this.a=d
this.b=e},
kRf:function kRf(d,e){this.a=d
this.b=e},
kRF:function kRF(d,e,f){this.a=d
this.b=e
this.c=f},
kRe:function kRe(d){this.a=d},
kRG:function kRG(d,e){this.a=d
this.b=e},
lNa:function lNa(d){this.a=d},
leb:function leb(d,e){this.a=d
this.b=e},
le4:function le4(d,e){this.a=d
this.b=e},
le1:function le1(d){this.a=d},
lcL:function lcL(d){this.a=d},
lcM:function lcM(d){this.a=d},
lcK:function lcK(){},
lcN:function lcN(d){this.a=d},
lcE:function lcE(d,e){this.a=d
this.b=e},
lcD:function lcD(d){this.a=d},
ld5:function ld5(d){this.a=d},
lcT:function lcT(d){this.a=d},
lcS:function lcS(d){this.a=d},
ldF:function ldF(d){this.a=d},
ldG:function ldG(d){this.a=d},
ldn:function ldn(d,e){this.a=d
this.b=e},
ldH:function ldH(d){this.a=d},
ldm:function ldm(d,e){this.a=d
this.b=e},
ldI:function ldI(d){this.a=d},
ldl:function ldl(d,e){this.a=d
this.b=e},
ldK:function ldK(d){this.a=d},
ldL:function ldL(d){this.a=d},
ldk:function ldk(d,e){this.a=d
this.b=e},
bVc:function bVc(d,e){this.c=d
this.a=e},
dmV:function dmV(){this.d=$
this.c=this.a=null},
iw4:function iw4(d){this.a=d},
ivC:function ivC(d){this.a=d},
iv5:function iv5(d,e){this.a=d
this.b=e},
ivD:function ivD(d){this.a=d},
iv3:function iv3(d,e){this.a=d
this.b=e},
ivF:function ivF(d){this.a=d},
iv2:function iv2(d,e){this.a=d
this.b=e},
ivG:function ivG(d,e,f){this.a=d
this.b=e
this.c=f},
lp7:function lp7(d,e){this.a=d
this.b=e},
lo9:function lo9(d,e){this.a=d
this.b=e},
lnL:function lnL(){},
lnM:function lnM(d){this.a=d},
lnN:function lnN(d,e){this.a=d
this.b=e},
lnO:function lnO(d){this.a=d},
low:function low(){},
lgY:function lgY(d,e){this.a=d
this.b=e},
lgX:function lgX(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lkf:function lkf(d){this.a=d},
lkk:function lkk(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lks:function lks(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lkr:function lkr(d){this.a=d},
lkq:function lkq(d){this.a=d},
lkn:function lkn(d,e){this.a=d
this.b=e},
lkl:function lkl(d,e,f){this.a=d
this.b=e
this.c=f},
lko:function lko(d){this.a=d},
lkp:function lkp(d){this.a=d},
lkm:function lkm(d,e){this.a=d
this.b=e},
lkh:function lkh(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lkg:function lkg(d){this.a=d},
lki:function lki(d,e,f){this.a=d
this.b=e
this.c=f},
lkj:function lkj(d,e){this.a=d
this.b=e},
lh2:function lh2(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
llh:function llh(){},
llj:function llj(d,e){this.a=d
this.b=e},
llk:function llk(d,e){this.a=d
this.b=e},
lli:function lli(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
llg:function llg(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
bdj:function bdj(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
cbi:function cbi(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
bkU:function bkU(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
kv9:function kv9(){},
kv4:function kv4(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
kv2:function kv2(d){this.a=d},
kv3:function kv3(d){this.a=d},
kv8:function kv8(d){this.a=d},
kv5:function kv5(d){this.a=d},
kv6:function kv6(d){this.a=d},
kv7:function kv7(d){this.a=d},
kvc:function kvc(d){this.a=d},
kvb:function kvb(d){this.a=d},
kva:function kva(d,e){this.a=d
this.b=e},
kv1:function kv1(d){this.a=d},
kuZ:function kuZ(d){this.a=d},
kv0:function kv0(){},
kv_:function kv_(d){this.a=d},
kvd:function kvd(d){this.a=d},
bdZ:function bdZ(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
i1S:function i1S(d){this.a=d},
bM1:function bM1(d,e){this.c=d
this.a=e},
d1b:function d1b(d){var _=this
_.d=$
_.e=d
_.f=!1
_.c=_.a=null},
hsL:function hsL(d){this.a=d},
hsX:function hsX(d,e){this.a=d
this.b=e},
hsq:function hsq(d,e){this.a=d
this.b=e},
hsi:function hsi(d,e,f){this.a=d
this.b=e
this.c=f},
hsp:function hsp(d,e){this.a=d
this.b=e},
hs5:function hs5(d){this.a=d},
hs6:function hs6(d){this.a=d},
dgG:function dgG(){},
i9B:function i9B(d){this.a=d},
e31:function e31(d){this.a=d},
aUU(d,e,f){return new E.PN(d,f,e,null)},
mGB(d,e,f,g,h,i,j){return new E.PP(g,i,j,d,h,!0,e,null,null,f,null)}},I,E,N,A0,A1,Ab,AK,AL,Ac,AM,AN,AO,AP,AQ,AR,AS,AT,AU,V,AV,AW,T,R,W,X
J=c[1]
B=c[0]
C=c[2]
Ad=c[362]
G=c[352]
Y=c[986]
Ae=c[399]
Af=c[349]
Ag=c[776]
S=c[351]
Ah=c[984]
Ai=c[410]
Aj=c[345]
D=c[240]
O=c[230]
Ak=c[176]
Al=c[304]
L=c[948]
A2=c[186]
Am=c[273]
An=c[212]
A3=c[320]
F=c[945]
Ao=c[507]
Ap=c[300]
Z=c[343]
A_=c[447]
Q=c[211]
A4=c[951]
Aq=c[170]
U=c[203]
Ar=c[977]
As=c[978]
A5=c[736]
At=c[956]
Au=c[346]
P=c[338]
A6=c[326]
A7=c[363]
Av=c[209]
Aw=c[976]
Ax=c[954]
Ay=c[953]
Az=c[955]
A8=c[250]
AA=c[432]
AB=c[531]
A9=c[875]
Aa=c[301]
AC=c[255]
AD=c[202]
M=c[355]
H=c[350]
AE=c[263]
K=c[372]
AF=c[228]
AG=c[222]
AH=c[975]
AI=c[327]
AJ=c[965]
A=a.updateHolder(c[31],A)
I=c[983]
E=c[56]
N=c[504]
A0=c[985]
A1=c[992]
Ab=c[989]
AK=c[981]
AL=c[982]
Ac=c[490]
AM=c[292]
AN=c[616]
AO=c[991]
AP=c[331]
AQ=c[462]
AR=c[990]
AS=c[994]
AT=c[988]
AU=c[987]
V=c[993]
AV=c[113]
AW=c[627]
T=c[604]
R=c[959]
W=c[310]
X=c[374]
A.cmW.prototype={
h(d){var x,w,v=E.cc(d)
if(v==null)v=$.c8()
x=y.L
v=E.yK(new Al.w(B.a([null,v.dx],x),C.m),C.Df)
w=E.cc(d)
return new B.u(v.a,null,new E.aQ0(this.e,!1,this.d,B.a([null,(w==null?$.c8():w).dx],x),new A.ery(this),null),null)}}
A.cnN.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.cc(d)
if(h==null)h=$.c8()
x=B.a2(d,C.ab,y.w).w.a.a
w=j.r
v=w.length===0
u=!v&&x<600&&j.d
t=G.Aa(B.J(i,i,i,j.c,!0,i,i,i,i,i,!1,i,!0,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,C.o,i),d,u,!1,!1,!1)
s=B.a([],y.p)
s.push(H.R(t,1))
r=B.h(s,C.k,i,C.b,C.j,0,C.c)
if(v)return new B.az(h.a.b,!0,r,i)
v=E.cc(d)
v=E.r5((v==null?$.c8():v).ay.d)
s=E.cc(d)
s=E.r5((s==null?$.c8():s).ay.d)
if(x<600)q=M.bp
else q=x<1024?M.cG:M.bV
p=B.a([],y.T)
for(o=w.length,n=0;n<w.length;w.length===o||(0,B.H)(w),++n){m=w[n]
l=m.c
k=E.mJ(l)
if(k==null)k=""
p.push(new P.dT(k,m.a,l,!0,m))}return new B.az(h.a.b,!0,AI.uG(r,E.nAq(),p,!1,q,i,i,E.n_a(j.y,i),new P.cf(v.a,s.b),j.x,j.w,j.d),i)}}
A.bUJ.prototype={
p(){return new A.bV_()}}
A.bV_.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aX(x.as.b.b,w)
v=this.d=new H.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
giW(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aX(x.as.b.c,w)
v=this.e=new H.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
m(){var x=this.gee(),w=$.a3()
x.k1$=w
x.id$=0
x=this.giW()
x.k1$=w
x.id$=0
this.R()},
cen(){var x=this,w=null,v=x.a
if(v.c.a.c.jO(v.d).length===0)return E.adS(C.aE,w,w,N.DU,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.qY(v.c.a.c,v.d,new A.imO(x),new A.imP(x),L.lf,w)},
b3z(){return new AD.tm(new A.ink(this),new A.inm(this),null)},
cf(){var x=0,w=B.aq(y.H),v=this
var $async$cf=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cK(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fi(null)
return B.ao(null,w)}})
return B.ap($async$cf,w)},
h(d){return new B.bu(new A.is1(this,d),null,this.a.c.a.c,null)}}
A.dly.prototype={
h(d){var x=this.d.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),w=this.c,v=w.b,u=B.U(2020,1,1,0,0,0,0),t=B.U(2040,12,31,0,0,0,0)
return E.mZW($.du(),this.e,u,x,t,w.gqV(),v.f)}}
A.cd9.prototype={
h(d){var x,w=this,v=null,u=B.d(w.c,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),t=B.S(d,C.z)
t=t==null?v:t.gT()
t=(t==null?C.w:t).a1(1)>=1.6?B.d(w.e.fV(w.d),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v):v
x=B.S(d,C.z)
x=x==null?v:x.gT()
x=(x==null?C.w:x).a1(1)>=1.6?v:w.e.fV(w.d)
return E.Ce(v,new A.l9E(w,d),!1,v,v,t,u,v,x)}}
A.bVc.prototype={
p(){return new A.dmV()}}
A.dmV.prototype={
gcc(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.du()
v=O.ut(x.i(0,B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gcc()
x.k1$=$.a3()
x.id$=0
this.R()},
h(d){return new B.bu(new A.iw4(this),null,this.gcc(),null)}}
A.bdj.prototype={
h(d){var x=B.bX([1,new Av.y2(this.e)],y.S,y.bA)
return A6.lN(null,B.a([new A6.fn(null,null,B.a([this.c,C.an,this.d],y.p))],y.aY),x,A7.dB,A7.fG)}}
A.cbi.prototype={
p(){var x=null,w=y.z
return new A.bkU(new B.ak(x,y.r),new H.cA(K.bu,$.a3()),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
A.bkU.prototype={
gfq(){var x=this.d
return x===$?this.d=Ak.Af(new A.kv9()):x},
m(){var x=this.f
x.k1$=$.a3()
x.id$=0
this.R()},
cof(d,e,f,g){var x=this.c
x.toString
return E.em3(new A.kv4(d,null,f,e,!0),x,y.y)},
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
return B.ae(E.em3(new A.kv8(r),p,y.y),$async$cK)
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
bA(d){return this.bjo(d)},
bjo(d){var x=0,w=B.aq(y.H),v,u=this,t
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
dz(d){return this.cCq(d)},
cCq(d){var x=0,w=B.aq(y.H),v=this,u,t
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
hz(){var x=this,w=x.a.c,v=!1
if(w.f)if(!x.r)if(w.r===F.dd){w=w.as
w=(w==null?null:w.ghZ())===!0&&x.a.c.jH()}else w=v
else w=v
else w=v
if(w){An.wP()
w=x.gfq()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.mz7(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
eo(){var x=0,w=B.aq(y.H),v=this,u
var $async$eo=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bA(F.bk),$async$eo)
case 2:if(v.c!=null&&v.a.c.r===F.bk){u=v.a.c
u.fg(F.bk)
u.CW=0
u.W()}return B.ao(null,w)}})
return B.ap($async$eo,w)},
ic(){var x=0,w=B.aq(y.H),v,u=this,t,s
var $async$ic=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:s=u.a.c
if(!s.f||u.r||s.CW!=null){x=1
break}s=u.c
s.toString
x=3
return B.ae(E.em3(new A.kvc(u),s,y.g),$async$ic)
case 3:t=e
if(u.c!=null)if(t!=null)t.b.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$ic,w)},
awZ(d,e,f){var x,w,v,u,t,s=this,r=null,q="Commands",p=B.d(d,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),o=B.a([],y.p)
if(e){x=s.a.c
o.push(A.erx(AK.uU,x.ge_(),new D.e(x.b.b).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")))}if(f)o.push(A.erx(AL.BN,s.gis(),new D.e(s.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")))
x=f?s.z:r
w=s.c
w.toString
w=B.a2(w,C.ab,y.w).w
v=s.c
v.toString
v=B.S(v,C.z)
v=v==null?r:v.gT()
v=(v==null?C.w:v).a1(1)
u=s.glc()
t=s.a
o.push(new G.co(w.a.a/v>=240?new B.n(C.bH,E.erR(B.d(new D.e(t.c.b.b).j(q,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,u),r):A.erx(Ac.jI,u,new D.e(t.c.b.b).j(q,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")),x))
return E.erw(o,r,p)},
ZD(d){return this.awZ(d,!1,!1)},
awY(d,e){return this.awZ(d,e,!1)},
cmI(d,e){return this.awZ(d,!1,e)},
h(d){return new B.bu(new A.kv1(this),null,this.a.c,null)},
aBY(d){var x,w,v,u=null,t=this.a.c
switch(t.y.a){case 1:t=d.$0()
break
case 0:t=B.J(u,u,u,I.c7r,!1,u,u,u,u,u,!1,u,!1,u,u,u,u,u,u,u,u,u,u,u,u,u,new D.e(t.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen"),u,u,!0,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.o,u)
break
case 2:x=t.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=this.c
v.toString
w=E.adS(B.a([E.M2(!1,B.d(P.T(v).gi0(),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,t.ge_())],y.p),u,x,N.ahV,w)
t=w
break
default:t=u}return t},
aER(d){var x,w,v,u,t,s=this,r="Hours logged",q="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",p="Erfasste Stunden",o=B.a([],y.s)
for(x=0;x<7;++x){w=s.a.c.b.b
v=B.U(B.am(d),B.au(d),B.aF(d)+x,0,0,0,0)
o.push(w===F.ao?F.ci[B.b7(v)-1]:new D.e(w).gct()[B.b7(v)-1])}w=new D.e(s.a.c.b.b).j(r,q,"\u8a18\u9332\u3057\u305f\u6642\u9593",p)
v=B.a([],y.cw)
for(u=s.a.c.hC(d),t=0;t<7;++t)v.push(u[t]/60)
u=s.c
u.toString
u=E.cc(u)
w=B.a([new E.Ch(w,v,(u==null?$.c8():u).a.d)],y.bO)
v=new D.e(s.a.c.b.b).j(r,q,"\u8a18\u9332\u3057\u305f\u6642\u9593",p)
u=s.c
u.toString
u=B.S(u,C.z)
u=u==null?null:u.gT()
return E.mZQ(132+56*C.i.H((u==null?C.w:u).a1(1)-1,0,1),o,v,w,new Af.qO("","",null,new A.kvd(s)))}}
A.bdZ.prototype={
h(d){return new G.a6(new A.i1S(this),null)}}
A.bM1.prototype={
p(){return new A.d1b(new B.ak(null,y.K))}}
A.d1b.prototype={
gvY(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oY()
w=O.uN(x,v.a.c,$.nHx())
w.dn()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gvY().m()
this.R()},
h(d){return new B.bu(new A.hsL(this),null,this.gvY().b,null)}}
A.dgG.prototype={
mW(d){return C.d.co(L.ib,new A.i9B(d))},
f6(d){var x=d.ghQ()==="en"?N.ai1:new A.e31(new D.e(AV.hcU(d.ghQ())))
return new B.hE(x,y.ak)},
mK(d){return!1}}
A.e31.prototype={
a25(d){var x=this.a,w=d===1,v=w?"1 row":""+d+" rows",u=x.dI(d),t=""+d
w=w?"1 Zeile":t+" Zeilen"
return x.j(v,"\u0639\u062f\u062f \u0627\u0644\u0635\u0641\u0648\u0641: "+u,t+"\u884c",w)}}
var z=a.updateTypes(["~(k7)","y(h5)","M6(c)","bI<~>()","a0X(c)","a6()","adN(c,+comment,opensDay,position(+at,id,person,status,task,text(aW,m,m,dZ?,m,+(m,m,m,m)),y,jb))","b8(c,cA,~()?)","Bp<~>(fD)","a6(c,b?)","kj<m>(c,E)","adO<~>(b(c))","PN(c)","db(c,f,y,w)","ki<a8?>(c,b?)","adM(c,~(),y)","~(en)","~(em)","ex(c,E)","~(ep)","~(eg)","m(r,fq)","aUT(c,iD<aW>)","Dt(c,W<V>,b?)","~(bW)","ho(c,b?)","n9(c,b?)","Cg(c,bW,W<V>)","n9(c,W<V>,b?)","b(m,m,m,vi)","~()","a11(b)","bu(c,e0)","~(F8)","m(r,m,fq)","adK(c,b?)","Hb(dJ)","~(qQ)","~(eQ)"])
A.ery.prototype={
$4(d,e,f,g){var x=null,w=g.gap()
if(w==null)w=24
return B.Q(B.bs(this.a.c,new B.bb(w,x,x,x,x,e,x,x,x)),x,x)},
$S:z+13}
A.imO.prototype={
$2(d,e){var x=null,w=this.a.c
w.toString
w=E.cc(w)
return B.d(e,x,x,x,x,x,x,x,x,x,(w==null?$.c8():w).b.f,C.a1,x,x,x,x)},
$S:58}
A.imP.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aX(t[5],u)
x=t[2]
w=x==="maya"?M.cw:M.fa
x=v.d0(x)
v=t[0]
return E.nKF(null,e.c,x,w,t[3],u,v)},
$S:z+6}
A.ink.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mn(x.d,d)},
$S:1}
A.inm.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return H.B(B.a([H.R(E.M9(x,!1,e,x,!0,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.etb(Ah.pV,f,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.co,x,C.b,C.j,12,x,x)},
$S:z+7}
A.is1.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bu(new A.irG(x,v,this.b),null,v,null)},
$S:11}
A.irG.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2="Erledigt",a3="Reminder",a4="Erinnerung",a5=this.a,a6=this.b,a7=a5.a.c.a.c.jO(a6.b.a),a8=a5.a.c.a.c.x===F.h7,a9=B.a2(this.c,C.ab,y.w).w.a.a>=600,b0=a6.b,b1=a6.c?a6.js(new D.e(a5.a.c.a.c.b.b)):C.dI,b2=a5.a,b3=b2.c.a.c.b.b,b4=B.d(new D.e(b3).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
b3=E.erw(C.aE,A.erx(B.b2(b3===F.ao?A0.mL:Y.nj,h,h,h,h,h,h,h,h,h,h,h,h,h),a5.git(),new D.e(b3).j("Back","\u0631\u062c\u0648\u0639","\u623b\u308b","Zur\xfcck")),b4)
if(a8){b4=a9?h:a5.b3z()
x=b4
b4=b2
b2=x}else{b2=a6.ghZ()?a5.a.c.gij():h
b4=a5.a
b2=E.M2(!1,B.d(new D.e(b4.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,h,b2)}b4=b4.c.a.c
w=b4.x
b4=b4.b.b
v=y.p
b4=B.a([E.mGC(new A.ipz(a5),w.a,B.a([B.d(new D.e(b4).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new D.e(b4).pW(a7.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a8){a6=B.a([a5.cen()],v)
if(a9)a6.push(a5.b3z())
C.d.D(b4,a6)}else{w=E.mGD(B.d(b0.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),N.ahW)
u=new D.e(a5.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.M9(h,!1,a5.gee(),h,!0,b1.v(0,"title"),h,h,h,h,h,h,h,h,u,1,h,!1,new A.ipA(a5,a6),h,h,h,h,h,h,h)
t=new D.e(a5.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.M9(h,!1,a5.giW(),h,!0,h,h,h,h,h,h,h,h,h,t,5,3,!1,new A.ipC(a5,a6),h,h,h,h,h,h,h)
s=a5.a.c.a.c.b.b
r=b1.v(0,"due")
q=new D.e(a5.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e)
p=b1.v(0,"estimate")
o=a5.a.c.a.c.b.b
q=E.aUS(new B.a7(C.F,h,h,E.n_e(480,5,new A.ipD(a6,b0),new D.e(o).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),b0.r),h),!0,p,h,q,!1)
p=new D.e(o).j(d,a0,"\u512a\u5148\u5ea6",a1)
o=new D.e(o).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.G)
for(m=y.X,l=0;l<3;++l){k=L.jc[l]
j=new D.e(a5.a.c.a.c.b.b)
n.push(new E.Jo(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}p=E.aUS(E.mGz(new A.ipE(a6,b0),n,o,b0.w,y.W),!0,h,h,p,!1)
o=new D.e(a5.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
n=B.a([],v)
for(m=b0.x.a,l=0;l<3;++l){i=F.hU[l]
j=new D.e(a5.a.c.a.c.b.b)
n.push(new E.bqk(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.ipF(a6,i),h,h))}o=E.aUS(Aa.i4(n,K.au,8,8),!0,h,h,o,!1)
n=a5.a.c.a.c.b.b
m=b0.z
n=B.a([E.Ce(h,h,!1,h,h,h,B.d(new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),E.mGt(new A.ipG(a6,b0),new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),b0.y),h),E.Ce(h,h,!1,h,h,h,B.d(new D.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),E.n_g(new A.ipH(a6,b0),new D.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),m),h)],v)
if(m){m=a5.a.c.a.c.b.b
n.push(new A.cd9(new D.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b0.Q,new D.e(m),new A.ipI(a6,b0),h))}C.d.D(b4,B.a([new B.a7(C.F,h,h,w,h),u,t,new G.a6(new A.ipJ(a5,b0,b1,a6),h),new A.dly(a6,new D.e(s),r,h),q,p,o,E.PJ(n,h,h)],v))}return H.pY(!1,A.aUU(B.h(b4,C.k,h,C.b,C.j,16,C.c),b2,b3),new A.ipK(a5),y.cM)},
$S:z+14}
A.ipK.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.ipz.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=AU.ly[d]
x.W()
return null},
$S:2}
A.ipA.prototype={
$1(d){return this.b.pi(d,this.a.a.c.a.c.b.b)},
$S:1}
A.ipC.prototype={
$1(d){return this.b.pd(d,this.a.a.c.a.c.b.b)},
$S:1}
A.ipJ.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=B.a2(d,C.ab,y.w).w,j=e.b
if(j>=600){x=B.S(d,C.z)
x=x==null?l:x.gT()
w=(x==null?C.w:x).a1(1)<1.5}else w=!1
if(!(k.a.a<600))j=C.i.H(w?(j-16)/2:j,0,320)
k=m.a
x=new D.e(k.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
v=y.s
u=B.a([],v)
for(t=0;t<3;++t)u.push(F.bl[t].a)
s=m.b
r=m.c
q=m.d
p=y.N
u=E.mGv(k.a.c.a.c.gl0(),l,r.v(0,"project"),l,x,new A.inQ(q,s),u,s.d,p)
x=k.a.c.a.c.b.b
o=new D.e(x).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=new D.e(x).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
x=new D.e(x).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder")
v=B.a([],v)
for(t=0;t<5;++t)v.push(F.bT[t].a)
return H.bf(K.K,B.a([new B.u(j,l,u,l),new B.u(j,l,E.mGv(k.a.c.a.c.gkZ(),x,r.v(0,"assignee"),n,o,new A.inR(q,s),v,s.e,p),l)],y.p),K.au,C.y,K.K,16,16,l)},
$S:z+18}
A.inQ.prototype={
$1(d){var x=this.a
x.b=this.b.oV(d)
x.W()
return null},
$S:1}
A.inR.prototype={
$1(d){var x=this.a
x.b=this.b.oS(d)
x.W()
return null},
$S:1}
A.ipD.prototype={
$1(d){var x=this.a
x.b=this.b.oT(d)
x.W()
return null},
$S:2}
A.ipE.prototype={
$1(d){var x=this.a
x.b=this.b.oU(d)
x.W()
return null},
$S:z+19}
A.ipF.prototype={
$1(d){return this.a.nS(this.b)},
$S:3}
A.ipG.prototype={
$1(d){var x=this.a
x.b=this.b.ns(d)
x.W()
return null},
$S:25}
A.ipH.prototype={
$1(d){var x=this.a
x.b=this.b.nJ(d)
x.W()
return null},
$S:3}
A.ipI.prototype={
$1(d){var x=this.a
x.b=this.b.oW(d)
x.W()
return null},
$S:2}
A.l9E.prototype={
$0(){return this.biP()},
biP(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.d
t.a=new E.Mb(C.q.cs(r,60),C.q.a6(r,60))
r=v.b
x=2
return B.ae(E.mz4(new A.l9D(t,s),r,y.j),$async$$0)
case 2:u=e
if(r.e!=null&&u!=null)s.f.$1(u.a*60+u.b)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.l9D.prototype={
$1(d){var x=null,w=this.b
return E.cnS(new A8.fj(new A.l9C(this.a,w),x),x,x,B.d(w.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
$S:z+2}
A.l9C.prototype={
$2(d,e){var x,w,v,u,t=null,s=y.p,r=B.a([],s)
for(x=[!0,!1],w=this.a,v=this.b,u=0;u<2;++u)r.push(new B.aJ(new A.l9A(w,v,x[u],e),t))
return B.h(B.a([H.bf(K.K,r,K.au,C.y,K.K,8,16,t),E.M2(!1,B.d(P.T(d).gmy(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,t,new A.l9B(w,d))],s),C.k,t,C.b,C.j,16,C.c)},
$S:126}
A.l9A.prototype={
$1(d){var x,w,v,u=this,t=null,s=P.T(d),r=u.c,q=r?s.geD():s.geP(),p=B.d(q,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),o=r?24:60,n=y.S,m=J.kt(o,n)
for(x=0;x<o;++x)m[x]=x
w=u.a
v=w.a
v=r?v.a:v.b
return B.h(B.a([new E.aUP(p,!0,t,t),E.n_j(m,new A.l9y(u.b),new A.l9z(w,u.d,r),q,v,100,n)],y.p),C.v,t,C.b,C.f,0,C.c)},
$S:193}
A.l9y.prototype={
$1(d){var x=this.a.e
return C.A.dX(x.dI(d),2,x.dI(0))},
$S:23}
A.l9z.prototype={
$1(d){return this.b.$1(new A.l9x(this.a,this.c,d))},
$S:2}
A.l9x.prototype={
$0(){var x=this,w=x.b,v=w?x.c:x.a.a.a
w=w?x.a.a.b:x.c
return x.a.a=new E.Mb(v,w)},
$S:0}
A.l9B.prototype={
$0(){var x=this.a.a
B.aC(this.b,!1).aQ(x)
return null},
$S:0}
A.jWe.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(d))},
$S:4}
A.kZ2.prototype={
$1(d){var x=this.a.e.gba()
return x==null?null:x.iQ()},
$S:90}
A.kZ1.prototype={
$1(d){return Aj.Ae(new A.kYA(this.a),C.ac,null,C.ac,y.H)},
$S:z+8}
A.kYA.prototype={
$3(d,e,f){var x=this.a
return new B.bu(new A.kYm(x),null,x.a.c,null)},
$S:271}
A.kYm.prototype={
$2(d,e){return new G.a6(new A.kY9(this.a),null)},
$S:z+9}
A.kY9.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.wk(new A.kXN(w,x),new A.kXO(),new A.kXP(w),new A.kXQ(w,x),484,new A.kXR(w),v,null,y.N)},
$S:z+10}
A.kXR.prototype={
$1(d){if(d==null)this.a.a.c.fi(null)},
$S:62}
A.kXQ.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.gfq()
if(AC.O2(B.a2(d,C.ab,y.w).w.a.a).a>=2){x=E.cc(d)
if(x==null)x=$.c8()
w=E.cc(d)
if(w==null)w=$.c8()
u=new B.ac(new B.ah(v,v,new B.iE(C.p,C.p,new B.as(x.a.d,w.e,C.L,-1),C.p),v,v,v,v,C.V),C.cE,A.nmQ(u),v)}else u=A.nmQ(u)
return t.rZ(u,this.b)},
$S:7}
A.kXO.prototype={
$1(d){return E.mGy(d,null,y.H)},
$S:z+11}
A.kXN.prototype={
$2(d,e){var x=this.a
return x.gfq().rP(new A.bUJ(x,e,new G.aw(e,y.O)),this.b)},
$S:87}
A.kXP.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=null,n=this.a,m=n.a.c,l=E.erw(C.aE,o,B.d(new D.e(m.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o))
m=m.y===L.es&&m.gjx().length!==0
x=n.a.c.b.b
w=B.d(new D.e(x).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=y.p
m=B.a([AE.pG(E.adS(C.aE,I.dxO,B.d(new D.e(x).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),N.DU,w),!1,!1,!1,m)],v)
x=n.a.c
if(x.y===L.es&&x.gj9().length!==0){x=B.d(new D.e(n.a.c.b.b).j("By project","\u062d\u0633\u0628 \u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u5225","Nach Projekt"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=B.a([],v)
for(w=y.R,u=0;u<3;++u){t=F.bl[u]
s=n.a.c
r=s.b.b
q=D.aX(t.b,r)
p=new D.e(r).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben")
s=s.gj9()
s=new D.e(r).dI(new B.aV(s,new A.kWY(t),B.aM(s).l("aV<1>")).gag(0))
r=n.c.q(w)
r=r==null?o:r.w.c
if(r==null)r=$.c8()
v.push(new E.Dt(new B.N(q,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),new B.N(p,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,new B.N(s,o,r.b.b,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,new A.kWQ(n,t),!1,o,o,o))}m.push(E.PJ(v,x,o))}return A.aUU(B.h(m,C.k,o,C.b,C.j,24,C.c),o,l)},
$S:z+12}
A.kWY.prototype={
$1(d){return d.d===this.a.a},
$S:z+1}
A.kWQ.prototype={
$0(){var x=this.a.a.c
new A.kWM(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.kWM.prototype={
$1(d){d.a=L.HP
d.d=B.cs([this.a.a],y.N)},
$S:z+0}
A.kWD.prototype={
$1(d){var x=this.a.a.c
new A.kV6(d).$1(x.c)
x.W()
return null},
$S:1}
A.kV6.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.kWE.prototype={
$0(){return this.a.a.c.pk()},
$S:0}
A.kWF.prototype={
$0(){var x=this.a.a.c
new A.kV5().$1(x.c)
x.W()
return null},
$S:0}
A.kV5.prototype={
$1(d){return d.a=L.fo},
$S:z+0}
A.kWG.prototype={
$0(){var x=this.a.a.c
new A.kV4(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.kV4.prototype={
$1(d){var x=B.aU(d.d,y.N)
x.aw(0,this.a)
return d.d=x},
$S:z+0}
A.kWH.prototype={
$0(){var x=this.a.a.c
new A.kV2(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.kV2.prototype={
$1(d){var x=B.aU(d.e,y.N)
x.aw(0,this.a)
return d.e=x},
$S:z+0}
A.kWI.prototype={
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
if(q){q=A.o5u(p)
u.push(E.ko(B.d(new D.e(p.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,!1,r,q))}q=E.adS(u,r,w,N.DU,x)}else{x=s.c
p=B.d(new D.e(x.a.c.b.b).oz(p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=B.a([],y.p)
for(u=q.length,t=0;t<q.length;q.length===u||(0,B.H)(q),++t)w.push(A.o5y(x,q[t]))
q=E.PJ(w,p,AT.afP)}return q},
$S:287}
A.kOo.prototype={
$1(d){return this.a.$0()},
$S:3}
A.kSF.prototype={
$0(){return A.nmL(this.a)},
$S:0}
A.kU1.prototype={
$1(d){return d.lk()},
$S:z+0}
A.kU5.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mG(v.a):x.dz(v)},
$S:0}
A.kU6.prototype={
$0(){var x=this.a,w=this.b
return A.blu(x,w,new A.kU4(x,w,this.c))},
$S:0}
A.kU4.prototype={
$0(){return this.a.a.c.iU(this.b,!this.c.y)},
$S:0}
A.kU7.prototype={
$0(){return A.nmA(this.a,this.b)},
$S:0}
A.kU8.prototype={
$1(d){return this.a.a.c.mG(this.b.a)},
$S:25}
A.kTO.prototype={
$0(){var x=this.a,w=x.a.c.p0(this.b),v=x.gfq(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.mz7(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.kTD(x,w))},
$S:0}
A.kTD.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pg(this.b)
x.z=w.giY()
x.W()
return null},
$S:0}
A.kOn.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.kOc.prototype={
$1(d){return d.y},
$S:z+1}
A.kOd.prototype={
$0(){var x=this.a,w=this.b
return A.blu(x,w,new A.kO8(x,w,this.c))},
$S:0}
A.kO8.prototype={
$0(){return this.a.a.c.iU(this.b,!this.c)},
$S:0}
A.kOe.prototype={
$0(){return A.e8r(this.a,this.b)},
$S:0}
A.kOf.prototype={
$0(){return A.nmA(this.a,this.b)},
$S:0}
A.kTk.prototype={
$0(){return this.a.a.c.oR(this.b,this.c)},
$S:0}
A.kNL.prototype={
$3(d,e,f){return new E.adM(e,Ag.nK,this.a,N.b2P,null)},
$S:z+15}
A.kSr.prototype={
$0(){return A.kR2(this.a)},
$S:8}
A.kRY.prototype={
$1(d){var x=null,w=this.b
return E.cnS(new A8.fj(new A.kRR(this.a,w),x),x,new A.kRS(d),B.d(new D.e(w.a.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
$S:z+2}
A.kRS.prototype={
$0(){return B.aC(this.a,!1).eJ()},
$S:0}
A.kRR.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=this.b,n=new D.e(o.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status"),m=B.a([],y.f)
for(x=y.m,w=0;w<3;++w){v=L.j3[w]
u=new D.e(o.a.c.b.b)
m.push(new E.qa(v,new B.N([u.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),u.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),u.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][v.a],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x))}x=this.a
n=E.aUW(p,m,n,new A.kRA(x,e),x.a,y.A)
m=new D.e(o.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
u=B.a([],y.n)
for(t=y.e,w=0;w<3;++w){v=L.j9[w]
s=new D.e(o.a.c.b.b)
u.push(new E.qa(v,new B.N([s.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),s.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),s.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][v.a],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),t))}t=y.p
m=B.a([n,E.aUW(p,u,m,new A.kRB(x,e),x.d,y.B)],t)
u=new D.e(o.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
s=B.a([],n)
for(w=0;w<3;++w)s.push(F.bl[w].a)
r=o.a.c
q=y.N
s=E.mGu(p,p,r.gl0(),u,new A.kRC(x,e),s,p,x.b,q)
r=new D.e(r.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(w=0;w<5;++w)n.push(F.bT[w].a)
n=B.a([s,E.mGu(p,p,o.a.c.gkZ(),r,new A.kRD(x,e),n,p,x.c,q)],t)
u=o.a.c.b.b
return B.h(B.a([new U.hS(m,180,16,p),new U.hS(n,180,16,p),H.bf(K.K,B.a([E.M2(!1,B.d(new D.e(u).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p,new A.kRF(x,o,d)),E.ko(B.d(new D.e(u).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,new A.kRG(o,d))],t),K.au,C.y,K.K,8,12,p)],t),C.k,p,C.b,C.j,16,C.c)},
$S:126}
A.kRA.prototype={
$1(d){return this.b.$1(new A.kRi(this.a,d))},
$S:z+16}
A.kRi.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kRB.prototype={
$1(d){return this.b.$1(new A.kRh(this.a,d))},
$S:z+17}
A.kRh.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.kRC.prototype={
$1(d){return this.b.$1(new A.kRg(this.a,d))},
$S:19}
A.kRg.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kRD.prototype={
$1(d){return this.b.$1(new A.kRf(this.a,d))},
$S:19}
A.kRf.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kRF.prototype={
$0(){var x=this.b.a.c
new A.kRe(this.a).$1(x.c)
x.W()
B.aC(this.c,!1).aQ(null)},
$S:0}
A.kRe.prototype={
$1(d){var x=this.a
d.a=x.a
d.d=x.b
d.e=x.c
d.b=x.d},
$S:z+0}
A.kRG.prototype={
$0(){A.nmL(this.a)
B.aC(this.b,!1).aQ(null)},
$S:0}
A.lNa.prototype={
$1(d){return new B.t(new B.E(0,480,0,B.a2(d,C.ab,y.w).w.a.b*0.8),this.a.$1(d),null)},
$S:217}
A.leb.prototype={
$0(){return new G.a6(new A.le4(this.a,this.b),null)},
$S:z+5}
A.le4.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=a0.b,i=A.nia(d,j),h=this.a.a,g=this.b,f=y.p,e=B.a([],f)
for(x=0;x<2;++x){w=A4.eJ[x]
v=new D.e(g.a.c.b.b)
e.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k))}u=E.mGC(new A.le1(g),h,e)
e=B.a([],f)
if(i){v=H.R(u,1)
t=B.S(d,C.z)
t=t==null?k:t.gT()
e.push(H.B(B.a([v,new B.u(200+(t==null?C.w:t).a1(120),k,A.nno(g),k)],f),C.h,k,C.b,C.j,32,k,k))}else e.push(B.h(B.a([u,A.nno(g)],f),C.k,k,C.b,C.j,16,C.c))
switch(h){case 0:j=g.a.c
s=j.jd(j.Q)
j=g.a.c
r=j.b.e
q=AG.vv(j)
j=g.c
j.toString
j=B.S(j,C.z)
j=j==null?k:j.gT()
p=(j==null?C.w:j).a1(1)
j=g.c
j.toString
j=E.cc(j)
o=(j==null?$.c8():j).b
j=g.a.c.b.b
h=new D.e(j).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
v=new D.e(j).gna()
n=E.mZY(k,h,k,q.b,k,new D.e(j).pI(s,r),168*C.i.H(p,1,1.6),q.a,v)
v=g.a.c.b.b
m=B.h(B.a([B.d(new D.e(v).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),k,k,k,k,k,k,k,k,k,o.r,k,k,k,k,k),B.d(new D.e(v).aZ(r),k,k,k,k,k,k,k,k,k,o.b,k,k,k,k,k),B.d(new D.e(g.a.c.b.b).pj(s,r),k,k,k,k,k,k,k,k,k,o.f,k,k,k,k,k)],f),C.v,k,C.b,C.j,4,C.c)
j=B.a([E.bqg(p>1.4?B.h(B.a([B.Q(n,k,k),m],f),C.k,k,C.b,C.j,16,C.c):H.B(B.a([n,H.R(m,1)],f),C.h,k,C.b,C.j,16,k,k),k,k,!1,k,k,k)],f)
if(s>0)j.push(g.aER(g.a.c.Q))
h=A.nnq(g)
j.push(new B.a7(C.F,k,k,E.M2(!1,B.d(new D.e(g.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),Ai.ed,k,h),k))
g=new A.bdZ(!1,B.h(j,C.k,k,C.b,C.j,16,C.c),A.o7p(g,i),k)
j=g
break
case 1:j=i?(j-32)/2:k
l=A.o2H(g)
if(j==null){j=B.a([new U.hS(A.nlf(g),150,12,k),A.nkV(g)],f)
if(l!=null)j.push(l)
j.push(A.nkC(g,220))}else{h=B.aL(A.nlf(g),y.l)
if(l!=null)h.push(l)
j=B.a([new U.hS(h,150,12,k),new A.bdZ(!1,A.nkV(g),A.nkC(g,Math.max(220,j*7/12-31)),k)],f)}j=B.h(j,C.k,k,C.b,C.j,24,C.c)
break
default:j=k}e.push(j)
return B.h(e,C.k,k,C.b,C.j,24,C.c)},
$S:16}
A.le1.prototype={
$1(d){var x=this.a.a.c
x.w=A4.eJ[d]
x.W()
return null},
$S:2}
A.lcL.prototype={
$0(){return this.a.a.c.jY(-1)},
$S:0}
A.lcM.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.a.c,t=u.b.b
u=u.Q
x=B.S(d,C.z)
x=x==null?w:x.gT()
u=new B.b5(B.a(new D.e(t).pn(u,e.b<(x==null?C.w:x).a1(320)).split(" \u2013 "),y.s),new A.lcK(),y.c_).aE(0," \u2013 ")
t=v.a.c
t=new D.e(t.b.b).qv(t.Q)
v=v.c
v.toString
v=E.cc(v)
return B.d(u,w,w,w,w,w,w,t,w,w,(v==null?$.c8():v).b.c,C.a1,w,w,w,w)},
$S:96}
A.lcK.prototype={
$1(d){return B.kn(d," ","\xa0")},
$S:12}
A.lcN.prototype={
$0(){return this.a.a.c.jY(1)},
$S:0}
A.lcE.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:119}
A.lcD.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:89}
A.ld5.prototype={
$0(){return A.lcR(this.a)},
$S:8}
A.lcT.prototype={
$1(d){var x=null,w=this.a.a.c,v=w.b.b,u=B.d(new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cnS(new A.bVc(w,x),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),new A.lcS(d),u)},
$S:z+2}
A.lcS.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.ldF.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:u=v.a
t=u.a.c.b.b
x=2
return B.ae(u.cof(new D.e(t).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),new D.e(t).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),!0),$async$$0)
case 2:if(e===!0&&u.c!=null){u=u.a.c
u.f=!1
u.fg(F.bk)}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.ldG.prototype={
$1(d){var x=this.a
new A.ldn(x,d).$0()
x.W()
return null},
$S:z+38}
A.ldn.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ldH.prototype={
$1(d){var x=this.a
new A.ldm(x,d).$0()
x.W()
return null},
$S:9}
A.ldm.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.ldI.prototype={
$1(d){var x=this.a
new A.ldl(x,d).$0()
x.W()
return null},
$S:z+20}
A.ldl.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.ldK.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(d*60))},
$S:z+21}
A.ldL.prototype={
$1(d){var x=this.a
new A.ldk(x,d).$0()
x.W()
return null},
$S:9}
A.ldk.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.iw4.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c,r=s.b.b,q=new D.e(r),p=t.gcc(),o=p.f?p.js(q):C.dI,n=q.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),m=p.r?u:D.r4(p.a,p.b),l=B.U(2020,1,1,0,0,0,0),k=B.U(2040,12,31,0,0,0,0),j=y.p
j=B.a([E.mZX($.du(),o.v(0,"start"),l,u,n,k,p.gpQ(),m),E.PJ(B.a([new A.cd9(q.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),p.c,q,new A.ivC(t),u)],j),u,u)],j)
x=o.v(0,"end")
if(x!=null)j.push(E.cng(u,x,u,u,u))
n=q.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
p=p.d
m=B.a([],y.M)
for(l=y.t,w=0;w<3;++w){v=F.bl[w]
m.push(new E.qa(v.a,new B.N(D.aX(v.b,r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),l))}j.push(E.aUW(o.v(0,"project"),m,n,new A.ivD(t),p,y.N))
r=q.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
p=q.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
j.push(E.M9(u,!1,u,u,!0,o.v(0,"note"),u,u,u,u,p,u,u,u,r,4,2,!1,new A.ivF(t),u,u,u,u,u,u,u))
j.push(E.M2(!1,B.d(q.j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.ivG(t,s,d)))
return B.h(j,C.k,u,C.b,C.j,16,C.c)},
$S:85}
A.ivC.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.iv5(x,d).$0()
w.W()
return null},
$S:2}
A.iv5.prototype={
$0(){return this.a.gcc().c=this.b},
$S:0}
A.ivD.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.iv3(x,d).$0()
w.W()
return null},
$S:1}
A.iv3.prototype={
$0(){return this.a.gcc().d=this.b},
$S:0}
A.ivF.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.iv2(x,d).$0()
w.W()
return null},
$S:1}
A.iv2.prototype={
$0(){return this.a.gcc().e=this.b},
$S:0}
A.ivG.prototype={
$0(){if(this.b.oO(this.a.gcc()))B.aC(this.c,!1).aQ(!0)},
$S:0}
A.lp7.prototype={
$0(){return new G.a6(new A.lo9(this.a,this.b),null)},
$S:z+5}
A.lo9.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=null,b1="\u060c ",b2=" \xb7 ",b3="Fieldwork Studio",b4=B.S(b5,C.z)
b4=b4==null?b0:b4.gT()
b4=b6.b/(b4==null?C.w:b4).a1(1)
x=b4>=540
w=this.a
v=w.a.c.gnR()
u=$.du()
t=B.U(B.am(u),B.au(u),B.aF(u)+(1-B.b7(u)),0,0,0,0)
u=B.d(new D.e(w.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
s=y.p
r=B.a([],s)
for(q=y.O,p=this.b,o=p.a.c,n=y.x,m=0;m<5;++m){l=F.bT[m]
k=l.a
j=w.a.c
i=j.b.b
h=l.b
g=Ap.i2(new AP.G7(C.J,b0,32,b0,32,AQ.eM,new E.VS(D.aX(h,i),b0,32,W.eh(b0,b0,new B.aH(o,n),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,X.aQ,b0,b0),new G.aw("today-team-lead-"+k,q)),b0),1.15,0)
i=D.aX(h,i)
f=j.jq(k)
A:{if(f!=null){k=w.a.c.b.b
k=D.aX(f.b,k)
break A}k=new D.e(w.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}r.push(new E.Dt(new B.N(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.N(k,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.a4(!0,g,b0),b0,b0,b0,!1,b0,b0,b0))}e=E.PJ(r,u,b0)
u=B.d(new D.e(w.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r=B.a([],s)
if(v.length===0){o=w.a.c.b.b
n=B.d(new D.e(o).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r.push(E.Ce(b0,b0,!1,b0,b0,B.d(new D.e(o).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),n,b0,b0))}for(o=v.length,m=0;n=v.length,m<n;v.length===o||(0,B.H)(v),++m)r.push(A.o8v(w,v[m]))
o=w.a.c.b.b
k=B.d(new D.e(o).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
o=n===0?b0:new D.e(o).oa(new B.aV(v,new A.lnL(),B.aM(v).l("aV<1>")).gag(0),v.length)
o=o==null?b0:B.d(o,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r.push(E.Ce(Ay.SV,new A.lnM(w),!1,b0,b0,o,k,b0,b0))
d=E.PJ(r,u,Ax.iT)
u=w.a.c.b.b
r=new D.e(u).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
o=u===F.ao?b1:b2
u=B.d(r+o+new D.e(u).j(b3,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",b3),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
o=B.a([],s)
if(w.a.c.god().length===0)o.push(E.Ce(b0,b0,!1,b0,b0,b0,B.d(new D.e(w.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),b0,b0))
for(r=G.a_(w.a.c.god(),0,y.a5),n=J.P(r.a),r=r.b,k=new G.a0(n,r);k.B();){j=k.c
j=j>=0?new B.v(r+j,n.gF()):B.M(B.X())
a0=j.b
i=new D.e(w.a.c.b.b).nQ(a0)
h=w.a.c
g=h.b.b
a1=a0.a
a2=D.aX(a1[3],g)
g=g===F.ao?b1:b2
a1=h.ca(a1[4])
o.push(new E.Dt(new B.N(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.N(a2+g+B.kn(a1," ","\xa0"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.c1(Ab.kc,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,new G.aw("today-blocks-lead-"+j.a,q)),b0,b0,b0,!1,b0,b0,b0))}a3=E.PJ(o,u,b0)
u=B.d(new D.e(w.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r=B.a([],s)
if(w.a.c.gmX().length===0)r.push(E.Ce(b0,b0,!1,b0,b0,b0,B.d(new D.e(w.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),b0,b0))
for(o=w.a.c.gmX(),n=o.length,m=0;m<o.length;o.length===n||(0,B.H)(o),++m){a4=o[m]
k=w.a.c
j=k.b.b
i=D.aX(a4.b,j)
h=new D.e(j).gct()[B.b7(a4.f)-1]
j=j===F.ao?b1:b2
k=k.ca(a4.d)
r.push(new E.Dt(new B.N(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.N(h+j+B.kn(k," ","\xa0"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.c1(Az.pT,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,new G.aw("today-later-lead-"+a4.a,q)),b0,b0,new A.lnN(w,a4),!1,b0,b0,b0))}a5=E.PJ(r,u,b0)
u=w.a.c.jF(F.iX)
a6=O.lr(new A.lnO(w),w.a.c.a.e.$0(),u,y.k)
u=new A.low()
a7=new G.co(A.o8Z(w),w.w)
a8=new G.co(A.o9c(w,t),w.y)
a9=new G.co(d,w.x)
r=w.a.c.b.b
q=$.du()
o=new D.e(r).gct()[B.b7(q)-1]
n=r===F.ao?b1:b2
p=p.b
q=B.d((o+n+new D.e(r).hK(q)).toUpperCase(),b0,b0,b0,b0,b0,b0,b0,b0,b0,p.r,b0,b0,b0,b0,b0)
w=new D.e(w.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
w=B.a([B.h(B.a([q,B.J(b0,b0,b0,B.d(w,b0,b0,b0,b0,b0,b0,b0,b0,b0,b4<260?p.b:p.a,b0,b0,b0,b0,b0),!1,b0,b0,b0,b0,b0,!1,b0,!1,b0,b0,!0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,C.o,b0)],s),C.v,b0,C.b,C.j,4,C.c)],s)
if(x)w.push(new A.bdj(a7,a8,24,b0))
else C.d.D(w,B.a([a7,a8],s))
if(x)C.d.D(w,B.a([new A.bdj(a9,e,24,b0),H.B(B.a([H.R(u.$1(B.a([a3,a5],s)),1),H.R(a6,1)],s),C.v,b0,C.b,C.j,24,b0,b0)],s))
else C.d.D(w,B.a([a9,a3,e,a6,a5],s))
return u.$1(w)},
$S:10}
A.lnL.prototype={
$1(d){return d.y},
$S:z+1}
A.lnM.prototype={
$0(){return this.a.bA(F.dd)},
$S:0}
A.lnN.prototype={
$0(){return this.a.dz(this.b)},
$S:0}
A.lnO.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=B.d(new D.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),h=B.a([],y.p)
if(J.fd(j.a.c.z.a[0]))h.push(E.Ce(k,k,!1,k,k,k,B.d(new D.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k))
for(x=G.a_(j.a.c.z.a[0],0,y.b0),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=e.b,t=y.O;v.B();){s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.X())
r=s.b
q=r.a
switch(q[1].a){case 0:p=T.cU
break
case 1:p=A5.lt
break
case 2:p=AR.SO
break
case 3:p=Ab.kc
break
default:p=k}o=j.a.c
o=new D.e(o.b.b).lf(r,o.d0(q[3]))
n=j.a.c.b.b
m=D.aX(q[4],n)
l=n===F.ao?"\u060c ":" \xb7 "
q=q[0]
u.toString
q=new D.e(n).ph(q,u)
h.push(new E.Dt(new B.N(o,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N(m+l+B.kn(q," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.c1(p,k,k,k,k,k,k,k,k,k,k,k,k,new G.aw("today-feed-lead-"+s.a,t)),k,k,k,!1,k,k,k))}return E.PJ(h,i,k)},
$S:z+22}
A.low.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,20,C.c)},
$S:63}
A.lgY.prototype={
$0(){var x=this.b
return this.a.a.c.iU(B.a([x.a],y.s),!x.y)},
$S:0}
A.lgX.prototype={
$3(d,e,f){var x,w,v,u,t=this,s=null,r=e.k(0,C.B),q=e.k(0,C.t),p=t.a,o=p.y,n=o!==r,m=B.d(t.b,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),l=t.c,k=l&&t.d!=null,j=t.e
k=k?B.h(B.a([B.d(j,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),t.d],y.p),C.v,s,C.b,C.j,4,C.c):B.d(j,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
l=l?s:t.d
j=W.eh(s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,X.aQ,s,new B.aH(B.dk(s,s,s,s,o?C.kp:C.aL,s,s,s,s,s,s,s,s,s,s,s,s,!0,s,s,s,s,s,s,s,s),y.aP))
o=t.f
x=n?o.d:o.c
w=n?o.b:o.d
v=q||e.k(0,C.S)?A.mQv(t.r,o):C.E
u=r?1:0
u=E.fG(s,o.d,s,s,s,s,x,C.E,w,s,s,s,v,s,s,C.m,u)
return E.Ce(new E.n9(u,s,B.Q(n?B.b2(T.cU,s,s,o.b,s,s,s,s,s,s,s,17,s,s):s,s,s),new G.aw("today-plan-lead-"+p.a,y.O)),s,!1,s,j,k,m,l,s)},
$S:z+23}
A.lkf.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.lkk.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t,s
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t=v.a
s=t.c
s.toString
x=2
return B.ae(A.mSJ(s,new A.lks(v.b,t,v.c,v.d,v.e),y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oe(u)
t.z=s.giY()
t.W()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.lks.prototype={
$1(d){var x,w,v,u,t,s=this,r=null,q=s.a,p=B.d(q,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),o=s.b,n=new D.e(o.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),m=B.a([],y.b8)
for(x=s.c,w=x.length,v=0;v<x.length;x.length===w||(0,B.H)(x),++v){u=x[v]
t=o.a.c
m.push(new A3.bW(D.aX(u.b,t.b.b),r,r,r,t.ca(u.d),C.ap,r,!0,u.a))}x=s.d
w=s.e
return E.cnS(A3.qP(!0,m,r,new A.lkm(o,w),new A.lkn(x,o),r,new A.lko(w),new A.lkp(x),r,360,r,new A.lkq(d),r,q),n,new A.lkr(d),p)},
$S:z+2}
A.lkr.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lkq.prototype={
$1(d){var x=d.x
x.toString
B.fL(x)
B.aC(this.a,!1).aQ(x)
return null},
$S:z+24}
A.lkn.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=e.b,s=this.b,r=s.a.c.b.b
return new B.bu(new A.lkl(this.a,e,s),B.e7(E.M9(x,!1,e.a,x,!0,x,x,t,x,x,new D.e(r).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,x,1,x,!1,x,e.c,x,Ac.jI,new D.e(r).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x),C.n,x),t,x)},
$S:z+32}
A.lkl.prototype={
$2(d,e){var x=null,w=this.a.a,v=w.d,u=this.b.b.gby()?A.mQv(this.c,w):C.E
return new E.n9(E.fG(x,v,0,x,x,x,w.c,C.E,v,x,x,x,u,x,x,C.m,0),x,e,x)},
$S:z+26}
A.lko.prototype={
$2(d,e){var x=null
return new B.n(I.ci_,B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,this.a.r,x,x,x,x,x),x)},
$S:102}
A.lkp.prototype={
$3(d,e,f){var x=null,w=f.k(0,C.t),v=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.b2(A5.lt,x,x,x,x,x,x,x,x,x,x,x,x,x),t=B.aU(f.e3(AB.xp),y.cD)
if(w)t.E(0,C.Y)
return E.PL(!1,u,!1,v,t,w?W.eh(x,x,new B.aH(this.a.a.z,y.x),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,X.aQ,x,x):x,x)},
$S:z+27}
A.lkm.prototype={
$1(d){var x=null
return new B.n(Ao.aW,B.d(new D.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,this.b.f,x,x,x,x,x),x)},
$S:27}
A.lkh.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u==null,s=w.b,r=s.a
if(t){u=r.c.b.b
r=w.c
r=r==null?C.ac:d.e3(r.a)
x=new D.e(u).or(r)}else x=new D.e(r.c.b.b).aZ(u.a[2])
u=s.a
u=t?new D.e(u.c.b.b).p6(x):new D.e(u.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt")+", "+x
t=t?C.U:s.c.q(y.I).w
return B.J(v,v,v,Z.cL(C.F,B.d(x,L.ju,v,v,v,v,v,v,v,v,w.d.a.wZ(w.e,Ad.a4,48,1),v,t,v,v,v),A_.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)},
$S:94}
A.lkg.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lki.prototype={
$4$primary(d,e,f,g){var x=null,w=this.b,v=w.d
return A.nnD(this.a,d,e,f,new B.t(new B.E(0,1/0,48+v.b*v.c-2*w.e,1/0),B.Q(new B.n(C.ho,new B.aJ(new A.lkj(e,this.c),x),x),x,x),x),g)},
$S:1478}
A.lkj.prototype={
$1(d){var x=null,w=d.q(y.D)
if(w==null)w=C.bn
return B.d(this.a,x,x,x,x,x,x,x,x,x,this.b.e.u(w.w.b),C.a1,x,x,x,x)},
$S:38}
A.lh2.prototype={
$3(d,e,f){var x,w,v,u,t,s,r=this,q=null,p=e.k(0,C.H),o=e.k(0,C.t),n=e.k(0,C.S),m=r.a&&!o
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
return new E.n9(E.fG(q,t,q,q,q,q,x,C.E,u,q,q,q,w,q,q,C.m,s),q,r.d,q)},
$S:z+28}
A.llh.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.llj.prototype={
$4(d,e,f,g){var x=null,w=this.a,v=this.b
return A.nnD(w,"stat-"+d,e+", "+f,new A.llk(w,g),new B.n(AN.yJ,B.h(B.a([B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,v.r,x,x,x,x,x),Z.cL(C.F,B.d(f,x,x,x,x,x,x,x,!1,x,v.b,x,x,x,x,x),A_.aB)],y.p),C.k,x,C.cQ,C.j,4,C.c),x),!1)},
$S:z+29}
A.llk.prototype={
$0(){return this.a.bA(this.b)},
$S:0}
A.lli.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=null,a7="Open tasks",a8="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",a9="Offene Aufgaben",b0="Hours this week",b1="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",b2="Stunden diese Woche",b3=b6.b,b4=B.S(b5,C.z)
b4=b4==null?a6:b4.gT()
x=b3/(b4==null?C.w:b4).a1(1)<260
b4=y.p
w=B.a([],b4)
for(v=a5.a,u=y.k,t=G.a_(v,0,u),s=J.P(t.a),t=t.b,r=new G.a0(s,t),q=y.O,p=a5.f,o=p.r,n=a5.e,m=a5.b,l=a5.c,k=a5.d;r.B();){j=r.c
j=j>=0?new B.v(t+j,s.gF()):B.M(B.X())
i=j.a
h=j.b
j=m.a.c.b.b
g=new D.e(j).gct()[B.b7(h)-1]
f=j===F.ao?"\u060c ":" \xb7 "
j=new D.e(j).aZ(l[i])
e=l[i]
d=e===0
e=d?a6:e/k
a0=""+i
d=d?n.C(0.4):n
a1=l[i]===0?2:a6
a2=m.a
if(x){a2=a2.c.b.b
a2=(a2===F.ao?F.ci[B.b7(h)-1]:new D.e(a2).gct()[B.b7(h)-1])[0]}else{a2=a2.c.b.b
a2=a2===F.ao?F.ci[B.b7(h)-1]:new D.e(a2).gct()[B.b7(h)-1]}w.push(new H.bo(1,C.a8,new E.bqO(g+f+j,B.h(B.a([new H.bo(1,C.a8,new B.a7(Ae.bh,a6,a6,new AM.uy(0.72,e,C.J,new B.az(d,!0,new B.u(a6,a1,a6,a6),new G.aw("today-day-slot-"+a0,q)),a6),a6),a6),new B.db(C.J,a6,a6,new B.N(a2,a6,o.u(n),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,new G.aw("today-day-label-"+a0,q)),a6)],b4),C.k,a6,C.b,C.j,4,C.c),a6),a6))}a3=H.B(w,C.h,a6,C.b,C.j,0,a6,a6)
w=B.a([new D.e(m.a.c.b.b).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")],y.s)
for(v=G.a_(v,0,u),u=J.P(v.a),v=v.b,t=new G.a0(u,v);t.B();){s=t.c
s=s>=0?new B.v(v+s,u.gF()):B.M(B.X())
r=m.a.c.b.b
w.push(new D.e(r).gct()[B.b7(s.b)-1]+" "+new D.e(r).aZ(l[s.a]))}w=C.d.aE(w,", ")
a4=B.J(a6,a6,a6,E.bqg(new G.a6(new A.llg(k,m,p,a3),a6),a6,L.iS,!1,a6,AO.avC,a6),!1,a6,a6,a6,a6,a6,!0,a6,!1,a6,a6,a6,a6,a6,a6,a6,!0,a6,a6,a6,a6,a6,w,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6)
w=B.a([],b4)
v=B.S(b5,C.z)
v=v==null?a6:v.gT()
v=(v==null?C.w:v).a1(1)
u=a5.r
t=a5.w
s=m.a
if(b3/v<210){b3=s.c
v=b3.b.b
b3=u.$4("tasks",new D.e(v).j(a7,a8,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",a9),new D.e(v).dI(b3.gj9().length),F.dd)
m=m.a.c
v=m.b.b
w.push(B.h(B.a([b3,u.$4("hours",new D.e(v).j(b0,b1,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",b2),new D.e(v).aZ(m.jd(t)),F.fm)],b4),C.k,a6,C.b,C.j,8,C.c))}else{b3=s.c
b4=b3.b.b
b3=u.$4("tasks",new D.e(b4).j(a7,a8,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",a9),new D.e(b4).dI(b3.gj9().length),F.dd)
m=m.a.c
b4=m.b.b
w.push(new A.bdj(b3,u.$4("hours",new D.e(b4).j(b0,b1,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",b2),new D.e(b4).aZ(m.jd(t)),F.fm),8,a6))}if(b6.d<1/0)w.push(H.R(a4,1))
else w.push(a4)
return B.h(w,C.k,a6,C.b,C.j,14,C.c)},
$S:16}
A.llg.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=u.a
if(v===0)v=new D.e(t.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst")
else{t=t.c.b.b
v=new D.e(t).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden").toUpperCase()+"\xa0\xb7\xa0"+new D.e(t).aZ(0)+"\u2060\u2013\u2060"+new D.e(u.a.c.b.b).aZ(v)}v=B.a([B.d(v,w,w,w,w,w,w,w,w,w,x.c.r,w,w,w,w,w)],y.p)
if(e.d<1/0)v.push(H.R(x.d,1))
else{u=B.S(d,C.z)
u=u==null?w:u.gT()
v.push(new B.u(w,62+(u==null?C.w:u).a1(24),x.d,w))}return B.h(v,C.k,w,C.b,C.j,4,C.c)},
$S:16}
A.kv9.prototype={
$1(d){return new E.a11(d,null)},
$S:z+31}
A.kv4.prototype={
$1(d){var x=this,w=null,v=B.d(x.a,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return E.mGw(B.a([E.bqp(!1,!1,B.d(x.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),new A.kv2(d)),E.bqp(!0,x.e,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),new A.kv3(d))],y.p),w,v)},
$S:z+4}
A.kv2.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.kv3.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.kv8.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.mGw(B.a([E.bqp(!1,!1,B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kv5(d)),E.bqp(!1,!0,B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kv6(d)),E.bqp(!0,!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kv7(d))],y.p),u,v)},
$S:z+4}
A.kv5.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.kv6.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.kv7.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.kvc.prototype={
$1(d){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new D.e(p).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),n=new D.e(p).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
p=new D.e(p).j("No matching commands","\u0644\u0627 \u062a\u0648\u062c\u062f \u0623\u0648\u0627\u0645\u0631 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30b3\u30de\u30f3\u30c9\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Befehle")
x=B.a([],y.E)
for(w=0;w<4;++w){v=F.bK[w]
u=new D.e(q.a.c.b.b)
t=v.a
x.push(new E.F8([u.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),u.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),u.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),u.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],new A.kva(q,v),new B.c1(A1.Tg[t],r,r,r,r,r,r,r,r,r,r,r,r,r),r))}u=new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
t=B.b2(AJ.qO,r,r,r,r,r,r,r,r,r,r,r,r,r)
x.push(new E.F8(u,A.nnq(q),t,r))
x.push(new E.F8(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.gis(),B.b2(Aw.ok,r,r,r,r,r,r,r,r,r,r,r,r,r),r))
u=q.a.c
if(u.as!=null){u=new D.e(u.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
t=q.c
t.toString
s=A2.eC()
x.push(new E.F8(u,q.gij(),r,Am.io(t,new B.cF(C.cX,!A2.eC(),!1,!1,s,C.aO),!0)))}return B.J(r,r,r,new B.t(I.b8F,E.mZU(!0,x,p,n,new A.kvb(d),r),r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,o,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r)},
$S:322}
A.kvb.prototype={
$1(d){B.aC(this.a,!1).aQ(d)
return null},
$S:z+33}
A.kva.prototype={
$0(){return this.a.bA(this.b)},
$S:0}
A.kv1.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=this.a,m=n.a.c
if(!m.f){m=m.b.b
x=B.d(new D.e(m).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
return A.aUU(E.adS(B.a([E.M2(!1,B.d(new D.e(m).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,o,new A.kuZ(n))],y.p),o,o,N.bdE,x),o,o)}m=B.a([],y.cF)
for(x=G.a_(B.a([new B.v(n.w,M.aF),new B.v(n.x,M.br),new B.v(n.y,M.br),new B.v(n.z,M.aF)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.X())
t=u.a
s=u.b
u=n.a.c.b.b
m.push(new E.a12(s.a,new D.e(u).gkn()[t].a,new D.e(u).gkn()[t].b,s.b))}x=n.a.c
w=x.CW
v=B.a([],y.v)
for(r=0;r<4;++r){u=F.bK[r].a
q=A1.Tg[u]
p=new D.e(n.a.c.b.b)
v.push(new E.VT(new B.c1(q,o,o,o,o,o,o,o,o,o,o,o,o,o),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)))}u=n.a.c
q=u.as
u=u.r.a
switch(u){case 0:p=A.o9x(n)
break
case 1:p=A.o5S(n)
break
case 2:p=A.o7H(n)
break
case 3:p=A.o7C(n)
break
default:p=o}return E.n_i(new A.cnN(p,q==null,v,u,new A.kv_(n),new G.a6(new A.kv0(),o),o),x.gpS(),w,m)},
$S:142}
A.kuZ.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fg(F.bk)
return null},
$S:0}
A.kv0.prototype={
$2(d,e){var x,w=null,v=e.b<100,u=v?C.J:C.F
v=v?"S":"Stint"
x=E.cc(d)
return new B.n(C.bH,new B.a7(u,w,w,B.J(w,w,w,B.d(v,w,w,w,w,w,w,w,w,w,(x==null?$.c8():x).b.c,w,w,w,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),w),w)},
$S:160}
A.kv_.prototype={
$1(d){return this.a.bA(F.bK[d])},
$S:2}
A.kvd.prototype={
$3(d,e,f){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(d*60))},
$S:z+34}
A.i1S.prototype={
$2(d,e){var x,w,v,u,t=null
if(A.nia(d,e.b)){x=this.a
return H.B(B.a([H.R(x.d,1),H.R(x.e,1)],y.p),C.v,t,C.b,C.j,32,t,t)}x=this.a
w=y.p
v=x.e
u=x.d
return B.h(x.c?B.a([v,u],w):B.a([u,v],w),C.k,t,C.b,C.j,24,C.c)},
$S:47}
A.hsL.prototype={
$2(d,e){var x,w,v,u,t,s=null,r=this.a,q=r.gvY(),p=q.b
if(p.c)x=R.hK
else x=r.f?V.o_:R.xd
w=new A.hsX(r,p)
v=w.$1(C.ad)
u=w.$1(C.I)
t=s
switch(p.a.a){case 0:break
case 1:t=C.ad
break
case 2:t=C.I
break}return E.mZP(t,new A.hsp(r,p),u,!1,new A.cbi(q,x,new A.hsq(r,p),r.e),new B.lI(p.b.b,s,s),I.dNt,s,L.ib,v,"Stint")},
$S:z+35}
A.hsX.prototype={
$1(d){var x=this.b,w=E.nCl(x.r,x.f,d)
if(x.c)return w.lB(R.hK)
if(this.a.f)return w.lB(V.o_)
return w},
$S:z+36}
A.hsq.prototype={
$1(d){var x=this.b
new A.hsi(this.a,x,d).$0()
x.W()
return null},
$S:z+37}
A.hsi.prototype={
$0(){var x=this.c
this.b.c=x.i(0,R.hK)
this.a.f=x.i(0,V.o_)},
$S:0}
A.hsp.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.b,o=B.a2(d,q,y.w).w,n=p.d
if(n==null){n=B.S(d,C.z)
n=n==null?q:n.gT()
if(n==null)n=C.w}else n=new B.c4(n)
n=o.oX(!0,n)
o=y.C
x=y.aI
w=B.ay(o,x)
for(v=[!1,!0],u=this.a,t=0;t<2;++t){s=v[t]
r=!s
w.D(0,B.bX([new B.cF(C.f9,r,!1,!1,s,C.aO),new A.hs5(u),new B.cF(C.cX,r,!1,!1,s,C.aO),new A.hs6(u)],o,x))}return new O.ho(p,B.hm(new Au.hv(w,e,q),n),q)},
$S:z+25}
A.hs5.prototype={
$0(){var x=this.a.e.gba()
return x==null?null:x.ic()},
$S:0}
A.hs6.prototype={
$0(){var x=this.a.e.gba()
return x==null?null:x.hz()},
$S:0}
A.i9B.prototype={
$1(d){return d.ghQ()===this.a.ghQ()},
$S:390};(function installTearOffs(){var x=a._instance_0u
x(A.bV_.prototype,"git","cf",3)
var w
x(w=A.bkU.prototype,"gij","hz",30)
x(w,"gis","eo",3)
x(w,"glc","ic",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.j,[A.cmW,A.cnN,A.dly,A.cd9,A.bdj,A.bdZ])
x(B.da,[A.ery,A.ink,A.inm,A.ipz,A.ipA,A.ipC,A.inQ,A.inR,A.ipD,A.ipE,A.ipF,A.ipG,A.ipH,A.ipI,A.l9D,A.l9A,A.l9y,A.l9z,A.jWe,A.kZ2,A.kZ1,A.kYA,A.kXR,A.kXQ,A.kXO,A.kXP,A.kWY,A.kWM,A.kWD,A.kV6,A.kV5,A.kV4,A.kV2,A.kOo,A.kU1,A.kU8,A.kOn,A.kOc,A.kNL,A.kRY,A.kRA,A.kRB,A.kRC,A.kRD,A.kRe,A.lNa,A.le1,A.lcK,A.lcE,A.lcD,A.lcT,A.ldG,A.ldH,A.ldI,A.ldL,A.ivC,A.ivD,A.ivF,A.lnL,A.low,A.lgX,A.lkf,A.lks,A.lkq,A.lkp,A.lkm,A.lkh,A.lki,A.lkj,A.lh2,A.llj,A.kv9,A.kv4,A.kv8,A.kvc,A.kvb,A.kv_,A.kvd,A.hsX,A.hsq,A.i9B])
x(B.k,[A.bUJ,A.bVc,A.cbi,A.bM1])
x(B.l,[A.bV_,A.dmV,A.bkU,A.d1b])
x(B.dW,[A.imO,A.imP,A.is1,A.irG,A.ipK,A.ipJ,A.l9C,A.kYm,A.kY9,A.kXN,A.kRR,A.le4,A.lcM,A.ldK,A.iw4,A.lo9,A.lnO,A.lkn,A.lkl,A.lko,A.lkg,A.llh,A.lli,A.llg,A.kv1,A.kv0,A.i1S,A.hsL,A.hsp])
x(B.dS,[A.l9E,A.l9x,A.l9B,A.kWQ,A.kWE,A.kWF,A.kWG,A.kWH,A.kWI,A.kSF,A.kU5,A.kU6,A.kU4,A.kU7,A.kTO,A.kTD,A.kOd,A.kO8,A.kOe,A.kOf,A.kTk,A.kSr,A.kRS,A.kRi,A.kRh,A.kRg,A.kRf,A.kRF,A.kRG,A.leb,A.lcL,A.lcN,A.ld5,A.lcS,A.ldF,A.ldn,A.ldm,A.ldl,A.ldk,A.iv5,A.iv3,A.iv2,A.ivG,A.lp7,A.lnM,A.lnN,A.lgY,A.lkk,A.lkr,A.llk,A.kv2,A.kv3,A.kv5,A.kv6,A.kv7,A.kva,A.kuZ,A.hsi,A.hs5,A.hs6])
w(A.dgG,B.ee)
w(A.e31,E.PK)})()
B.ct(b.typeUniverse,JSON.parse('{"cmW":{"j":[],"b":[]},"cnN":{"j":[],"b":[]},"bUJ":{"k":[],"b":[]},"bVc":{"k":[],"b":[]},"cbi":{"k":[],"b":[]},"bkU":{"l":["cbi"]},"bM1":{"k":[],"b":[]},"bV_":{"l":["bUJ"]},"dly":{"j":[],"b":[]},"cd9":{"j":[],"b":[]},"dmV":{"l":["bVc"]},"bdj":{"j":[],"b":[]},"bdZ":{"j":[],"b":[]},"d1b":{"l":["bM1"]},"dgG":{"ee":["PK"],"ee.T":"PK"},"e31":{"PK":[]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eQ"),g:x("F8"),F:x("Jo<eQ>"),X:x("Jo<ep>"),u:x("qa<qQ>"),Y:x("qa<eg>"),t:x("qa<m>"),e:x("qa<em>"),m:x("qa<en>"),J:x("qa<r>"),P:x("PO<m>"),j:x("Mb"),k:x("aW"),D:x("iY"),I:x("e5"),o:x("o<Jn>"),E:x("o<F8>"),v:x("o<VT>"),Q:x("o<M3>"),V:x("o<Cf>"),c:x("o<Jo<eQ>>"),G:x("o<Jo<ep>>"),Z:x("o<qa<qQ>>"),a:x("o<qa<eg>>"),M:x("o<qa<m>>"),n:x("o<qa<em>>"),f:x("o<qa<en>>"),aZ:x("o<qa<r>>"),bO:x("o<Ch>"),d:x("o<PO<m>>"),cR:x("o<PP>"),_:x("o<M8>"),cF:x("o<a12>"),bJ:x("o<aW>"),b8:x("o<bW>"),T:x("o<dT>"),U:x("o<+(dO<l<k>>,jv)>"),q:x("o<+destructive,glyph,name,run(y,i,m,~())>"),s:x("o<m>"),aY:x("o<fn>"),p:x("o<b>"),cw:x("o<r>"),L:x("o<b9?>"),r:x("ak<fk>"),z:x("ak<l<k>>"),K:x("ak<bkU>"),c_:x("b5<m,m>"),w:x("eS"),W:x("ep"),by:x("qQ"),b:x("+(dO<l<k>>,jv)"),b0:x("+at,kind,minutes,person,subject(aW,p6,x,m,+(m,m,m,m))"),a5:x("+date,end,id,note,project,start(aW,x,m,+(m,m,m,m),m,x)"),C:x("fY"),aa:x("eg"),N:x("m"),ak:x("hE<PK>"),bA:x("pj"),B:x("em"),A:x("en"),aF:x("lO<m>"),O:x("aw<m>"),l:x("b"),cD:x("V"),x:x("aH<f?>"),aP:x("aH<aD?>"),R:x("aR1"),y:x("y"),i:x("r"),S:x("x"),cM:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){var x=a.makeConstList
I.b8F=new B.E(0,560,0,460)
I.bdw=new E.a0Y(null,54,null)
I.a1B=new E.a0Y(null,64,null)
I.dKK=x([I.bdw,I.a1B,I.a1B,I.a1B],y.p)
I.c7r=new B.cy(C.x,C.b,C.j,C.k,null,C.c,null,12,I.dKK,null)
I.ci_=new B.K(12,16,12,4)
I.dxO=new B.c1(A1.aAa,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.bfu=new A.dgG()
I.dNt=x([I.bfu],B.L("o<ee<@>>"))
I.f8s=new B.aH(AA.cg,B.L("aH<fQ?>"))
I.emD=new W.b9(null,null,null,null,null,null,null,null,null,I.f8s,null,null,null,null,null,null,null,null,null,null,null,null,null,X.aQ)
I.f6w=new G.aw("task-column",y.O)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"oKO","nHx",()=>{var w,v,u,t,s=B.a([],B.L("o<oD>"))
for(w=$.mYG(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wy(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["0lP/8N90Z4K5MnXKawJpHTlnZno="]=a.current})($__dart_deferred_initializers__);