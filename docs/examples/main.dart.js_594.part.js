((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ad,S,G,Y,Ae,Af,Ag,Z,T,Ah,Ai,Aj,D,O,Ak,Al,L,A2,Am,An,A3,F,Ao,Ap,A_,Q,A4,Aq,U,Ar,As,At,A5,P,Au,A6,A7,Av,Aw,Ax,Ay,Az,A8,AA,AB,A9,Aa,AC,AD,M,H,K,AE,AF,AG,AH,AI,AJ,A={
eDe(d,e,f){return new A.cui(d,f,e,null)},
cui:function cui(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
eDf:function eDf(d){this.a=d},
cv9:function cv9(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.r=f
_.w=g
_.x=h
_.y=i
_.a=j},
nPr(d){var x,w,v,u,t,s=null,r=Q.wf(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aY(q)
w=new D.e(d.a.c.b.b).mK(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aY(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=M.dS
break A}t=M.eS
break A}r=A.n8v(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aY(o)
u=new D.e(d.a.c.b.b).mK(o)
return B.a([r,A.n8v(s,s,new D.e(d.a.c.b.b).q0(n),w,s,x,u)],y.cR)},
oxZ(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pk(x.gpB(),t)
x=A.n8v(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nP6(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wd(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glb()
s=Q.we(s)
return B.h(B.a([E.cvd(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),new E.bvd(t.c,t.a,t.b,p,0,60,r,s,x)],y.p),C.k,x,C.b,C.j,12,C.c)},
nOO(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.cg(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.cb():m).b.f,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.cg(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.cb():m).b.f,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wb(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bvm(n,m,new A.kgF(d),new D.e(x.b.b).glb(),Q.wc(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.cvd(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),p],q),C.k,w,C.b,C.j,12,C.c)},
oBi(d){var x=null
return AF.vH(B.J(x,x,x,B.tT(C.m,x,d.e,C.dZ,B.uL(),new A.lmH(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lmI(d),y.H)},
nR3(a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g=a0.a.c.gjo(),f=a0.a.c,e=f.c,d=J.hf(f.z.a[3])&&e.gng()
f=a0.a.c
x=a0.ayx(new D.e(f.b.b).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),!0)
w=a0.a.c.b.b
v=new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
u=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
u=E.nsQ(new D.e(w).j("Clear","\u0645\u0633\u062d","\u30af\u30ea\u30a2","Leeren"),a0.f,v,h,new A.lk6(a0),u)
v=A.oAG(a0)
w=e.giZ()
t=a0.a
if(w===0)w=new D.e(t.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{w=t.c.b.b
w=new D.e(w).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(w).dL(e.giZ())+")"}v=E.kK(B.d(w,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,v)
w=a0.a.c
t=w.e
w=w.b.b
s=y.p
w=B.a([u,H.bd(K.L,B.a([v,E.kK(B.d(t?new D.e(w).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(w).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,new A.lk8(a0))],s),K.av,C.w,K.L,8,12,h)],s)
v=a0.a.c
if(v.e){u=y.N
v=new D.e(v.b.b).or(T.fI(v.d,u).a.a)
t=a0.c
t.toString
t=E.cg(t)
v=B.J(h,h,h,B.d(v,h,h,h,h,h,h,h,h,h,(t==null?$.cb():t).b.e,h,h,h,h,h),!1,h,h,h,h,h,!1,h,!1,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,!0,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,C.o,h)
t=a0.a.c
r=t.b.b
t=E.eDy(B.d(new D.e(r).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,t.goq())
r=new D.e(r).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
q=B.a([],y.o)
for(p=A.nQz(a0,T.fI(a0.a.c.d,u)),o=y.aF,n=0;n<3;++n){m=p[n].a
l=m[1]
k=m[2]
j=a0.a.c
i=B.mz(u)
i.D(0,j.d)
m=new T.lD(i,o).gag(0)===0?h:m[3]
q.push(new E.Kf(m,h,new B.c4(l,h,h,h,h,h,h,h,h,h,h,h,h,h),k,h))}w.push(H.bd(K.L,B.a([v,t,E.n8l(q,r)],s),K.ax,C.w,K.L,12,12,h))}if(e.giZ()>0){v=B.a([],s)
u=e.a
if(u!==L.fn)v.push(A.niD(a0,new D.e(a0.a.c.b.b).tq(u),new A.lk9(a0)))
for(u=e.d,u=u.gaN(u);u.B();){t=u.gF()
v.push(A.niD(a0,a0.a.c.c7(t),new A.lka(a0,t)))}for(u=e.e,u=u.gaN(u);u.B();){t=u.gF()
v.push(A.niD(a0,a0.a.c.cZ(t),new A.lkb(a0,t)))}w.push(Aa.hX(v,K.av,C.w,8,8))}w.push(a0.aDE(new A.lkc(g,d,a0)))
return E.nsL(A.aYD(B.h(w,C.k,I.fiY,C.b,C.j,12,C.c),h,x),f.gdV())},
niD(d,e,f){var x=null,w=B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.nsw(B.b6(S.es,x,x,x,x,x,x,x,x,x,x,x,x,x),w,new A.lbc(f),!0)},
oAK(d){return new A.lfH(d)},
nQR(d){var x
d.f.fJ(K.dr)
x=d.a.c
new A.lh9().$1(x.c)
x.W()},
oAW(d,e){var x,w,v,u=null,t=e.a,s=y.N,r=B.cu([t],s),q=d.a.c,p=e.b,o=B.d(D.aW(p,q.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=q.c7(e.d)
x=d.a.c.b.b
w=x===F.ao?"\u060c ":" \xb7 "
x=B.d(q+w+new D.e(x).hK(e.f),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=d.a.c
if(q.e)q=T.fI(q.d,s).a.k(0,t)
else{q=q.as
q=(q==null?u:q.b.a)===t}v=E.CQ(u,new A.lhm(d,e),q,!1,u,x,o,u,u)
o=d.c
o.toString
o=E.cg(o)
q=o==null?$.cb():o
o=d.a.c
if(o.e)o=v
else{o=o.b.b
x=y._
x=new E.bvt(v,B.a([new E.Na(B.d(e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.lhn(d,r,e),B.b6(S.cW,u,u,u,u,u,u,u,u,u,u,u,u,u),!1)],x),B.a([new E.Na(B.d(new D.e(d.a.c.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.lho(d,r),B.b6(A9.nk,u,u,u,u,u,u,u,u,u,u,u,u,u),!0)],x),new G.ay(t,y.O))
o=x}o=B.a([H.R(o,1)],y.p)
x=d.a.c
if(x.e){t=T.fI(x.d,s).a.k(0,t)
o.push(new B.n(C.bG,E.n8n(new A.lhp(d,e),D.aW(p,d.a.c.b.b),t),u))}else{s=x.b.b
p=new D.e(s).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
o.push(A.oA_(d,r,p+(s===F.ao?"\u060c ":" \xb7 ")+t))}return new B.aA(q.a.c,!0,H.D(o,C.h,u,C.b,C.j,0,u,u),u)},
bq8(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bq8=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cI(),$async$bq8)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bq8,w)},
nQF(d,e){return A.bq8(d,e,new A.lgV(d,e))},
nQz(d,e){var x,w,v,u=e.gf8(e)&&J.n8(d.a.c.z.a[3],new A.lb_(e)).cK(0,new A.lb0()),t=d.a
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
return B.a([new B.bnk([!1,S.cW,x,new A.lb1(d,e,u)]),new B.bnk([!1,AS.v5,new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.lb2(d,e)]),new B.bnk([!0,A9.nk,new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.lb3(d,e)])],y.q)},
ejC(d,e){var x=0,w=B.ar(y.H),v,u,t,s,r,q,p
var $async$ejC=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:p=d.c
p.toString
v=d.a.c.b.b
u=new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
v=new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen")
t=B.a([],y.d)
for(s=y.P,r=0;r<3;++r){q=F.bh[r]
t.push(new E.QX(new B.N(D.aW(q.b,d.a.c.b.b),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),q.a,s))}x=2
return B.ae(E.o5t(t,v,p,u,y.N),$async$ejC)
case 2:q=g
x=q!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bq8(d,e,new A.lgy(d,e,q)),$async$ejC)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ejC,w)},
oA_(d,e,f){var x,w,v,u,t,s,r=null,q=B.a([],y.V)
for(x=A.nQz(d,e),w=0;w<3;++w){v=x[w].a
u=v[2]
t=v[1]
s=v[0]
q.push(new E.CR(new B.N(u,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),v[3],new B.c4(t,r,r,r,r,r,r,r,r,r,r,r,r,r),s))}return E.nsD(!0,new A.lat(f),q,f)},
le9(d){return A.oAp(d)},
oAp(d){var x=0,w=B.ar(y.H),v,u,t
var $async$le9=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u={}
t=d.a.c.c
u.a=t.a
u.b=t.d
u.c=t.e
u.d=t.b
v=d.c
v.toString
x=2
return B.ae(A.nla(v,new A.lf5(u,d),y.H),$async$le9)
case 2:return B.ap(null,w)}})
return B.aq($async$le9,w)},
oAG(d){return new A.lfA(d)},
nla(d,e,f){if(B.a2(d,C.aa,y.w).w.a.a<600)return E.n0D(e,d,f)
return E.exL(new A.mcL(e),d,f)},
oDb(d){var x=d.a.c,w=x.w
x=d.a_r(new D.e(x.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"))
return A.aYD(d.aDE(new A.lDA(w,d)),null,x)},
nRF(d){var x=null,w=d.a.c.b.b,v=w===F.ao,u=E.eET(B.b6(v?A0.mX:Y.nm,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lC9(d),new D.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),t=H.R(new B.n(C.cG,new G.a5(new A.lCa(d),x),x),1)
return H.D(B.a([u,t,E.eET(B.b6(v?Y.nm:A0.mX,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lCb(d),new D.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,0,x,x)},
oCU(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.mp(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gR()
x=(a0==null?C.x:a0).a_(1)>=1.6
if(a2.length===0)return E.afL(C.aD,d,d,N.Ej,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pv(a1,a4)
w=B.a([],y.Q)
for(v=a3.a.c.nl(a1),u=v.length,t=y.p,s=0;s<v.length;v.length===u||(0,B.H)(v),++s){r=v[s]
q=new D.e(a3.a.c.b.b).nk(r)
p=a3.a.c
p=new D.e(p.b.b).aY(p.hp(a1)[B.b5(r)-1])
o=B.a([],t)
for(n=C.d.gaN(a2),m=new B.mb(n,new A.lC1(r));m.B();){l=n.gF()
k=a3.a.c.b.b
j=l.a
i=D.aW(j[3],k)
k=new D.e(k).fN(j[5])
h=new D.e(a3.a.c.b.b).fN(j[1])
g=a3.a.c
f=g.b.b===F.ao?"\u060c ":" \xb7 "
g=g.c7(j[4])
e=x?"\n"+new D.e(a3.a.c.b.b).aY(j[1]-j[5]):""
j=x?d:new B.N(new D.e(a3.a.c.b.b).aY(j[1]-j[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.E9(new B.N(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(k+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d,j,d,d,!1,d,I.euz,d))}w.push(new E.N5(new B.N(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,r,d))}return E.nss(w,a0,AW.dF,!0,new A.lC2(a3,a1),y.k)},
lCf(d){var x=0,w=B.ar(y.H),v,u
var $async$lCf=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=d.c
u.toString
x=2
return B.ae(A.nla(u,new A.lCh(d),y.y),$async$lCf)
case 2:v=f
u=d.c
if(u!=null&&v===!0)E.n0G(u,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)
return B.ap(null,w)}})
return B.aq($async$lCf,w)},
nRH(d){return new A.lCu(d)},
oD6(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0="Fieldwork Studio",a1="Erscheinungsbild",a2="System",a3="Standard",a4="Weekly target",a5="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a6="Wochenziel",a7=a9.a.c.b,a8=a9.c
a8.toString
x=E.cg(a8)
if(x==null)x=$.cb()
a8=a9.a.c.b.b
w=D.aW(C.d.gai(F.bS).b,a8)
a8=a9.a_r(new D.e(a9.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"))
v=x.a
u=x.b
t=v.ax
s=y.p
v=E.bv0(B.h(B.a([B.d(new D.e(a9.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto").toUpperCase(),d,d,d,d,d,d,d,d,d,u.r.u(t),d,d,d,d,d),B.d(w,d,d,d,d,d,d,d,d,d,u.b.u(t),d,d,d,d,d),B.d(new D.e(a9.a.c.b.b).j(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),d,d,d,d,d,d,d,d,d,u.d.u(t),d,d,d,d,d)],s),C.v,d,C.b,C.j,6,C.c),v.at,d,!0,d,C.bp,d)
t=a9.a.c.b.b
u=B.d(new D.e(t).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
r=B.d("Stint",d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
u=B.h(B.a([v,E.QT(B.a([E.CQ(d,d,!1,d,d,B.d(new D.e(t).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r,d,d)],s),u,d),new B.a7(C.F,d,d,E.kK(B.d(new D.e(a9.a.c.b.b).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),AH.G5,!0,d,new A.lD3(a9)),d)],s),C.k,d,C.b,C.j,16,C.c)
r=a9.a.c.b.b
t=E.cvd(B.d(new D.e(r).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
v=new D.e(r).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de",a1)
r=new D.e(r).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de",a1)
q=a7.a
p=B.a([],y.c)
for(o=y.F,n=0;n<3;++n){m=L.ix[n]
l=new D.e(a9.a.c.b.b)
p.push(new E.Kh(m,new B.N([l.j(a2,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",a2),l.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),l.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][m.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o))}v=E.aYB(E.n8t(new A.lD4(a7),p,r,q,y.h),!0,d,d,v,!1)
r=a9.a.c.b.b
q=new D.e(r).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
p=a7.d
if(p==null)p=0
o=y.J
r=B.a([new E.qr(0,B.d(new D.e(r).j(a2,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",a2),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o)],y.aZ)
l=y.i
k=B.cu([1,1.5,2],l)
j=a7.d
if(j!=null)k.E(0,j)
k=B.aL(k,k.$ti.c)
C.d.nx(k)
j=k.length
n=0
for(;n<k.length;k.length===j||(0,B.H)(k),++n){i=k[n]
h=new D.e(a9.a.c.b.b)
g=h.dL(C.i.a3(i*100))
f=g+"%"
r.push(new E.qr(i,new B.N(h.j(f,g+"\u066a",f,g+"\xa0%"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o))}r=E.aYF(d,r,q,new A.lD5(a7),p,l)
q=new D.e(a9.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
p=a7.b
o=B.a([],y.a)
for(l=y.Y,n=0;n<4;++n){e=F.i9[n]
o.push(new E.qr(e,new B.N(e.c,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),l))}q=E.aYF(d,o,q,new A.lD6(a7),p,y.aa)
p=a9.a
o=p.c.b.b
l=new D.e(o).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte")
p=p.d
k=y.u
k=B.a([new E.qr(R.xC,B.d(new D.e(o).j(a3,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a3),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k),new E.qr(V.o7,B.d(new D.e(o).j("Comfortable","\u0645\u0631\u064a\u062d\u0629","\u3086\u3063\u305f\u308a","Komfortabel"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k),new E.qr(R.i_,B.d(new D.e(o).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k)],y.Z)
o=a9.a
p=E.aYF(d,k,l,o.e,p,y.by)
o=o.c.b.b
l=new D.e(o).j(a4,a5,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a6)
k=a7.e
return A.aYD(new A.bip(!0,u,B.h(B.a([t,v,r,q,p,E.aYB(E.nsN(new A.lD8(a9),5,60,5,new A.lD9(a7),new D.e(o).j(a4,a5,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a6),k/60),!0,d,d,l,!1)],s),C.k,d,C.b,C.j,16,C.c),d),d,a8)},
niO(d,e){var x=e.a===C.I?0.17:0.05
x=B.z(e.r,e.w,x)
x.toString
return x},
oF6(d){var x,w=d.c
w.toString
x=E.cg(w)
if(x==null)x=$.cb()
w=d.crh(new D.e(d.a.c.b.b).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),!0)
return A.aYD(d.aDE(new A.lOO(d,x)),null,w)},
oE0(d,e){var x,w,v,u,t,s,r,q=null,p="Running timer",o="\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644",n="Timer l\xe4uft",m=d.c
m.toString
x=E.cg(m)
if(x==null)x=$.cb()
m=d.a.c
w=D.aW(e.b,m.b.b)
v=m.c7(e.d)
m=d.a.c.z.a[4]
m=m==null?q:m.b
u=e.a
t=m===u
m=d.c
m.toString
m=B.S(m,C.z)
m=m==null?q:m.gR()
s=(m==null?C.x:m).a_(1)>=1.6
if(t){if(s)m=1/0
else{m=d.c
m.toString
m=B.a2(m,C.aa,y.w).w.a.a/3}r=new B.t(new B.C(0,m,0,1/0),A_.cK(C.K,E.n8x(B.d(new D.e(d.a.c.b.b).j(p,o,"\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d",n),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),N.bgU),Z.aB),Au.kR)}else r=q
m=B.a([w,v],y.s)
if(t)m.push(new D.e(d.a.c.b.b).j(p,o,"\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d",n))
return P.bC(q,!1,new A.lGm(e,w,s,r,v,x.a,d),e.y,q,!0,q,!0,q,q,!1,new G.ay("plan-"+u,y.O),!0,C.r,!1,q,q,q,new A.lGn(d,e),q,M.em,!1,q,C.d.aD(m,", "),q,q,q,q)},
oEw(a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1="action-first",a2=a3.c
a2.toString
x=E.cg(a2)
if(x==null)x=$.cb()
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
o=o[3]==="maya"&&o[1]===F.ld}n=o?p:a0
o=a3.a.c.gj7()
m=B.aN(o).l("aV<1>")
l=B.aL(new B.aV(o,new A.lJR(v),m),m.l("b7.E"))
o=a3.a
if(t){m=o.c
k=new D.e(m.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln")}else{m=o.c
k=new D.e(m.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")}j=new A.lJW(a3,k,l,x,w)
i=new A.lJT(n,a3,v,w,r)
h=B.b8(new E.ny(E.fT(a0,r,a0,a0,a0,a0,t?r:q,C.E,r,a0,a0,a0,C.E,a0,a0,C.n,0),a0,a0,As.nz),12,a0)
m=m.b
if(t){o.toString
o=new D.e(m.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")}else{o.toString
o=new D.e(m.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")}m=y.p
g=H.D(B.a([h,H.R(B.d(o.toUpperCase(),At.m9,a0,a0,a0,a0,a0,a0,a0,a0,w.r.u(r),a0,a0,a0,a0,a0),1)],m),C.h,a0,C.b,C.j,8,a0,a0)
o=a3.a
if(a2)f=i.$1(o.c.a.e.$0())
else{a2=o.c.jv(C.eJ)
f=O.ll(new A.lJS(i),a3.a.c.a.e.$0(),a2,y.k)}a2=new A.lJU(a3,x,w)
o=t?"action-last":a1
e=a2.$4$primary(o,k,l.length===0?a0:j,s)
o=a3.a.c
d=a2.$4$primary(a1,new D.e(o.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),o.gou(),!0)
if(t){a2=a3.a.c.b.b
a2=D.aW(u.b,a2)}else{a2=a3.a
if(n==null)a2=new D.e(a2.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
else{a2=a2.c.b.b
a2=D.aW(n.a[4],a2)}}a2=B.a([g,f,B.d(a2,L.jh,a0,a0,a0,a0,a0,a0,a0,a0,w.c.u(r),a0,a0,a0,a0,a0)],m)
if(t){o=a3.a.c.c7(u.d)
o=B.jG(o," ","\xa0")
j=a3.a.c.b.b
i=j===F.ao?"\u060c ":" \xb7 "
a2.push(B.d(o+i+new D.e(j).os(v.a),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))}else if(n!=null){o=a3.a.c
j=o.b.b
i=new D.e(j).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt")
j=j===F.ao?"\u060c ":" \xb7 "
a2.push(B.d(i+j+o.cZ(n.a[3]),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))}if(s&&l.length===0)a2.push(B.d(new D.e(a3.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))
a2=B.a([A.nRW(a3,"timer-well",E.bv0(B.h(a2,C.k,a0,C.b,C.j,6,C.c),q,a0,!0,a0,a0,a0))],m)
if(s)a2.push(e)
else a2.push(Aq.tr(d,a0,a0,a0,e,8))
return B.h(a2,C.k,L.iN,C.cU,C.j,16,C.c)},
nRW(d,e,f){var x,w=d.c
w.toString
w=E.cg(w)
x=(w==null?$.cb():w).w.a
return new B.n(new B.af(0,0,x.a,x.b),f,new G.ay("today-"+e,y.O))},
nRU(d,e,f,g,h,i){var x,w=null,v=d.c
v.toString
v=E.cg(v)
x=(v==null?$.cb():v).a
return A.nRW(d,e,P.bC(w,!1,new A.lGs(i,x,A.niO(d,x),h),w,w,!0,w,!0,w,w,!1,w,!0,C.r,!1,w,w,w,g,w,M.ad,!1,w,f,w,w,w,w))},
oEL(d,e){var x,w,v,u,t,s=d.c
s.toString
x=E.cg(s)
if(x==null)x=$.cb()
w=x.b
v=d.a.c.hp(e)
u=C.d.bT(v,new A.lKW())
s=B.a([],y.bJ)
for(t=0;t<7;++t)s.push(B.U(B.an(e),B.aw(e),B.aG(e)+t,0,0,0,0))
return new G.a5(new A.lKX(s,d,v,u,x.a.d,w,new A.lKY(d,w),e),null)},
nMh(d,e){var x=B.S(d,C.z)
x=x==null?null:x.gR()
return e>=780*C.i.G((x==null?C.x:x).a_(1),1,1.4)},
mZF(d){var x=0,w=B.ar(y.l),v
var $async$mZF=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o_H(),$async$mZF)
case 3:v=new A.bRn(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mZF,w)},
c_Y:function c_Y(d,e,f){this.c=d
this.d=e
this.a=f},
c0f:function c0f(){var _=this
_.e=_.d=$
_.c=_.a=null},
iFh:function iFh(d){this.a=d},
iFi:function iFi(d){this.a=d},
iFR:function iFR(d){this.a=d},
iFS:function iFS(d){this.a=d},
iKP:function iKP(d,e){this.a=d
this.b=e},
iKs:function iKs(d,e,f){this.a=d
this.b=e
this.c=f},
iIy:function iIy(d){this.a=d},
iIn:function iIn(d){this.a=d},
iIo:function iIo(d,e){this.a=d
this.b=e},
iIp:function iIp(d,e){this.a=d
this.b=e},
iIx:function iIx(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iGp:function iGp(d,e){this.a=d
this.b=e},
iGq:function iGq(d,e){this.a=d
this.b=e},
iIq:function iIq(d,e){this.a=d
this.b=e},
iIr:function iIr(d,e){this.a=d
this.b=e},
iIs:function iIs(d,e){this.a=d
this.b=e},
iIt:function iIt(d,e){this.a=d
this.b=e},
iIu:function iIu(d,e){this.a=d
this.b=e},
iIv:function iIv(d,e){this.a=d
this.b=e},
dud:function dud(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ckf:function ckf(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
lyW:function lyW(d,e){this.a=d
this.b=e},
lyV:function lyV(d,e){this.a=d
this.b=e},
lyU:function lyU(d,e){this.a=d
this.b=e},
lyS:function lyS(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lyQ:function lyQ(d){this.a=d},
lyR:function lyR(d,e,f){this.a=d
this.b=e
this.c=f},
lyP:function lyP(d,e,f){this.a=d
this.b=e
this.c=f},
lyT:function lyT(d,e){this.a=d
this.b=e},
kgF:function kgF(d){this.a=d},
lmI:function lmI(d){this.a=d},
lmH:function lmH(d){this.a=d},
lmd:function lmd(d){this.a=d},
llZ:function llZ(d){this.a=d},
llL:function llL(d){this.a=d},
lls:function lls(d){this.a=d},
llr:function llr(d,e){this.a=d
this.b=e},
llp:function llp(){},
lln:function lln(d,e){this.a=d
this.b=e},
llq:function llq(d){this.a=d},
lkk:function lkk(d){this.a=d},
lkl:function lkl(d,e){this.a=d
this.b=e},
lkg:function lkg(d){this.a=d},
lk6:function lk6(d){this.a=d},
lit:function lit(d){this.a=d},
lk8:function lk8(d){this.a=d},
lk9:function lk9(d){this.a=d},
lis:function lis(){},
lka:function lka(d,e){this.a=d
this.b=e},
lir:function lir(d){this.a=d},
lkb:function lkb(d,e){this.a=d
this.b=e},
liq:function liq(d){this.a=d},
lkc:function lkc(d,e,f){this.a=d
this.b=e
this.c=f},
lbc:function lbc(d){this.a=d},
lfH:function lfH(d){this.a=d},
lh9:function lh9(){},
lhm:function lhm(d,e){this.a=d
this.b=e},
lhn:function lhn(d,e,f){this.a=d
this.b=e
this.c=f},
lhl:function lhl(d,e,f){this.a=d
this.b=e
this.c=f},
lho:function lho(d,e){this.a=d
this.b=e},
lhp:function lhp(d,e){this.a=d
this.b=e},
lgV:function lgV(d,e){this.a=d
this.b=e},
lgJ:function lgJ(d,e){this.a=d
this.b=e},
lb_:function lb_(d){this.a=d},
lb0:function lb0(){},
lb1:function lb1(d,e,f){this.a=d
this.b=e
this.c=f},
laS:function laS(d,e,f){this.a=d
this.b=e
this.c=f},
lb2:function lb2(d,e){this.a=d
this.b=e},
lb3:function lb3(d,e){this.a=d
this.b=e},
lgy:function lgy(d,e,f){this.a=d
this.b=e
this.c=f},
lat:function lat(d){this.a=d},
lfA:function lfA(d){this.a=d},
lf5:function lf5(d,e){this.a=d
this.b=e},
lf_:function lf_(d){this.a=d},
leZ:function leZ(d,e){this.a=d
this.b=e},
leI:function leI(d,e){this.a=d
this.b=e},
lep:function lep(d,e){this.a=d
this.b=e},
leJ:function leJ(d,e){this.a=d
this.b=e},
leo:function leo(d,e){this.a=d
this.b=e},
leK:function leK(d,e){this.a=d
this.b=e},
len:function len(d,e){this.a=d
this.b=e},
leL:function leL(d,e){this.a=d
this.b=e},
lem:function lem(d,e){this.a=d
this.b=e},
leN:function leN(d,e,f){this.a=d
this.b=e
this.c=f},
lel:function lel(d){this.a=d},
leO:function leO(d,e){this.a=d
this.b=e},
mcL:function mcL(d){this.a=d},
lDA:function lDA(d,e){this.a=d
this.b=e},
lDt:function lDt(d,e){this.a=d
this.b=e},
lDq:function lDq(d){this.a=d},
lC9:function lC9(d){this.a=d},
lCa:function lCa(d){this.a=d},
lC8:function lC8(){},
lCb:function lCb(d){this.a=d},
lC2:function lC2(d,e){this.a=d
this.b=e},
lC1:function lC1(d){this.a=d},
lCu:function lCu(d){this.a=d},
lCh:function lCh(d){this.a=d},
lCg:function lCg(d){this.a=d},
lD3:function lD3(d){this.a=d},
lD4:function lD4(d){this.a=d},
lCM:function lCM(d,e){this.a=d
this.b=e},
lD5:function lD5(d){this.a=d},
lCL:function lCL(d,e){this.a=d
this.b=e},
lD6:function lD6(d){this.a=d},
lCK:function lCK(d,e){this.a=d
this.b=e},
lD8:function lD8(d){this.a=d},
lD9:function lD9(d){this.a=d},
lCJ:function lCJ(d,e){this.a=d
this.b=e},
c0q:function c0q(d,e){this.c=d
this.a=e},
dvE:function dvE(){this.d=$
this.c=this.a=null},
iP0:function iP0(d){this.a=d},
iOy:function iOy(d){this.a=d},
iO1:function iO1(d,e){this.a=d
this.b=e},
iOz:function iOz(d){this.a=d},
iO_:function iO_(d,e){this.a=d
this.b=e},
iOB:function iOB(d){this.a=d},
iNZ:function iNZ(d,e){this.a=d
this.b=e},
iOC:function iOC(d,e,f){this.a=d
this.b=e
this.c=f},
lOO:function lOO(d,e){this.a=d
this.b=e},
lNP:function lNP(d,e){this.a=d
this.b=e},
lNp:function lNp(){},
lNq:function lNq(d){this.a=d},
lNr:function lNr(d,e){this.a=d
this.b=e},
lNs:function lNs(d){this.a=d},
lOb:function lOb(){},
lGn:function lGn(d,e){this.a=d
this.b=e},
lGm:function lGm(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lJR:function lJR(d){this.a=d},
lJW:function lJW(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lK3:function lK3(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lK2:function lK2(d){this.a=d},
lK1:function lK1(d){this.a=d},
lJZ:function lJZ(d,e){this.a=d
this.b=e},
lJX:function lJX(d,e,f){this.a=d
this.b=e
this.c=f},
lK_:function lK_(d){this.a=d},
lK0:function lK0(d){this.a=d},
lJY:function lJY(d,e){this.a=d
this.b=e},
lJT:function lJT(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJS:function lJS(d){this.a=d},
lJU:function lJU(d,e,f){this.a=d
this.b=e
this.c=f},
lJV:function lJV(d,e){this.a=d
this.b=e},
lGs:function lGs(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lKW:function lKW(){},
lKY:function lKY(d,e){this.a=d
this.b=e},
lKZ:function lKZ(d,e){this.a=d
this.b=e},
lKX:function lKX(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
lKV:function lKV(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
bhL:function bhL(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
cin:function cin(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
bpx:function bpx(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
kSl:function kSl(){},
kSg:function kSg(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
kSe:function kSe(d){this.a=d},
kSf:function kSf(d){this.a=d},
kSk:function kSk(d){this.a=d},
kSh:function kSh(d){this.a=d},
kSi:function kSi(d){this.a=d},
kSj:function kSj(d){this.a=d},
kSo:function kSo(d){this.a=d},
kSn:function kSn(d){this.a=d},
kSm:function kSm(d,e){this.a=d
this.b=e},
kSd:function kSd(d){this.a=d},
kSa:function kSa(d){this.a=d},
kSc:function kSc(){},
kSb:function kSb(d){this.a=d},
kSp:function kSp(d){this.a=d},
bip:function bip(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ijG:function ijG(d){this.a=d},
bRn:function bRn(d,e){this.c=d
this.a=e},
d8Y:function d8Y(d){var _=this
_.d=$
_.e=d
_.f=!1
_.c=_.a=null},
hJe:function hJe(d){this.a=d},
hJq:function hJq(d,e){this.a=d
this.b=e},
hIU:function hIU(d,e){this.a=d
this.b=e},
hIM:function hIM(d,e,f){this.a=d
this.b=e
this.c=f},
hIT:function hIT(d,e){this.a=d
this.b=e},
hIz:function hIz(d){this.a=d},
hIA:function hIA(d){this.a=d},
dpa:function dpa(){},
irz:function irz(d){this.a=d},
ee2:function ee2(d){this.a=d},
aYD(d,e,f){return new E.QW(d,f,e,null)},
n8v(d,e,f,g,h,i,j){return new E.QY(g,i,j,d,h,!0,e,null,null,f,null)}},I,E,N,A0,A1,Ab,AK,AL,Ac,AM,AN,AO,AP,AQ,AR,AS,AT,AU,V,AV,AW,R,W,X
J=c[1]
B=c[0]
C=c[2]
Ad=c[372]
S=c[615]
G=c[362]
Y=c[1029]
Ae=c[409]
Af=c[359]
Ag=c[793]
Z=c[457]
T=c[361]
Ah=c[1027]
Ai=c[420]
Aj=c[355]
D=c[246]
O=c[241]
Ak=c[185]
Al=c[307]
L=c[991]
A2=c[192]
Am=c[280]
An=c[222]
A3=c[331]
F=c[988]
Ao=c[518]
Ap=c[314]
A_=c[353]
Q=c[221]
A4=c[994]
Aq=c[178]
U=c[211]
Ar=c[356]
As=c[1020]
At=c[1021]
A5=c[750]
P=c[348]
Au=c[999]
A6=c[330]
A7=c[373]
Av=c[218]
Aw=c[1019]
Ax=c[997]
Ay=c[996]
Az=c[998]
A8=c[255]
AA=c[442]
AB=c[542]
A9=c[895]
Aa=c[315]
AC=c[262]
AD=c[210]
M=c[365]
H=c[360]
K=c[382]
AE=c[276]
AF=c[237]
AG=c[229]
AH=c[1018]
AI=c[336]
AJ=c[1008]
A=a.updateHolder(c[32],A)
I=c[1026]
E=c[58]
N=c[515]
A0=c[1028]
A1=c[1035]
Ab=c[1032]
AK=c[1024]
AL=c[1025]
Ac=c[500]
AM=c[298]
AN=c[627]
AO=c[1034]
AP=c[340]
AQ=c[472]
AR=c[1033]
AS=c[1037]
AT=c[1031]
AU=c[1030]
V=c[1036]
AV=c[115]
AW=c[638]
R=c[1002]
W=c[311]
X=c[384]
A.cui.prototype={
h(d){var x,w,v=E.cg(d)
if(v==null)v=$.cb()
x=y.L
v=E.zh(new Al.w(B.a([null,v.dx],x),C.n),C.DC)
w=E.cg(d)
return new B.u(v.a,null,new E.aTx(this.e,!1,this.d,B.a([null,(w==null?$.cb():w).dx],x),new A.eDf(this),null),null)}}
A.cv9.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.cg(d)
if(h==null)h=$.cb()
x=B.a2(d,C.aa,y.w).w.a.a
w=j.r
v=w.length===0
u=!v&&x<600&&j.d
t=G.AN(B.J(i,i,i,j.c,!0,i,i,i,i,i,!1,i,!0,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,C.o,i),d,u,!1,!1,!1)
s=B.a([],y.p)
s.push(H.R(t,1))
r=B.h(s,C.k,i,C.b,C.j,0,C.c)
if(v)return new B.aA(h.a.b,!0,r,i)
v=E.cg(d)
v=E.rn((v==null?$.cb():v).ay.d)
s=E.cg(d)
s=E.rn((s==null?$.cb():s).ay.d)
if(x<600)q=M.bl
else q=x<1024?M.cy:M.bM
p=B.a([],y.T)
for(o=w.length,n=0;n<w.length;w.length===o||(0,B.H)(w),++n){m=w[n]
l=m.c
k=E.n4(l)
if(k==null)k=""
p.push(new P.dU(k,m.a,l,!0,m))}return new B.aA(h.a.b,!0,AI.us(r,E.o45(),p,!1,q,i,i,E.nsP(j.y,i),new P.ch(v.a,s.b),j.x,j.w,j.d),i)}}
A.c_Y.prototype={
p(){return new A.c0f()}}
A.c0f.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new H.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new H.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
m(){var x=this.gee(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
ciF(){var x=this,w=null,v=x.a
if(v.c.a.c.jF(v.d).length===0)return E.afL(C.aD,w,w,N.Ej,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.qL(v.c.a.c,v.d,new A.iFh(x),new A.iFi(x),L.lu,w)},
b68(){return new AD.t8(new A.iFR(this),new A.iFS(this),null)},
cf(){var x=0,w=B.ar(y.H),v=this
var $async$cf=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cI(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fg(null)
return B.ap(null,w)}})
return B.aq($async$cf,w)},
h(d){return new B.bx(new A.iKP(this,d),null,this.a.c.a.c,null)}}
A.dud.prototype={
h(d){var x=this.d.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),w=this.c,v=w.b,u=B.U(2020,1,1,0,0,0,0),t=B.U(2040,12,31,0,0,0,0)
return E.nsA($.dp(),this.e,u,x,t,w.gqJ(),v.f)}}
A.ckf.prototype={
h(d){var x,w=this,v=null,u=B.d(w.c,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),t=B.S(d,C.z)
t=t==null?v:t.gR()
t=(t==null?C.x:t).a_(1)>=1.6?B.d(w.e.fN(w.d),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v):v
x=B.S(d,C.z)
x=x==null?v:x.gR()
x=(x==null?C.x:x).a_(1)>=1.6?v:w.e.fN(w.d)
return E.CQ(v,new A.lyW(w,d),!1,v,v,t,u,v,x)}}
A.c0q.prototype={
p(){return new A.dvE()}}
A.dvE.prototype={
gc3(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dp()
v=O.uk(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc3()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bx(new A.iP0(this),null,this.gc3(),null)}}
A.bhL.prototype={
h(d){var x=B.bT([1,new Av.wF(this.e)],y.S,y.bA)
return A6.lT(null,B.a([new A6.fu(null,null,B.a([this.c,C.an,this.d],y.p))],y.aY),x,A7.dC,A7.fE)}}
A.cin.prototype={
p(){var x=null,w=y.z
return new A.bpx(new B.al(x,y.r),new H.cC(K.bw,$.a4()),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.bpx.prototype={
gfh(){var x=this.d
return x===$?this.d=Ak.zK(new A.kSl()):x},
m(){var x=this.f
x.k1$=$.a4()
x.id$=0
this.S()},
csR(d,e,f,g){var x=this.c
x.toString
return E.exL(new A.kSg(d,null,f,e,!0),x,y.y)},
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
return B.ae(E.exL(new A.kSk(r),p,y.y),$async$cI)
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
bw(d){return this.bmw(d)},
bmw(d){var x=0,w=B.ar(y.H),v,u=this,t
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
du(d){return this.cHf(d)},
cHf(d){var x=0,w=B.ar(y.H),v=this,u,t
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
hl(){var x=this,w=x.a.c,v=!1
if(w.f)if(!x.r)if(w.r===F.d7){w=w.as
w=(w==null?null:w.ghY())===!0&&x.a.c.jy()}else w=v
else w=v
else w=v
if(w){An.wr()
w=x.gfh()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.n0G(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
ed(){var x=0,w=B.ar(y.H),v=this,u
var $async$ed=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bw(F.bj),$async$ed)
case 2:if(v.c!=null&&v.a.c.r===F.bj){u=v.a.c
u.fc(F.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ed,w)},
i8(){var x=0,w=B.ar(y.H),v,u=this,t,s
var $async$i8=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:s=u.a.c
if(!s.f||u.r||s.CW!=null){x=1
break}s=u.c
s.toString
x=3
return B.ae(E.exL(new A.kSo(u),s,y.g),$async$i8)
case 3:t=e
if(u.c!=null)if(t!=null)t.b.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$i8,w)},
ayy(d,e,f){var x,w,v,u,t,s=this,r=null,q="Commands",p=B.d(d,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),o=B.a([],y.p)
if(e){x=s.a.c
o.push(A.eDe(AK.v9,x.gdV(),new D.e(x.b.b).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")))}if(f)o.push(A.eDe(AL.C8,s.gip(),new D.e(s.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")))
x=f?s.z:r
w=s.c
w.toString
w=B.a2(w,C.aa,y.w).w
v=s.c
v.toString
v=B.S(v,C.z)
v=v==null?r:v.gR()
v=(v==null?C.x:v).a_(1)
u=s.gkT()
t=s.a
o.push(new G.cp(w.a.a/v>=240?new B.n(C.bG,E.eDy(B.d(new D.e(t.c.b.b).j(q,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,u),r):A.eDe(Ac.k4,u,new D.e(t.c.b.b).j(q,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")),x))
return E.eDd(o,r,p)},
a_r(d){return this.ayy(d,!1,!1)},
ayx(d,e){return this.ayy(d,e,!1)},
crh(d,e){return this.ayy(d,!1,e)},
h(d){return new B.bx(new A.kSd(this),null,this.a.c,null)},
aDE(d){var x,w,v,u=null,t=this.a.c
switch(t.y.a){case 1:t=d.$0()
break
case 0:t=B.J(u,u,u,I.cdr,!1,u,u,u,u,u,!1,u,!1,u,u,u,u,u,u,u,u,u,u,u,u,u,new D.e(t.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen"),u,u,!0,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.o,u)
break
case 2:x=t.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=this.c
v.toString
w=E.afL(B.a([E.N4(!1,B.d(P.T(v).ghV(),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,t.gdV())],y.p),u,x,N.ajy,w)
t=w
break
default:t=u}return t},
aGC(d){var x,w,v,u,t,s=this,r="Hours logged",q="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",p="Erfasste Stunden",o=B.a([],y.s)
for(x=0;x<7;++x){w=s.a.c.b.b
v=B.U(B.an(d),B.aw(d),B.aG(d)+x,0,0,0,0)
o.push(w===F.ao?F.ce[B.b5(v)-1]:new D.e(w).gcs()[B.b5(v)-1])}w=new D.e(s.a.c.b.b).j(r,q,"\u8a18\u9332\u3057\u305f\u6642\u9593",p)
v=B.a([],y.cw)
for(u=s.a.c.hp(d),t=0;t<7;++t)v.push(u[t]/60)
u=s.c
u.toString
u=E.cg(u)
w=B.a([new E.CT(w,v,(u==null?$.cb():u).a.d)],y.bO)
v=new D.e(s.a.c.b.b).j(r,q,"\u8a18\u9332\u3057\u305f\u6642\u9593",p)
u=s.c
u.toString
u=B.S(u,C.z)
u=u==null?null:u.gR()
return E.nsu(132+56*C.i.G((u==null?C.x:u).a_(1)-1,0,1),o,v,w,new Af.ra("","",null,new A.kSp(s)))}}
A.bip.prototype={
h(d){return new G.a5(new A.ijG(this),null)}}
A.bRn.prototype={
p(){return new A.d8Y(new B.al(null,y.K))}}
A.d8Y.prototype={
gw4(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oK()
w=O.uz(x,v.a.c,$.obs())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gw4().m()
this.S()},
h(d){return new B.bx(new A.hJe(this),null,this.gw4().b,null)}}
A.dpa.prototype={
n8(d){return C.d.ci(L.ia,new A.irz(d))},
ir(d){var x=d.gfs()==="en"?N.ajF:new A.ee2(new D.e(AV.hpT(d.gfs())))
return new B.hU(x,y.ak)},
mV(d){return!1}}
A.ee2.prototype={
a2Y(d){var x=this.a,w=d===1,v=w?"1 row":""+d+" rows",u=x.dL(d),t=""+d
w=w?"1 Zeile":t+" Zeilen"
return x.j(v,"\u0639\u062f\u062f \u0627\u0644\u0635\u0641\u0648\u0641: "+u,t+"\u884c",w)}}
var z=a.updateTypes(["~(k0)","A(ha)","N8(c)","bX<~>()","a2u(c)","a5()","afG(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","b9(c,cC,~()?)","zG<~>(fD)","a5(c,b?)","kd<l>(c,C)","afH<~>(b(c))","QW(c)","d7(c,f,A,w)","kc<a8?>(c,b?)","afF(c,~(),A)","~(el)","~(ek)","eC(c,C)","~(en)","~(ef)","l(r,ff)","aYC(c,iF<aX>)","E9(c,Z<V>,b?)","~(bV)","hn(c,b?)","ny(c,b?)","CS(c,bV,Z<V>)","ny(c,Z<V>,b?)","b(l,l,l,vL)","~()","a2z(b)","bx(c,e0)","~(FU)","l(r,l,ff)","afD(c,b?)","HY(dD)","~(rb)","~(eT)"])
A.eDf.prototype={
$4(d,e,f,g){var x=null,w=g.gaq()
if(w==null)w=24
return B.Q(B.bt(this.a.c,new B.bb(w,x,x,x,x,e,x,x,x)),x,x)},
$S:z+13}
A.iFh.prototype={
$2(d,e){var x=null,w=this.a.c
w.toString
w=E.cg(w)
return B.d(e,x,x,x,x,x,x,x,x,x,(w==null?$.cb():w).b.f,C.a1,x,x,x,x)},
$S:59}
A.iFi.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?M.cg:M.f0
x=v.cZ(x)
v=t[0]
return E.oeE(null,e.c,x,w,t[3],u,v)},
$S:z+6}
A.iFR.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mo(x.d,d)},
$S:1}
A.iFS.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return H.D(B.a([H.R(E.Nb(x,!1,e,x,!0,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.eET(Ah.qd,f,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,12,x,x)},
$S:z+7}
A.iKP.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.iKs(x,v,this.b),null,v,null)},
$S:12}
A.iKs.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2="Erledigt",a3="Reminder",a4="Erinnerung",a5=this.a,a6=this.b,a7=a5.a.c.a.c.jF(a6.b.a),a8=a5.a.c.a.c.x===F.h8,a9=B.a2(this.c,C.aa,y.w).w.a.a>=600,b0=a6.b,b1=a6.c?a6.jl(new D.e(a5.a.c.a.c.b.b)):C.dE,b2=a5.a,b3=b2.c.a.c.b.b,b4=B.d(new D.e(b3).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
b3=E.eDd(C.aD,A.eDe(B.b6(b3===F.ao?A0.mX:Y.nm,h,h,h,h,h,h,h,h,h,h,h,h,h),a5.giv(),new D.e(b3).j("Back","\u0631\u062c\u0648\u0639","\u623b\u308b","Zur\xfcck")),b4)
if(a8){b4=a9?h:a5.b68()
x=b4
b4=b2
b2=x}else{b2=a6.ghY()?a5.a.c.gic():h
b4=a5.a
b2=E.N4(!1,B.d(new D.e(b4.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,h,b2)}b4=b4.c.a.c
w=b4.x
b4=b4.b.b
v=y.p
b4=B.a([E.n8w(new A.iIn(a5),w.a,B.a([B.d(new D.e(b4).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new D.e(b4).pL(a7.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a8){a6=B.a([a5.ciF()],v)
if(a9)a6.push(a5.b68())
C.d.D(b4,a6)}else{w=E.n8x(B.d(b0.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),N.ajz)
u=new D.e(a5.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.Nb(h,!1,a5.gee(),h,!0,b1.v(0,"title"),h,h,h,h,h,h,h,h,u,1,h,!1,new A.iIo(a5,a6),h,h,h,h,h,h,h)
t=new D.e(a5.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.Nb(h,!1,a5.giP(),h,!0,h,h,h,h,h,h,h,h,h,t,5,3,!1,new A.iIp(a5,a6),h,h,h,h,h,h,h)
s=a5.a.c.a.c.b.b
r=b1.v(0,"due")
q=new D.e(a5.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e)
p=b1.v(0,"estimate")
o=a5.a.c.a.c.b.b
q=E.aYB(new B.a7(C.F,h,h,E.nsT(480,5,new A.iIq(a6,b0),new D.e(o).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),b0.r),h),!0,p,h,q,!1)
p=new D.e(o).j(d,a0,"\u512a\u5148\u5ea6",a1)
o=new D.e(o).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.G)
for(m=y.X,l=0;l<3;++l){k=L.j5[l]
j=new D.e(a5.a.c.a.c.b.b)
n.push(new E.Kh(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}p=E.aYB(E.n8t(new A.iIr(a6,b0),n,o,b0.w,y.W),!0,h,h,p,!1)
o=new D.e(a5.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
n=B.a([],v)
for(m=b0.x.a,l=0;l<3;++l){i=F.hR[l]
j=new D.e(a5.a.c.a.c.b.b)
n.push(new E.bv4(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iIs(a6,i),h,h))}o=E.aYB(Aa.hX(n,K.av,C.w,8,8),!0,h,h,o,!1)
n=a5.a.c.a.c.b.b
m=b0.z
n=B.a([E.CQ(h,h,!1,h,h,h,B.d(new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),E.n8n(new A.iIt(a6,b0),new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),b0.y),h),E.CQ(h,h,!1,h,h,h,B.d(new D.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),E.nsV(new A.iIu(a6,b0),new D.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),m),h)],v)
if(m){m=a5.a.c.a.c.b.b
n.push(new A.ckf(new D.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b0.Q,new D.e(m),new A.iIv(a6,b0),h))}C.d.D(b4,B.a([new B.a7(C.F,h,h,w,h),u,t,new G.a5(new A.iIx(a5,b0,b1,a6),h),new A.dud(a6,new D.e(s),r,h),q,p,o,E.QT(n,h,h)],v))}return H.pM(!1,A.aYD(B.h(b4,C.k,h,C.b,C.j,16,C.c),b2,b3),new A.iIy(a5),y.cM)},
$S:z+14}
A.iIy.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.iIn.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=AU.lo[d]
x.W()
return null},
$S:2}
A.iIo.prototype={
$1(d){return this.b.oX(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iIp.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iIx.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=B.a2(d,C.aa,y.w).w,j=e.b
if(j>=600){x=B.S(d,C.z)
x=x==null?l:x.gR()
w=(x==null?C.x:x).a_(1)<1.5}else w=!1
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
u=E.n8p(k.a.c.a.c.gkX(),l,r.v(0,"project"),l,x,new A.iGp(q,s),u,s.d,p)
x=k.a.c.a.c.b.b
o=new D.e(x).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=new D.e(x).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
x=new D.e(x).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder")
v=B.a([],v)
for(t=0;t<5;++t)v.push(F.bS[t].a)
return H.bd(K.L,B.a([new B.u(j,l,u,l),new B.u(j,l,E.n8p(k.a.c.a.c.gkU(),x,r.v(0,"assignee"),n,o,new A.iGq(q,s),v,s.e,p),l)],y.p),K.av,C.w,K.L,16,16,l)},
$S:z+18}
A.iGp.prototype={
$1(d){var x=this.a
x.b=this.b.oH(d)
x.W()
return null},
$S:1}
A.iGq.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iIq.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:2}
A.iIr.prototype={
$1(d){var x=this.a
x.b=this.b.oG(d)
x.W()
return null},
$S:z+19}
A.iIs.prototype={
$1(d){return this.a.na(this.b)},
$S:3}
A.iIt.prototype={
$1(d){var x=this.a
x.b=this.b.n3(d)
x.W()
return null},
$S:23}
A.iIu.prototype={
$1(d){var x=this.a
x.b=this.b.ni(d)
x.W()
return null},
$S:3}
A.iIv.prototype={
$1(d){var x=this.a
x.b=this.b.oI(d)
x.W()
return null},
$S:2}
A.lyW.prototype={
$0(){return this.blW()},
blW(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.d
t.a=new E.Nd(C.q.ct(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.ae(E.n0D(new A.lyV(t,s),r,y.j),$async$$0)
case 2:u=e
if(r.e!=null&&u!=null)s.f.$1(u.a*60+u.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lyV.prototype={
$1(d){var x=null,w=this.b
return E.cve(new A8.fg(new A.lyU(this.a,w),x),x,x,B.d(w.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
$S:z+2}
A.lyU.prototype={
$2(d,e){var x,w,v,u,t=null,s=y.p,r=B.a([],s)
for(x=[!0,!1],w=this.a,v=this.b,u=0;u<2;++u)r.push(new B.aI(new A.lyS(w,v,x[u],e),t))
return B.h(B.a([H.bd(K.L,r,K.av,C.w,K.L,8,16,t),E.N4(!1,B.d(P.T(d).gm6(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,t,new A.lyT(w,d))],s),C.k,t,C.b,C.j,16,C.c)},
$S:125}
A.lyS.prototype={
$1(d){var x,w,v,u=this,t=null,s=P.T(d),r=u.c,q=r?s.geD():s.geI(),p=B.d(q,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),o=r?24:60,n=y.S,m=J.kz(o,n)
for(x=0;x<o;++x)m[x]=x
w=u.a
v=w.a
v=r?v.a:v.b
return B.h(B.a([new E.aYy(p,!0,t,t),E.nsY(m,new A.lyQ(u.b),new A.lyR(w,u.d,r),q,v,100,n)],y.p),C.v,t,C.b,C.f,0,C.c)},
$S:181}
A.lyQ.prototype={
$1(d){var x=this.a.e
return C.A.dZ(x.dL(d),2,x.dL(0))},
$S:21}
A.lyR.prototype={
$1(d){return this.b.$1(new A.lyP(this.a,this.c,d))},
$S:2}
A.lyP.prototype={
$0(){var x=this,w=x.b,v=w?x.c:x.a.a.a
w=w?x.a.a.b:x.c
return x.a.a=new E.Nd(v,w)},
$S:0}
A.lyT.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aR(x)
return null},
$S:0}
A.kgF.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d))},
$S:4}
A.lmI.prototype={
$1(d){var x=this.a.e.gbd()
return x==null?null:x.iS()},
$S:96}
A.lmH.prototype={
$1(d){return Aj.zH(new A.lmd(this.a),C.ac,null,C.ac,y.H)},
$S:z+8}
A.lmd.prototype={
$3(d,e,f){var x=this.a
return new B.bx(new A.llZ(x),null,x.a.c,null)},
$S:252}
A.llZ.prototype={
$2(d,e){return new G.a5(new A.llL(this.a),null)},
$S:z+9}
A.llL.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vY(new A.lln(w,x),new A.llp(),new A.llq(w),new A.llr(w,x),484,new A.lls(w),v,null,y.N)},
$S:z+10}
A.lls.prototype={
$1(d){if(d==null)this.a.a.c.fg(null)},
$S:63}
A.llr.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.gfh()
if(AC.Pb(B.a2(d,C.aa,y.w).w.a.a).a>=2){x=E.cg(d)
if(x==null)x=$.cb()
w=E.cg(d)
if(w==null)w=$.cb()
u=new B.ad(new B.ai(v,v,new B.iS(C.p,C.p,new B.au(x.a.d,w.e,C.O,-1),C.p),v,v,v,v,C.V),C.cL,A.nR3(u),v)}else u=A.nR3(u)
return t.rF(u,this.b)},
$S:7}
A.llp.prototype={
$1(d){return E.n8s(d,null,y.H)},
$S:z+11}
A.lln.prototype={
$2(d,e){var x=this.a
return x.gfh().rt(new A.c_Y(x,e,new G.ay(e,y.O)),this.b)},
$S:85}
A.llq.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=null,n=this.a,m=n.a.c,l=E.eDd(C.aD,o,B.d(new D.e(m.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o))
m=m.y===L.eq&&m.gjo().length!==0
x=n.a.c.b.b
w=B.d(new D.e(x).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=y.p
m=B.a([AE.oY(E.afL(C.aD,I.dEs,B.d(new D.e(x).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),N.Ej,w),!1,!1,!1,m)],v)
x=n.a.c
if(x.y===L.eq&&x.gj7().length!==0){x=B.d(new D.e(n.a.c.b.b).j("By project","\u062d\u0633\u0628 \u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u5225","Nach Projekt"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=B.a([],v)
for(w=y.R,u=0;u<3;++u){t=F.bh[u]
s=n.a.c
r=s.b.b
q=D.aW(t.b,r)
p=new D.e(r).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben")
s=s.gj7()
s=new D.e(r).dL(new B.aV(s,new A.lkk(t),B.aN(s).l("aV<1>")).gag(0))
r=n.c.q(w)
r=r==null?o:r.w.c
if(r==null)r=$.cb()
v.push(new E.E9(new B.N(q,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),new B.N(p,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,new B.N(s,o,r.b.b,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,new A.lkl(n,t),!1,o,o,o))}m.push(E.QT(v,x,o))}return A.aYD(B.h(m,C.k,o,C.b,C.j,24,C.c),o,l)},
$S:z+12}
A.lkk.prototype={
$1(d){return d.d===this.a.a},
$S:z+1}
A.lkl.prototype={
$0(){var x=this.a.a.c
new A.lkg(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lkg.prototype={
$1(d){d.a=L.Ik
d.d=B.cu([this.a.a],y.N)},
$S:z+0}
A.lk6.prototype={
$1(d){var x=this.a.a.c
new A.lit(d).$1(x.c)
x.W()
return null},
$S:1}
A.lit.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lk8.prototype={
$0(){return this.a.a.c.p_()},
$S:0}
A.lk9.prototype={
$0(){var x=this.a.a.c
new A.lis().$1(x.c)
x.W()
return null},
$S:0}
A.lis.prototype={
$1(d){return d.a=L.fn},
$S:z+0}
A.lka.prototype={
$0(){var x=this.a.a.c
new A.lir(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lir.prototype={
$1(d){var x=B.aS(d.d,y.N)
x.az(0,this.a)
return d.d=x},
$S:z+0}
A.lkb.prototype={
$0(){var x=this.a.a.c
new A.liq(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.liq.prototype={
$1(d){var x=B.aS(d.e,y.N)
x.az(0,this.a)
return d.e=x},
$S:z+0}
A.lkc.prototype={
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
if(q){q=A.oAK(p)
u.push(E.kK(B.d(new D.e(p.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,!1,r,q))}q=E.afL(u,r,w,N.Ej,x)}else{x=s.c
p=B.d(new D.e(x.a.c.b.b).oo(p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=B.a([],y.p)
for(u=q.length,t=0;t<q.length;q.length===u||(0,B.H)(q),++t)w.push(A.oAW(x,q[t]))
q=E.QT(w,p,AT.ahq)}return q},
$S:290}
A.lbc.prototype={
$1(d){return this.a.$0()},
$S:3}
A.lfH.prototype={
$0(){return A.nQR(this.a)},
$S:0}
A.lh9.prototype={
$1(d){return d.lm()},
$S:z+0}
A.lhm.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mC(v.a):x.du(v)},
$S:0}
A.lhn.prototype={
$0(){var x=this.a,w=this.b
return A.bq8(x,w,new A.lhl(x,w,this.c))},
$S:0}
A.lhl.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.lho.prototype={
$0(){return A.nQF(this.a,this.b)},
$S:0}
A.lhp.prototype={
$1(d){return this.a.a.c.mC(this.b.a)},
$S:23}
A.lgV.prototype={
$0(){var x=this.a,w=x.a.c.oL(this.b),v=x.gfh(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.n0G(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.lgJ(x,w))},
$S:0}
A.lgJ.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oV(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.lb_.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.lb0.prototype={
$1(d){return d.y},
$S:z+1}
A.lb1.prototype={
$0(){var x=this.a,w=this.b
return A.bq8(x,w,new A.laS(x,w,this.c))},
$S:0}
A.laS.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.lb2.prototype={
$0(){return A.ejC(this.a,this.b)},
$S:0}
A.lb3.prototype={
$0(){return A.nQF(this.a,this.b)},
$S:0}
A.lgy.prototype={
$0(){return this.a.a.c.oA(this.b,this.c)},
$S:0}
A.lat.prototype={
$3(d,e,f){return new E.afF(e,Ag.nT,this.a,N.b5I,null)},
$S:z+15}
A.lfA.prototype={
$0(){return A.le9(this.a)},
$S:9}
A.lf5.prototype={
$1(d){var x=null,w=this.b
return E.cve(new A8.fg(new A.leZ(this.a,w),x),x,new A.lf_(d),B.d(new D.e(w.a.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
$S:z+2}
A.lf_.prototype={
$0(){return B.aB(this.a,!1).eH()},
$S:0}
A.leZ.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=this.b,n=new D.e(o.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status"),m=B.a([],y.f)
for(x=y.m,w=0;w<3;++w){v=L.iX[w]
u=new D.e(o.a.c.b.b)
m.push(new E.qr(v,new B.N([u.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),u.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),u.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][v.a],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x))}x=this.a
n=E.aYF(p,m,n,new A.leI(x,e),x.a,y.A)
m=new D.e(o.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
u=B.a([],y.n)
for(t=y.e,w=0;w<3;++w){v=L.j0[w]
s=new D.e(o.a.c.b.b)
u.push(new E.qr(v,new B.N([s.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),s.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),s.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][v.a],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),t))}t=y.p
m=B.a([n,E.aYF(p,u,m,new A.leJ(x,e),x.d,y.B)],t)
u=new D.e(o.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
s=B.a([],n)
for(w=0;w<3;++w)s.push(F.bh[w].a)
r=o.a.c
q=y.N
s=E.n8o(p,p,r.gkX(),u,new A.leK(x,e),s,p,x.b,q)
r=new D.e(r.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(w=0;w<5;++w)n.push(F.bS[w].a)
n=B.a([s,E.n8o(p,p,o.a.c.gkU(),r,new A.leL(x,e),n,p,x.c,q)],t)
u=o.a.c.b.b
return B.h(B.a([new U.hI(m,180,16,p),new U.hI(n,180,16,p),H.bd(K.L,B.a([E.N4(!1,B.d(new D.e(u).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p,new A.leN(x,o,d)),E.kK(B.d(new D.e(u).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,new A.leO(o,d))],t),K.av,C.w,K.L,8,12,p)],t),C.k,p,C.b,C.j,16,C.c)},
$S:125}
A.leI.prototype={
$1(d){return this.b.$1(new A.lep(this.a,d))},
$S:z+16}
A.lep.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.leJ.prototype={
$1(d){return this.b.$1(new A.leo(this.a,d))},
$S:z+17}
A.leo.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.leK.prototype={
$1(d){return this.b.$1(new A.len(this.a,d))},
$S:17}
A.len.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.leL.prototype={
$1(d){return this.b.$1(new A.lem(this.a,d))},
$S:17}
A.lem.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.leN.prototype={
$0(){var x=this.b.a.c
new A.lel(this.a).$1(x.c)
x.W()
B.aB(this.c,!1).aR(null)},
$S:0}
A.lel.prototype={
$1(d){var x=this.a
d.a=x.a
d.d=x.b
d.e=x.c
d.b=x.d},
$S:z+0}
A.leO.prototype={
$0(){A.nQR(this.a)
B.aB(this.b,!1).aR(null)},
$S:0}
A.mcL.prototype={
$1(d){return new B.t(new B.C(0,480,0,B.a2(d,C.aa,y.w).w.a.b*0.8),this.a.$1(d),null)},
$S:212}
A.lDA.prototype={
$0(){return new G.a5(new A.lDt(this.a,this.b),null)},
$S:z+5}
A.lDt.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=a0.b,i=A.nMh(d,j),h=this.a.a,g=this.b,f=y.p,e=B.a([],f)
for(x=0;x<2;++x){w=A4.eL[x]
v=new D.e(g.a.c.b.b)
e.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k))}u=E.n8w(new A.lDq(g),h,e)
e=B.a([],f)
if(i){v=H.R(u,1)
t=B.S(d,C.z)
t=t==null?k:t.gR()
e.push(H.D(B.a([v,new B.u(200+(t==null?C.x:t).a_(120),k,A.nRF(g),k)],f),C.h,k,C.b,C.j,32,k,k))}else e.push(B.h(B.a([u,A.nRF(g)],f),C.k,k,C.b,C.j,16,C.c))
switch(h){case 0:j=g.a.c
s=j.jc(j.Q)
j=g.a.c
r=j.b.e
q=AG.vd(j)
j=g.c
j.toString
j=B.S(j,C.z)
j=j==null?k:j.gR()
p=(j==null?C.x:j).a_(1)
j=g.c
j.toString
j=E.cg(j)
o=(j==null?$.cb():j).b
j=g.a.c.b.b
h=new D.e(j).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
v=new D.e(j).gn7()
n=E.nsC(k,h,k,q.b,k,new D.e(j).pu(s,r),168*C.i.G(p,1,1.6),q.a,v)
v=g.a.c.b.b
m=B.h(B.a([B.d(new D.e(v).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),k,k,k,k,k,k,k,k,k,o.r,k,k,k,k,k),B.d(new D.e(v).aY(r),k,k,k,k,k,k,k,k,k,o.b,k,k,k,k,k),B.d(new D.e(g.a.c.b.b).oZ(s,r),k,k,k,k,k,k,k,k,k,o.f,k,k,k,k,k)],f),C.v,k,C.b,C.j,4,C.c)
j=B.a([E.bv0(p>1.4?B.h(B.a([B.Q(n,k,k),m],f),C.k,k,C.b,C.j,16,C.c):H.D(B.a([n,H.R(m,1)],f),C.h,k,C.b,C.j,16,k,k),k,k,!1,k,k,k)],f)
if(s>0)j.push(g.aGC(g.a.c.Q))
h=A.nRH(g)
j.push(new B.a7(C.F,k,k,E.N4(!1,B.d(new D.e(g.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),Ai.el,k,h),k))
g=new A.bip(!1,B.h(j,C.k,k,C.b,C.j,16,C.c),A.oCU(g,i),k)
j=g
break
case 1:j=i?(j-32)/2:k
l=A.oxZ(g)
if(j==null){j=B.a([new U.hI(A.nPr(g),150,12,k),A.nP6(g)],f)
if(l!=null)j.push(l)
j.push(A.nOO(g,220))}else{h=B.aL(A.nPr(g),y.l)
if(l!=null)h.push(l)
j=B.a([new U.hI(h,150,12,k),new A.bip(!1,A.nP6(g),A.nOO(g,Math.max(220,j*7/12-31)),k)],f)}j=B.h(j,C.k,k,C.b,C.j,24,C.c)
break
default:j=k}e.push(j)
return B.h(e,C.k,k,C.b,C.j,24,C.c)},
$S:16}
A.lDq.prototype={
$1(d){var x=this.a.a.c
x.w=A4.eL[d]
x.W()
return null},
$S:2}
A.lC9.prototype={
$0(){return this.a.a.c.jV(-1)},
$S:0}
A.lCa.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.a.c,t=u.b.b
u=u.Q
x=B.S(d,C.z)
x=x==null?w:x.gR()
u=new B.b2(B.a(new D.e(t).p6(u,e.b<(x==null?C.x:x).a_(320)).split(" \u2013 "),y.s),new A.lC8(),y.c_).aD(0," \u2013 ")
t=v.a.c
t=new D.e(t.b.b).qj(t.Q)
v=v.c
v.toString
v=E.cg(v)
return B.d(u,w,w,w,w,w,w,t,w,w,(v==null?$.cb():v).b.c,C.a1,w,w,w,w)},
$S:100}
A.lC8.prototype={
$1(d){return B.jG(d," ","\xa0")},
$S:11}
A.lCb.prototype={
$0(){return this.a.a.c.jV(1)},
$S:0}
A.lC2.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:113}
A.lC1.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:92}
A.lCu.prototype={
$0(){return A.lCf(this.a)},
$S:9}
A.lCh.prototype={
$1(d){var x=null,w=this.a.a.c,v=w.b.b,u=B.d(new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cve(new A.c0q(w,x),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),new A.lCg(d),u)},
$S:z+2}
A.lCg.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lD3.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:u=v.a
t=u.a.c.b.b
x=2
return B.ae(u.csR(new D.e(t).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),new D.e(t).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),!0),$async$$0)
case 2:if(e===!0&&u.c!=null){u=u.a.c
u.f=!1
u.fc(F.bj)}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lD4.prototype={
$1(d){var x=this.a
new A.lCM(x,d).$0()
x.W()
return null},
$S:z+38}
A.lCM.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lD5.prototype={
$1(d){var x=this.a
new A.lCL(x,d).$0()
x.W()
return null},
$S:8}
A.lCL.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lD6.prototype={
$1(d){var x=this.a
new A.lCK(x,d).$0()
x.W()
return null},
$S:z+20}
A.lCK.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lD8.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:z+21}
A.lD9.prototype={
$1(d){var x=this.a
new A.lCJ(x,d).$0()
x.W()
return null},
$S:8}
A.lCJ.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.iP0.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c,r=s.b.b,q=new D.e(r),p=t.gc3(),o=p.f?p.jl(q):C.dE,n=q.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),m=p.r?u:D.qN(p.a,p.b),l=B.U(2020,1,1,0,0,0,0),k=B.U(2040,12,31,0,0,0,0),j=y.p
j=B.a([E.nsB($.dp(),o.v(0,"start"),l,u,n,k,p.gpE(),m),E.QT(B.a([new A.ckf(q.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),p.c,q,new A.iOy(t),u)],j),u,u)],j)
x=o.v(0,"end")
if(x!=null)j.push(E.cuD(u,x,u,u,u))
n=q.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
p=p.d
m=B.a([],y.M)
for(l=y.t,w=0;w<3;++w){v=F.bh[w]
m.push(new E.qr(v.a,new B.N(D.aW(v.b,r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),l))}j.push(E.aYF(o.v(0,"project"),m,n,new A.iOz(t),p,y.N))
r=q.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
p=q.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
j.push(E.Nb(u,!1,u,u,!0,o.v(0,"note"),u,u,u,u,p,u,u,u,r,4,2,!1,new A.iOB(t),u,u,u,u,u,u,u))
j.push(E.N4(!1,B.d(q.j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.iOC(t,s,d)))
return B.h(j,C.k,u,C.b,C.j,16,C.c)},
$S:88}
A.iOy.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iO1(x,d).$0()
w.W()
return null},
$S:2}
A.iO1.prototype={
$0(){return this.a.gc3().c=this.b},
$S:0}
A.iOz.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iO_(x,d).$0()
w.W()
return null},
$S:1}
A.iO_.prototype={
$0(){return this.a.gc3().d=this.b},
$S:0}
A.iOB.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iNZ(x,d).$0()
w.W()
return null},
$S:1}
A.iNZ.prototype={
$0(){return this.a.gc3().e=this.b},
$S:0}
A.iOC.prototype={
$0(){if(this.b.oy(this.a.gc3()))B.aB(this.c,!1).aR(!0)},
$S:0}
A.lOO.prototype={
$0(){return new G.a5(new A.lNP(this.a,this.b),null)},
$S:z+5}
A.lNP.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=null,b1="\u060c ",b2=" \xb7 ",b3="Fieldwork Studio",b4=B.S(b5,C.z)
b4=b4==null?b0:b4.gR()
b4=b6.b/(b4==null?C.x:b4).a_(1)
x=b4>=540
w=this.a
v=w.a.c.gnR()
u=$.dp()
t=B.U(B.an(u),B.aw(u),B.aG(u)+(1-B.b5(u)),0,0,0,0)
u=B.d(new D.e(w.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
s=y.p
r=B.a([],s)
for(q=y.O,p=this.b,o=p.a.c,n=y.x,m=0;m<5;++m){l=F.bS[m]
k=l.a
j=w.a.c
i=j.b.b
h=l.b
g=Ap.i8(new AP.GS(C.K,b0,32,b0,32,AQ.eF,new E.Xd(D.aW(h,i),b0,32,W.eq(b0,b0,new B.aJ(o,n),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,X.aS,b0,b0),new G.ay("today-team-lead-"+k,q)),b0),1.15,0)
i=D.aW(h,i)
f=j.jk(k)
A:{if(f!=null){k=w.a.c.b.b
k=D.aW(f.b,k)
break A}k=new D.e(w.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}r.push(new E.E9(new B.N(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.N(k,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.a6(!0,g,b0),b0,b0,b0,!1,b0,b0,b0))}e=E.QT(r,u,b0)
u=B.d(new D.e(w.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r=B.a([],s)
if(v.length===0){o=w.a.c.b.b
n=B.d(new D.e(o).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r.push(E.CQ(b0,b0,!1,b0,b0,B.d(new D.e(o).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),n,b0,b0))}for(o=v.length,m=0;n=v.length,m<n;v.length===o||(0,B.H)(v),++m)r.push(A.oE0(w,v[m]))
o=w.a.c.b.b
k=B.d(new D.e(o).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
o=n===0?b0:new D.e(o).o1(new B.aV(v,new A.lNp(),B.aN(v).l("aV<1>")).gag(0),v.length)
o=o==null?b0:B.d(o,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r.push(E.CQ(Ay.TO,new A.lNq(w),!1,b0,b0,o,k,b0,b0))
d=E.QT(r,u,Ax.il)
u=w.a.c.b.b
r=new D.e(u).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
o=u===F.ao?b1:b2
u=B.d(r+o+new D.e(u).j(b3,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",b3),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
o=B.a([],s)
if(w.a.c.go2().length===0)o.push(E.CQ(b0,b0,!1,b0,b0,b0,B.d(new D.e(w.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),b0,b0))
for(r=G.a_(w.a.c.go2(),0,y.a5),n=J.P(r.a),r=r.b,k=new G.a0(n,r);k.B();){j=k.c
j=j>=0?new B.v(r+j,n.gF()):B.M(B.Y())
a0=j.b
i=new D.e(w.a.c.b.b).nQ(a0)
h=w.a.c
g=h.b.b
a1=a0.a
a2=D.aW(a1[3],g)
g=g===F.ao?b1:b2
a1=h.c7(a1[4])
o.push(new E.E9(new B.N(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.N(a2+g+B.jG(a1," ","\xa0"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.c4(Ab.kD,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,new G.ay("today-blocks-lead-"+j.a,q)),b0,b0,b0,!1,b0,b0,b0))}a3=E.QT(o,u,b0)
u=B.d(new D.e(w.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r=B.a([],s)
if(w.a.c.gmO().length===0)r.push(E.CQ(b0,b0,!1,b0,b0,b0,B.d(new D.e(w.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),b0,b0))
for(o=w.a.c.gmO(),n=o.length,m=0;m<o.length;o.length===n||(0,B.H)(o),++m){a4=o[m]
k=w.a.c
j=k.b.b
i=D.aW(a4.b,j)
h=new D.e(j).gcs()[B.b5(a4.f)-1]
j=j===F.ao?b1:b2
k=k.c7(a4.d)
r.push(new E.E9(new B.N(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.N(h+j+B.jG(k," ","\xa0"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.c4(Az.qb,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,new G.ay("today-later-lead-"+a4.a,q)),b0,b0,new A.lNr(w,a4),!1,b0,b0,b0))}a5=E.QT(r,u,b0)
u=w.a.c.jv(F.iS)
a6=O.ll(new A.lNs(w),w.a.c.a.e.$0(),u,y.k)
u=new A.lOb()
a7=new G.cp(A.oEw(w),w.w)
a8=new G.cp(A.oEL(w,t),w.y)
a9=new G.cp(d,w.x)
r=w.a.c.b.b
q=$.dp()
o=new D.e(r).gcs()[B.b5(q)-1]
n=r===F.ao?b1:b2
p=p.b
q=B.d((o+n+new D.e(r).hK(q)).toUpperCase(),b0,b0,b0,b0,b0,b0,b0,b0,b0,p.r,b0,b0,b0,b0,b0)
w=new D.e(w.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
w=B.a([B.h(B.a([q,B.J(b0,b0,b0,B.d(w,b0,b0,b0,b0,b0,b0,b0,b0,b0,b4<260?p.b:p.a,b0,b0,b0,b0,b0),!1,b0,b0,b0,b0,b0,!1,b0,!1,b0,b0,!0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,C.o,b0)],s),C.v,b0,C.b,C.j,4,C.c)],s)
if(x)w.push(new A.bhL(a7,a8,24,b0))
else C.d.D(w,B.a([a7,a8],s))
if(x)C.d.D(w,B.a([new A.bhL(a9,e,24,b0),H.D(B.a([H.R(u.$1(B.a([a3,a5],s)),1),H.R(a6,1)],s),C.v,b0,C.b,C.j,24,b0,b0)],s))
else C.d.D(w,B.a([a9,a3,e,a6,a5],s))
return u.$1(w)},
$S:10}
A.lNp.prototype={
$1(d){return d.y},
$S:z+1}
A.lNq.prototype={
$0(){return this.a.bw(F.d7)},
$S:0}
A.lNr.prototype={
$0(){return this.a.du(this.b)},
$S:0}
A.lNs.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=B.d(new D.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),h=B.a([],y.p)
if(J.fh(j.a.c.z.a[0]))h.push(E.CQ(k,k,!1,k,k,k,B.d(new D.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k))
for(x=G.a_(j.a.c.z.a[0],0,y.b0),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=e.b,t=y.O;v.B();){s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Y())
r=s.b
q=r.a
switch(q[1].a){case 0:p=S.cW
break
case 1:p=A5.lI
break
case 2:p=AR.TH
break
case 3:p=Ab.kD
break
default:p=k}o=j.a.c
o=new D.e(o.b.b).l5(r,o.cZ(q[3]))
n=j.a.c.b.b
m=D.aW(q[4],n)
l=n===F.ao?"\u060c ":" \xb7 "
q=q[0]
u.toString
q=new D.e(n).oW(q,u)
h.push(new E.E9(new B.N(o,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N(m+l+B.jG(q," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.c4(p,k,k,k,k,k,k,k,k,k,k,k,k,new G.ay("today-feed-lead-"+s.a,t)),k,k,k,!1,k,k,k))}return E.QT(h,i,k)},
$S:z+22}
A.lOb.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,20,C.c)},
$S:60}
A.lGn.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.lGm.prototype={
$3(d,e,f){var x,w,v,u,t=this,s=null,r=e.k(0,C.B),q=e.k(0,C.t),p=t.a,o=p.y,n=o!==r,m=B.d(t.b,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),l=t.c,k=l&&t.d!=null,j=t.e
k=k?B.h(B.a([B.d(j,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),t.d],y.p),C.v,s,C.b,C.j,4,C.c):B.d(j,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
l=l?s:t.d
j=W.eq(s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,X.aS,s,new B.aJ(B.dk(s,s,s,s,o?C.kj:C.aL,s,s,s,s,s,s,s,s,s,s,s,s,!0,s,s,s,s,s,s,s,s),y.aP))
o=t.f
x=n?o.d:o.c
w=n?o.b:o.d
v=q||e.k(0,C.T)?A.niO(t.r,o):C.E
u=r?1:0
u=E.fT(s,o.d,s,s,s,s,x,C.E,w,s,s,s,v,s,s,C.n,u)
return E.CQ(new E.ny(u,s,B.Q(n?B.b6(S.cW,s,s,o.b,s,s,s,s,s,s,s,17,s,s):s,s,s),new G.ay("today-plan-lead-"+p.a,y.O)),s,!1,s,j,k,m,l,s)},
$S:z+23}
A.lJR.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.lJW.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.a
s=t.c
s.toString
x=2
return B.ae(A.nla(s,new A.lK3(v.b,t,v.c,v.d,v.e),y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o3(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lK3.prototype={
$1(d){var x,w,v,u,t,s=this,r=null,q=s.a,p=B.d(q,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),o=s.b,n=new D.e(o.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),m=B.a([],y.b8)
for(x=s.c,w=x.length,v=0;v<x.length;x.length===w||(0,B.H)(x),++v){u=x[v]
t=o.a.c
m.push(new A3.bV(D.aW(u.b,t.b.b),r,r,r,t.c7(u.d),C.ap,r,!0,u.a))}x=s.d
w=s.e
return E.cve(A3.qC(!0,m,r,new A.lJY(o,w),new A.lJZ(x,o),r,new A.lK_(w),new A.lK0(x),r,360,r,new A.lK1(d),r,q),n,new A.lK2(d),p)},
$S:z+2}
A.lK2.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lK1.prototype={
$1(d){var x=d.x
x.toString
B.fS(x)
B.aB(this.a,!1).aR(x)
return null},
$S:z+24}
A.lJZ.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=e.b,s=this.b,r=s.a.c.b.b
return new B.bx(new A.lJX(this.a,e,s),B.ea(E.Nb(x,!1,e.a,x,!0,x,x,t,x,x,new D.e(r).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,x,1,x,!1,x,e.c,x,Ac.k4,new D.e(r).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x),C.m,x),t,x)},
$S:z+32}
A.lJX.prototype={
$2(d,e){var x=null,w=this.a.a,v=w.d,u=this.b.b.gbB()?A.niO(this.c,w):C.E
return new E.ny(E.fT(x,v,0,x,x,x,w.c,C.E,v,x,x,x,u,x,x,C.n,0),x,e,x)},
$S:z+26}
A.lK_.prototype={
$2(d,e){var x=null
return new B.n(I.coj,B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,this.a.r,x,x,x,x,x),x)},
$S:97}
A.lK0.prototype={
$3(d,e,f){var x=null,w=f.k(0,C.t),v=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.b6(A5.lI,x,x,x,x,x,x,x,x,x,x,x,x,x),t=B.aS(f.dX(AB.xS),y.cD)
if(w)t.E(0,C.Y)
return E.QU(!1,u,!1,v,t,w?W.eq(x,x,new B.aJ(this.a.a.z,y.x),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,X.aS,x,x):x,x)},
$S:z+27}
A.lJY.prototype={
$1(d){var x=null
return new B.n(Ao.aX,B.d(new D.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,this.b.f,x,x,x,x,x),x)},
$S:27}
A.lJT.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u==null,s=w.b,r=s.a
if(t){u=r.c.b.b
r=w.c
r=r==null?C.ac:d.dX(r.a)
x=new D.e(u).of(r)}else x=new D.e(r.c.b.b).aY(u.a[2])
u=s.a
u=t?new D.e(u.c.b.b).oO(x):new D.e(u.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt")+", "+x
t=t?C.U:s.c.q(y.I).w
return B.J(v,v,v,A_.cK(C.F,B.d(x,L.ji,v,v,v,v,v,v,v,v,w.d.a.v9(w.e,Ad.a6,48,1),v,t,v,v,v),Z.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)},
$S:95}
A.lJS.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lJU.prototype={
$4$primary(d,e,f,g){var x=null,w=this.b,v=w.d
return A.nRU(this.a,d,e,f,new B.t(new B.C(0,1/0,48+v.b*v.c-2*w.e,1/0),B.Q(new B.n(C.hx,new B.aI(new A.lJV(e,this.c),x),x),x,x),x),g)},
$S:1566}
A.lJV.prototype={
$1(d){var x=null,w=d.q(y.D)
if(w==null)w=C.bt
return B.d(this.a,x,x,x,x,x,x,x,x,x,this.b.e.u(w.w.b),C.a1,x,x,x,x)},
$S:37}
A.lGs.prototype={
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
return new E.ny(E.fT(q,t,q,q,q,q,x,C.E,u,q,q,q,w,q,q,C.n,s),q,r.d,q)},
$S:z+28}
A.lKW.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.lKY.prototype={
$4(d,e,f,g){var x=null,w=this.a,v=this.b
return A.nRU(w,"stat-"+d,e+", "+f,new A.lKZ(w,g),new B.n(AN.z2,B.h(B.a([B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,v.r,x,x,x,x,x),A_.cK(C.F,B.d(f,x,x,x,x,x,x,x,!1,x,v.b,x,x,x,x,x),Z.aB)],y.p),C.k,x,C.cU,C.j,4,C.c),x),!1)},
$S:z+29}
A.lKZ.prototype={
$0(){return this.a.bw(this.b)},
$S:0}
A.lKX.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=null,a7="Open tasks",a8="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",a9="Offene Aufgaben",b0="Hours this week",b1="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",b2="Stunden diese Woche",b3=b6.b,b4=B.S(b5,C.z)
b4=b4==null?a6:b4.gR()
x=b3/(b4==null?C.x:b4).a_(1)<260
b4=y.p
w=B.a([],b4)
for(v=a5.a,u=y.k,t=G.a_(v,0,u),s=J.P(t.a),t=t.b,r=new G.a0(s,t),q=y.O,p=a5.f,o=p.r,n=a5.e,m=a5.b,l=a5.c,k=a5.d;r.B();){j=r.c
j=j>=0?new B.v(t+j,s.gF()):B.M(B.Y())
i=j.a
h=j.b
j=m.a.c.b.b
g=new D.e(j).gcs()[B.b5(h)-1]
f=j===F.ao?"\u060c ":" \xb7 "
j=new D.e(j).aY(l[i])
e=l[i]
d=e===0
e=d?a6:e/k
a0=""+i
d=d?n.C(0.4):n
a1=l[i]===0?2:a6
a2=m.a
if(x){a2=a2.c.b.b
a2=(a2===F.ao?F.ce[B.b5(h)-1]:new D.e(a2).gcs()[B.b5(h)-1])[0]}else{a2=a2.c.b.b
a2=a2===F.ao?F.ce[B.b5(h)-1]:new D.e(a2).gcs()[B.b5(h)-1]}w.push(new H.br(1,C.a9,new E.bvy(g+f+j,B.h(B.a([new H.br(1,C.a9,new B.a7(Ae.be,a6,a6,new AM.uZ(0.72,e,C.K,new B.aA(d,!0,new B.u(a6,a1,a6,a6),new G.ay("today-day-slot-"+a0,q)),a6),a6),a6),new B.d7(C.K,a6,a6,new B.N(a2,a6,o.u(n),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,new G.ay("today-day-label-"+a0,q)),a6)],b4),C.k,a6,C.b,C.j,4,C.c),a6),a6))}a3=H.D(w,C.h,a6,C.b,C.j,0,a6,a6)
w=B.a([new D.e(m.a.c.b.b).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")],y.s)
for(v=G.a_(v,0,u),u=J.P(v.a),v=v.b,t=new G.a0(u,v);t.B();){s=t.c
s=s>=0?new B.v(v+s,u.gF()):B.M(B.Y())
r=m.a.c.b.b
w.push(new D.e(r).gcs()[B.b5(s.b)-1]+" "+new D.e(r).aY(l[s.a]))}w=C.d.aD(w,", ")
a4=B.J(a6,a6,a6,E.bv0(new G.a5(new A.lKV(k,m,p,a3),a6),a6,L.iO,!1,a6,AO.axy,a6),!1,a6,a6,a6,a6,a6,!0,a6,!1,a6,a6,a6,a6,a6,a6,a6,!0,a6,a6,a6,a6,a6,w,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6)
w=B.a([],b4)
v=B.S(b5,C.z)
v=v==null?a6:v.gR()
v=(v==null?C.x:v).a_(1)
u=a5.r
t=a5.w
s=m.a
if(b3/v<210){b3=s.c
v=b3.b.b
b3=u.$4("tasks",new D.e(v).j(a7,a8,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",a9),new D.e(v).dL(b3.gj7().length),F.d7)
m=m.a.c
v=m.b.b
w.push(B.h(B.a([b3,u.$4("hours",new D.e(v).j(b0,b1,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",b2),new D.e(v).aY(m.jc(t)),F.fb)],b4),C.k,a6,C.b,C.j,8,C.c))}else{b3=s.c
b4=b3.b.b
b3=u.$4("tasks",new D.e(b4).j(a7,a8,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",a9),new D.e(b4).dL(b3.gj7().length),F.d7)
m=m.a.c
b4=m.b.b
w.push(new A.bhL(b3,u.$4("hours",new D.e(b4).j(b0,b1,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",b2),new D.e(b4).aY(m.jc(t)),F.fb),8,a6))}if(b6.d<1/0)w.push(H.R(a4,1))
else w.push(a4)
return B.h(w,C.k,a6,C.b,C.j,14,C.c)},
$S:16}
A.lKV.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=u.a
if(v===0)v=new D.e(t.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst")
else{t=t.c.b.b
v=new D.e(t).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden").toUpperCase()+"\xa0\xb7\xa0"+new D.e(t).aY(0)+"\u2060\u2013\u2060"+new D.e(u.a.c.b.b).aY(v)}v=B.a([B.d(v,w,w,w,w,w,w,w,w,w,x.c.r,w,w,w,w,w)],y.p)
if(e.d<1/0)v.push(H.R(x.d,1))
else{u=B.S(d,C.z)
u=u==null?w:u.gR()
v.push(new B.u(w,62+(u==null?C.x:u).a_(24),x.d,w))}return B.h(v,C.k,w,C.b,C.j,4,C.c)},
$S:16}
A.kSl.prototype={
$1(d){return new E.a2z(d,null)},
$S:z+31}
A.kSg.prototype={
$1(d){var x=this,w=null,v=B.d(x.a,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return E.n8q(B.a([E.bv9(!1,!1,B.d(x.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),new A.kSe(d)),E.bv9(!0,x.e,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),new A.kSf(d))],y.p),w,v)},
$S:z+4}
A.kSe.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.kSf.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.kSk.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.n8q(B.a([E.bv9(!1,!1,B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kSh(d)),E.bv9(!1,!0,B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kSi(d)),E.bv9(!0,!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kSj(d))],y.p),u,v)},
$S:z+4}
A.kSh.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.kSi.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.kSj.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.kSo.prototype={
$1(d){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new D.e(p).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),n=new D.e(p).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
p=new D.e(p).j("No matching commands","\u0644\u0627 \u062a\u0648\u062c\u062f \u0623\u0648\u0627\u0645\u0631 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30b3\u30de\u30f3\u30c9\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Befehle")
x=B.a([],y.E)
for(w=0;w<4;++w){v=F.bJ[w]
u=new D.e(q.a.c.b.b)
t=v.a
x.push(new E.FU([u.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),u.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),u.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),u.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],new A.kSm(q,v),new B.c4(A1.U9[t],r,r,r,r,r,r,r,r,r,r,r,r,r),r))}u=new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
t=B.b6(AJ.r7,r,r,r,r,r,r,r,r,r,r,r,r,r)
x.push(new E.FU(u,A.nRH(q),t,r))
x.push(new E.FU(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.gip(),B.b6(Aw.ow,r,r,r,r,r,r,r,r,r,r,r,r,r),r))
u=q.a.c
if(u.as!=null){u=new D.e(u.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
t=q.c
t.toString
s=A2.et()
x.push(new E.FU(u,q.gic(),r,Am.ie(t,new B.cH(C.cT,!A2.et(),!1,!1,s,C.aO),!0)))}return B.J(r,r,r,new B.t(I.bbL,E.nsy(!0,x,p,n,new A.kSn(d),r),r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,o,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r)},
$S:326}
A.kSn.prototype={
$1(d){B.aB(this.a,!1).aR(d)
return null},
$S:z+33}
A.kSm.prototype={
$0(){return this.a.bw(this.b)},
$S:0}
A.kSd.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=this.a,m=n.a.c
if(!m.f){m=m.b.b
x=B.d(new D.e(m).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
return A.aYD(E.afL(B.a([E.N4(!1,B.d(new D.e(m).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,o,new A.kSa(n))],y.p),o,o,N.bgR,x),o,o)}m=B.a([],y.cF)
for(x=G.a_(B.a([new B.v(n.w,M.aG),new B.v(n.x,M.bq),new B.v(n.y,M.bq),new B.v(n.z,M.aG)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Y())
t=u.a
s=u.b
u=n.a.c.b.b
m.push(new E.a2A(s.a,new D.e(u).gkh()[t].a,new D.e(u).gkh()[t].b,s.b))}x=n.a.c
w=x.CW
v=B.a([],y.v)
for(r=0;r<4;++r){u=F.bJ[r].a
q=A1.U9[u]
p=new D.e(n.a.c.b.b)
v.push(new E.Xe(new B.c4(q,o,o,o,o,o,o,o,o,o,o,o,o,o),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)))}u=n.a.c
q=u.as
u=u.r.a
switch(u){case 0:p=A.oF6(n)
break
case 1:p=A.oBi(n)
break
case 2:p=A.oDb(n)
break
case 3:p=A.oD6(n)
break
default:p=o}return E.nsX(new A.cv9(p,q==null,v,u,new A.kSb(n),new G.a5(new A.kSc(),o),o),x.gpH(),w,m)},
$S:135}
A.kSa.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fc(F.bj)
return null},
$S:0}
A.kSc.prototype={
$2(d,e){var x,w=null,v=e.b<100,u=v?C.K:C.F
v=v?"S":"Stint"
x=E.cg(d)
return new B.n(C.bG,new B.a7(u,w,w,B.J(w,w,w,B.d(v,w,w,w,w,w,w,w,w,w,(x==null?$.cb():x).b.c,w,w,w,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),w),w)},
$S:154}
A.kSb.prototype={
$1(d){return this.a.bw(F.bJ[d])},
$S:2}
A.kSp.prototype={
$3(d,e,f){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:z+34}
A.ijG.prototype={
$2(d,e){var x,w,v,u,t=null
if(A.nMh(d,e.b)){x=this.a
return H.D(B.a([H.R(x.d,1),H.R(x.e,1)],y.p),C.v,t,C.b,C.j,32,t,t)}x=this.a
w=y.p
v=x.e
u=x.d
return B.h(x.c?B.a([v,u],w):B.a([u,v],w),C.k,t,C.b,C.j,24,C.c)},
$S:50}
A.hJe.prototype={
$2(d,e){var x,w,v,u,t,s=null,r=this.a,q=r.gw4(),p=q.b
if(p.c)x=R.i_
else x=r.f?V.o7:R.xC
w=new A.hJq(r,p)
v=w.$1(C.af)
u=w.$1(C.I)
t=s
switch(p.a.a){case 0:break
case 1:t=C.af
break
case 2:t=C.I
break}return E.nst(t,new A.hIT(r,p),u,!1,new A.cin(q,x,new A.hIU(r,p),r.e),new B.lN(p.b.b,s,s),I.dUH,s,L.ia,v,"Stint")},
$S:z+35}
A.hJq.prototype={
$1(d){var x=this.b,w=E.o62(x.r,x.f,d)
if(x.c)return w.lD(R.i_)
if(this.a.f)return w.lD(V.o7)
return w},
$S:z+36}
A.hIU.prototype={
$1(d){var x=this.b
new A.hIM(this.a,x,d).$0()
x.W()
return null},
$S:z+37}
A.hIM.prototype={
$0(){var x=this.c
this.b.c=x.i(0,R.i_)
this.a.f=x.i(0,V.o7)},
$S:0}
A.hIT.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.b,o=B.a2(d,q,y.w).w,n=p.d
if(n==null){n=B.S(d,C.z)
n=n==null?q:n.gR()
if(n==null)n=C.x}else n=new B.c0(n)
n=o.oJ(!0,n)
o=y.C
x=y.aI
w=B.az(o,x)
for(v=[!1,!0],u=this.a,t=0;t<2;++t){s=v[t]
r=!s
w.D(0,B.bT([new B.cH(C.fa,r,!1,!1,s,C.aO),new A.hIz(u),new B.cH(C.cT,r,!1,!1,s,C.aO),new A.hIA(u)],o,x))}return new O.hn(p,B.hx(new Ar.hw(w,e,q),n),q)},
$S:z+25}
A.hIz.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.i8()},
$S:0}
A.hIA.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.hl()},
$S:0}
A.irz.prototype={
$1(d){return d.gfs()===this.a.gfs()},
$S:496};(function installTearOffs(){var x=a._instance_0u
x(A.c0f.prototype,"giv","cf",3)
var w
x(w=A.bpx.prototype,"gic","hl",30)
x(w,"gip","ed",3)
x(w,"gkT","i8",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.i,[A.cui,A.cv9,A.dud,A.ckf,A.bhL,A.bip])
x(B.d8,[A.eDf,A.iFR,A.iFS,A.iIn,A.iIo,A.iIp,A.iGp,A.iGq,A.iIq,A.iIr,A.iIs,A.iIt,A.iIu,A.iIv,A.lyV,A.lyS,A.lyQ,A.lyR,A.kgF,A.lmI,A.lmH,A.lmd,A.lls,A.llr,A.llp,A.llq,A.lkk,A.lkg,A.lk6,A.lit,A.lis,A.lir,A.liq,A.lbc,A.lh9,A.lhp,A.lb_,A.lb0,A.lat,A.lf5,A.leI,A.leJ,A.leK,A.leL,A.lel,A.mcL,A.lDq,A.lC8,A.lC2,A.lC1,A.lCh,A.lD4,A.lD5,A.lD6,A.lD9,A.iOy,A.iOz,A.iOB,A.lNp,A.lOb,A.lGm,A.lJR,A.lK3,A.lK1,A.lK0,A.lJY,A.lJT,A.lJU,A.lJV,A.lGs,A.lKY,A.kSl,A.kSg,A.kSk,A.kSo,A.kSn,A.kSb,A.kSp,A.hJq,A.hIU,A.irz])
x(B.k,[A.c_Y,A.c0q,A.cin,A.bRn])
x(B.m,[A.c0f,A.dvE,A.bpx,A.d8Y])
x(B.dV,[A.iFh,A.iFi,A.iKP,A.iKs,A.iIy,A.iIx,A.lyU,A.llZ,A.llL,A.lln,A.leZ,A.lDt,A.lCa,A.lD8,A.iP0,A.lNP,A.lNs,A.lJZ,A.lJX,A.lK_,A.lJS,A.lKW,A.lKX,A.lKV,A.kSd,A.kSc,A.ijG,A.hJe,A.hIT])
x(B.dR,[A.lyW,A.lyP,A.lyT,A.lkl,A.lk8,A.lk9,A.lka,A.lkb,A.lkc,A.lfH,A.lhm,A.lhn,A.lhl,A.lho,A.lgV,A.lgJ,A.lb1,A.laS,A.lb2,A.lb3,A.lgy,A.lfA,A.lf_,A.lep,A.leo,A.len,A.lem,A.leN,A.leO,A.lDA,A.lC9,A.lCb,A.lCu,A.lCg,A.lD3,A.lCM,A.lCL,A.lCK,A.lCJ,A.iO1,A.iO_,A.iNZ,A.iOC,A.lOO,A.lNq,A.lNr,A.lGn,A.lJW,A.lK2,A.lKZ,A.kSe,A.kSf,A.kSh,A.kSi,A.kSj,A.kSm,A.kSa,A.hIM,A.hIz,A.hIA])
w(A.dpa,B.eh)
w(A.ee2,E.Kg)})()
B.cz(b.typeUniverse,JSON.parse('{"cui":{"i":[],"b":[]},"cv9":{"i":[],"b":[]},"c_Y":{"k":[],"b":[]},"c0q":{"k":[],"b":[]},"cin":{"k":[],"b":[]},"bpx":{"m":["cin"]},"bRn":{"k":[],"b":[]},"c0f":{"m":["c_Y"]},"dud":{"i":[],"b":[]},"ckf":{"i":[],"b":[]},"dvE":{"m":["c0q"]},"bhL":{"i":[],"b":[]},"bip":{"i":[],"b":[]},"d8Y":{"m":["bRn"]},"dpa":{"eh":["Kg"],"eh.T":"Kg"},"ee2":{"Kg":[]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eT"),g:x("FU"),F:x("Kh<eT>"),X:x("Kh<en>"),u:x("qr<rb>"),Y:x("qr<ef>"),t:x("qr<l>"),e:x("qr<ek>"),m:x("qr<el>"),J:x("qr<r>"),P:x("QX<l>"),j:x("Nd"),k:x("aX"),D:x("jg"),I:x("e3"),o:x("o<Kf>"),E:x("o<FU>"),v:x("o<Xe>"),Q:x("o<N5>"),V:x("o<CR>"),c:x("o<Kh<eT>>"),G:x("o<Kh<en>>"),Z:x("o<qr<rb>>"),a:x("o<qr<ef>>"),M:x("o<qr<l>>"),n:x("o<qr<ek>>"),f:x("o<qr<el>>"),aZ:x("o<qr<r>>"),bO:x("o<CT>"),d:x("o<QX<l>>"),cR:x("o<QY>"),_:x("o<Na>"),cF:x("o<a2A>"),bJ:x("o<aX>"),b8:x("o<bV>"),T:x("o<dU>"),U:x("o<+(dO<m<k>>,jv)>"),q:x("o<+destructive,glyph,name,run(A,j,l,~())>"),s:x("o<l>"),aY:x("o<fu>"),p:x("o<b>"),cw:x("o<r>"),L:x("o<bg?>"),r:x("al<fk>"),z:x("al<m<k>>"),K:x("al<bpx>"),c_:x("b2<l,l>"),w:x("eU"),W:x("en"),by:x("rb"),b:x("+(dO<m<k>>,jv)"),b0:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),a5:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),C:x("h_"),aa:x("ef"),N:x("l"),ak:x("hU<Kg>"),bA:x("pj"),B:x("ek"),A:x("el"),aF:x("lD<l>"),O:x("ay<l>"),l:x("b"),cD:x("V"),x:x("aJ<f?>"),aP:x("aJ<aD?>"),R:x("aUA"),y:x("A"),i:x("r"),S:x("x"),cM:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){var x=a.makeConstList
I.bbL=new B.C(0,560,0,460)
I.bgJ=new E.a2v(null,54,null)
I.a2S=new E.a2v(null,64,null)
I.dRS=x([I.bgJ,I.a2S,I.a2S,I.a2S],y.p)
I.cdr=new B.cx(C.y,C.b,C.j,C.k,null,C.c,null,12,I.dRS,null)
I.coj=new B.K(12,16,12,4)
I.dEs=new B.c4(A1.aCk,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.biP=new A.dpa()
I.dUH=x([I.biP],B.L("o<eh<@>>"))
I.fkX=new B.aJ(AA.cm,B.L("aJ<h3?>"))
I.euz=new W.bg(null,null,null,null,null,null,null,null,null,I.fkX,null,null,null,null,null,null,null,null,null,null,null,null,null,X.aS)
I.fiY=new G.ay("task-column",y.O)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pfK","obs",()=>{var w,v,u,t,s=B.a([],B.L("o<oL>"))
for(w=$.nrk(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["5VZcGODtlDWrSLA/aIgiNAD/av0="]=a.current})($__dart_deferred_initializers__);