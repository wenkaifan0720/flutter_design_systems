((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ad,G,S,Ae,Af,Y,Ag,T,Z,Ah,Ai,Aj,D,O,Ak,L,Al,A2,Am,An,A3,F,Ao,Ap,A_,Q,A4,Aq,Ar,U,As,At,P,A5,Au,A6,A7,Av,Aw,Ax,Ay,Az,A8,AA,AB,A9,Aa,AC,M,H,AD,K,AE,AF,AG,AH,AI,AJ,A={
eCM(d,e,f){return new A.cu9(d,f,e,null)},
cu9:function cu9(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
eCN:function eCN(d){this.a=d},
cv0:function cv0(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.r=f
_.w=g
_.x=h
_.y=i
_.a=j},
nOC(d){var x,w,v,u,t,s=null,r=Q.wf(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aX(q)
w=new D.e(d.a.c.b.b).mF(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aX(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=M.dS
break A}t=M.eS
break A}r=A.n7I(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aX(o)
u=new D.e(d.a.c.b.b).mF(o)
return B.a([r,A.n7I(s,s,new D.e(d.a.c.b.b).pZ(n),w,s,x,u)],y.cR)},
ox9(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpz(),t)
x=A.n7I(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nOh(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wd(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glb()
s=Q.we(s)
return B.h(B.a([E.cv4(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),new E.bv7(t.c,t.a,t.b,p,0,60,r,s,x)],y.p),C.k,x,C.b,C.j,12,C.c)},
nNZ(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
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
C.d.D(p,B.a([o,new E.bvg(n,m,new A.kfW(d),new D.e(x.b.b).glb(),Q.wc(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.cv4(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),p],q),C.k,w,C.b,C.j,12,C.c)},
oAt(d){var x=null
return AF.vH(B.J(x,x,x,B.tT(C.m,x,d.e,C.dZ,B.uL(),new A.llY(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.llZ(d),y.H)},
nQe(a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g=a0.a.c.gjo(),f=a0.a.c,e=f.c,d=J.hg(f.z.a[3])&&e.gne()
f=a0.a.c
x=a0.ayr(new D.e(f.b.b).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),!0)
w=a0.a.c.b.b
v=new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
u=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
u=E.ns0(new D.e(w).j("Clear","\u0645\u0633\u062d","\u30af\u30ea\u30a2","Leeren"),a0.f,v,h,new A.ljn(a0),u)
v=A.ozR(a0)
w=e.gj_()
t=a0.a
if(w===0)w=new D.e(t.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{w=t.c.b.b
w=new D.e(w).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(w).dI(e.gj_())+")"}v=E.kK(B.d(w,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,v)
w=a0.a.c
t=w.e
w=w.b.b
s=y.p
w=B.a([u,H.bc(K.L,B.a([v,E.kK(B.d(t?new D.e(w).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(w).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,new A.ljp(a0))],s),K.av,C.y,K.L,8,12,h)],s)
v=a0.a.c
if(v.e){u=y.N
v=new D.e(v.b.b).on(T.fI(v.d,u).a.a)
t=a0.c
t.toString
t=E.cg(t)
v=B.J(h,h,h,B.d(v,h,h,h,h,h,h,h,h,h,(t==null?$.cb():t).b.e,h,h,h,h,h),!1,h,h,h,h,h,!1,h,!1,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,!0,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,C.o,h)
t=a0.a.c
r=t.b.b
t=E.eD5(B.d(new D.e(r).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,t.gom())
r=new D.e(r).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
q=B.a([],y.o)
for(p=A.nPK(a0,T.fI(a0.a.c.d,u)),o=y.aF,n=0;n<3;++n){m=p[n].a
l=m[1]
k=m[2]
j=a0.a.c
i=B.mA(u)
i.D(0,j.d)
m=new T.lE(i,o).gaf(0)===0?h:m[3]
q.push(new E.Kf(m,h,new B.c4(l,h,h,h,h,h,h,h,h,h,h,h,h,h),k,h))}w.push(H.bc(K.L,B.a([v,t,E.n7y(q,r)],s),K.ax,C.y,K.L,12,12,h))}if(e.gj_()>0){v=B.a([],s)
u=e.a
if(u!==L.fm)v.push(A.nhP(a0,new D.e(a0.a.c.b.b).tk(u),new A.ljq(a0)))
for(u=e.d,u=u.gaN(u);u.B();){t=u.gF()
v.push(A.nhP(a0,a0.a.c.c4(t),new A.ljr(a0,t)))}for(u=e.e,u=u.gaN(u);u.B();){t=u.gF()
v.push(A.nhP(a0,a0.a.c.cX(t),new A.ljs(a0,t)))}w.push(Aa.i3(v,K.av,8,8))}w.push(a0.aDz(new A.ljt(g,d,a0)))
return E.nrW(A.aYv(B.h(w,C.k,I.fiU,C.b,C.j,12,C.c),h,x),f.gdU())},
nhP(d,e,f){var x=null,w=B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.nrH(B.b6(S.es,x,x,x,x,x,x,x,x,x,x,x,x,x),w,new A.lat(f),!0)},
ozV(d){return new A.leY(d)},
nQ1(d){var x
d.f.fK(K.ds)
x=d.a.c
new A.lgq().$1(x.c)
x.W()},
oA6(d,e){var x,w,v,u=null,t=e.a,s=y.N,r=B.cu([t],s),q=d.a.c,p=e.b,o=B.d(D.aW(p,q.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=q.c4(e.d)
x=d.a.c.b.b
w=x===F.ao?"\u060c ":" \xb7 "
x=B.d(q+w+new D.e(x).hI(e.f),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=d.a.c
if(q.e)q=T.fI(q.d,s).a.k(0,t)
else{q=q.as
q=(q==null?u:q.b.a)===t}v=E.CR(u,new A.lgD(d,e),q,!1,u,x,o,u,u)
o=d.c
o.toString
o=E.cg(o)
q=o==null?$.cb():o
o=d.a.c
if(o.e)o=v
else{o=o.b.b
x=y._
x=new E.bvn(v,B.a([new E.Nb(B.d(e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.lgE(d,r,e),B.b6(S.cW,u,u,u,u,u,u,u,u,u,u,u,u,u),!1)],x),B.a([new E.Nb(B.d(new D.e(d.a.c.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.lgF(d,r),B.b6(A9.nk,u,u,u,u,u,u,u,u,u,u,u,u,u),!0)],x),new G.ax(t,y.O))
o=x}o=B.a([H.R(o,1)],y.p)
x=d.a.c
if(x.e){t=T.fI(x.d,s).a.k(0,t)
o.push(new B.n(C.bG,E.n7A(new A.lgG(d,e),D.aW(p,d.a.c.b.b),t),u))}else{s=x.b.b
p=new D.e(s).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
o.push(A.oza(d,r,p+(s===F.ao?"\u060c ":" \xb7 ")+t))}return new B.aA(q.a.c,!0,H.C(o,C.h,u,C.b,C.j,0,u,u),u)},
bq2(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bq2=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cG(),$async$bq2)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bq2,w)},
nPQ(d,e){return A.bq2(d,e,new A.lgb(d,e))},
nPK(d,e){var x,w,v,u=e.gf9(e)&&J.n9(d.a.c.z.a[3],new A.lag(e)).cK(0,new A.lah()),t=d.a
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
return B.a([new B.bne([!1,S.cW,x,new A.lai(d,e,u)]),new B.bne([!1,AS.v5,new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.laj(d,e)]),new B.bne([!0,A9.nk,new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.lak(d,e)])],y.q)},
ejo(d,e){var x=0,w=B.ar(y.H),v,u,t,s,r,q,p
var $async$ejo=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:p=d.c
p.toString
v=d.a.c.b.b
u=new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
v=new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen")
t=B.a([],y.d)
for(s=y.P,r=0;r<3;++r){q=F.bh[r]
t.push(new E.QX(new B.N(D.aW(q.b,d.a.c.b.b),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),q.a,s))}x=2
return B.ae(E.o4F(t,v,p,u,y.N),$async$ejo)
case 2:q=g
x=q!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bq2(d,e,new A.lfP(d,e,q)),$async$ejo)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ejo,w)},
oza(d,e,f){var x,w,v,u,t,s,r=null,q=B.a([],y.V)
for(x=A.nPK(d,e),w=0;w<3;++w){v=x[w].a
u=v[2]
t=v[1]
s=v[0]
q.push(new E.CS(new B.N(u,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),v[3],new B.c4(t,r,r,r,r,r,r,r,r,r,r,r,r,r),s))}return E.nrO(!0,new A.l9K(f),q,f)},
ldq(d){return A.ozA(d)},
ozA(d){var x=0,w=B.ar(y.H),v,u,t
var $async$ldq=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u={}
t=d.a.c.c
u.a=t.a
u.b=t.d
u.c=t.e
u.d=t.b
v=d.c
v.toString
x=2
return B.ae(A.nkm(v,new A.lel(u,d),y.H),$async$ldq)
case 2:return B.ap(null,w)}})
return B.aq($async$ldq,w)},
ozR(d){return new A.leR(d)},
nkm(d,e,f){if(B.a2(d,C.aa,y.w).w.a.a<600)return E.n_Q(e,d,f)
return E.exi(new A.mc1(e),d,f)},
oCm(d){var x=d.a.c,w=x.w
x=d.a_u(new D.e(x.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"))
return A.aYv(d.aDz(new A.lCR(w,d)),null,x)},
nQQ(d){var x=null,w=d.a.c.b.b,v=w===F.ao,u=E.eEq(B.b6(v?A0.mX:Y.nm,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lBq(d),new D.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),t=H.R(new B.n(C.cH,new G.a5(new A.lBr(d),x),x),1)
return H.C(B.a([u,t,E.eEq(B.b6(v?Y.nm:A0.mX,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lBs(d),new D.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,0,x,x)},
oC4(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.ml(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gS()
x=(a0==null?C.w:a0).Z(1)>=1.6
if(a2.length===0)return E.afF(C.aC,d,d,N.Ek,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pt(a1,a4)
w=B.a([],y.Q)
for(v=a3.a.c.nj(a1),u=v.length,t=y.p,s=0;s<v.length;v.length===u||(0,B.H)(v),++s){r=v[s]
q=new D.e(a3.a.c.b.b).ni(r)
p=a3.a.c
p=new D.e(p.b.b).aX(p.hq(a1)[B.b5(r)-1])
o=B.a([],t)
for(n=C.d.gaN(a2),m=new B.mc(n,new A.lBi(r));m.B();){l=n.gF()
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
o.push(new E.Ea(new B.N(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(k+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d,j,d,d,!1,d,I.euu,d))}w.push(new E.N6(new B.N(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,r,d))}return E.nrD(w,a0,AW.dF,!0,new A.lBj(a3,a1),y.k)},
lBw(d){var x=0,w=B.ar(y.H),v,u
var $async$lBw=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=d.c
u.toString
x=2
return B.ae(A.nkm(u,new A.lBy(d),y.y),$async$lBw)
case 2:v=f
u=d.c
if(u!=null&&v===!0)E.n_T(u,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)
return B.ap(null,w)}})
return B.aq($async$lBw,w)},
nQS(d){return new A.lBL(d)},
oCh(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0="Fieldwork Studio",a1="Erscheinungsbild",a2="System",a3="Standard",a4="Weekly target",a5="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a6="Wochenziel",a7=a9.a.c.b,a8=a9.c
a8.toString
x=E.cg(a8)
if(x==null)x=$.cb()
a8=a9.a.c.b.b
w=D.aW(C.d.gai(F.bS).b,a8)
a8=a9.a_u(new D.e(a9.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"))
v=x.a
u=x.b
t=v.ax
s=y.p
v=E.buV(B.h(B.a([B.d(new D.e(a9.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto").toUpperCase(),d,d,d,d,d,d,d,d,d,u.r.u(t),d,d,d,d,d),B.d(w,d,d,d,d,d,d,d,d,d,u.b.u(t),d,d,d,d,d),B.d(new D.e(a9.a.c.b.b).j(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),d,d,d,d,d,d,d,d,d,u.d.u(t),d,d,d,d,d)],s),C.v,d,C.b,C.j,6,C.c),v.at,d,!0,d,C.br,d)
t=a9.a.c.b.b
u=B.d(new D.e(t).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
r=B.d("Stint",d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
u=B.h(B.a([v,E.QT(B.a([E.CR(d,d,!1,d,d,B.d(new D.e(t).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r,d,d)],s),u,d),new B.a7(C.F,d,d,E.kK(B.d(new D.e(a9.a.c.b.b).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),AH.G6,!0,d,new A.lCk(a9)),d)],s),C.k,d,C.b,C.j,16,C.c)
r=a9.a.c.b.b
t=E.cv4(B.d(new D.e(r).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
v=new D.e(r).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de",a1)
r=new D.e(r).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de",a1)
q=a7.a
p=B.a([],y.c)
for(o=y.F,n=0;n<3;++n){m=L.ix[n]
l=new D.e(a9.a.c.b.b)
p.push(new E.Kh(m,new B.N([l.j(a2,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",a2),l.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),l.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][m.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o))}v=E.aYt(E.n7G(new A.lCl(a7),p,r,q,y.h),!0,d,d,v,!1)
r=a9.a.c.b.b
q=new D.e(r).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
p=a7.d
if(p==null)p=0
o=y.J
r=B.a([new E.qq(0,B.d(new D.e(r).j(a2,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",a2),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o)],y.aZ)
l=y.i
k=B.cu([1,1.5,2],l)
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
r.push(new E.qq(i,new B.N(h.j(f,g+"\u066a",f,g+"\xa0%"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o))}r=E.aYx(d,r,q,new A.lCm(a7),p,l)
q=new D.e(a9.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
p=a7.b
o=B.a([],y.a)
for(l=y.Y,n=0;n<4;++n){e=F.i9[n]
o.push(new E.qq(e,new B.N(e.c,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),l))}q=E.aYx(d,o,q,new A.lCn(a7),p,y.aa)
p=a9.a
o=p.c.b.b
l=new D.e(o).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte")
p=p.d
k=y.u
k=B.a([new E.qq(R.xD,B.d(new D.e(o).j(a3,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a3),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k),new E.qq(V.o8,B.d(new D.e(o).j("Comfortable","\u0645\u0631\u064a\u062d\u0629","\u3086\u3063\u305f\u308a","Komfortabel"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k),new E.qq(R.i_,B.d(new D.e(o).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k)],y.Z)
o=a9.a
p=E.aYx(d,k,l,o.e,p,y.by)
o=o.c.b.b
l=new D.e(o).j(a4,a5,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a6)
k=a7.e
return A.aYv(new A.bij(!0,u,B.h(B.a([t,v,r,q,p,E.aYt(E.nrY(new A.lCp(a9),5,60,5,new A.lCq(a7),new D.e(o).j(a4,a5,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a6),k/60),!0,d,d,l,!1)],s),C.k,d,C.b,C.j,16,C.c),d),d,a8)},
ni_(d,e){var x=e.a===C.I?0.17:0.05
x=B.z(e.r,e.w,x)
x.toString
return x},
oEh(d){var x,w=d.c
w.toString
x=E.cg(w)
if(x==null)x=$.cb()
w=d.cr3(new D.e(d.a.c.b.b).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),!0)
return A.aYv(d.aDz(new A.lO4(d,x)),null,w)},
oDb(d,e){var x,w,v,u,t,s,r,q=null,p="Running timer",o="\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644",n="Timer l\xe4uft",m=d.c
m.toString
x=E.cg(m)
if(x==null)x=$.cb()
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
m=B.a2(m,C.aa,y.w).w.a.a/3}r=new B.t(new B.D(0,m,0,1/0),A_.cK(C.K,E.n7K(B.d(new D.e(d.a.c.b.b).j(p,o,"\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d",n),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),N.bgV),Z.aB),Au.kR)}else r=q
m=B.a([w,v],y.s)
if(t)m.push(new D.e(d.a.c.b.b).j(p,o,"\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d",n))
return P.bB(q,!1,new A.lFD(e,w,s,r,v,x.a,d),e.y,q,!0,q,!0,q,q,!1,new G.ax("plan-"+u,y.O),!0,C.r,!1,q,q,q,new A.lFE(d,e),q,M.em,!1,q,C.d.aC(m,", "),q,q,q,q)},
oDH(a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1="action-first",a2=a3.c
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
l=B.aL(new B.aV(o,new A.lJ7(v),m),m.l("b7.E"))
o=a3.a
if(t){m=o.c
k=new D.e(m.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln")}else{m=o.c
k=new D.e(m.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")}j=new A.lJc(a3,k,l,x,w)
i=new A.lJ9(n,a3,v,w,r)
h=B.b9(new E.nz(E.fT(a0,r,a0,a0,a0,a0,t?r:q,C.E,r,a0,a0,a0,C.E,a0,a0,C.n,0),a0,a0,As.nz),12,a0)
m=m.b
if(t){o.toString
o=new D.e(m.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")}else{o.toString
o=new D.e(m.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")}m=y.p
g=H.C(B.a([h,H.R(B.d(o.toUpperCase(),At.m8,a0,a0,a0,a0,a0,a0,a0,a0,w.r.u(r),a0,a0,a0,a0,a0),1)],m),C.h,a0,C.b,C.j,8,a0,a0)
o=a3.a
if(a2)f=i.$1(o.c.a.e.$0())
else{a2=o.c.jw(C.eJ)
f=O.lm(new A.lJ8(i),a3.a.c.a.e.$0(),a2,y.k)}a2=new A.lJa(a3,x,w)
o=t?"action-last":a1
e=a2.$4$primary(o,k,l.length===0?a0:j,s)
o=a3.a.c
d=a2.$4$primary(a1,new D.e(o.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),o.goq(),!0)
if(t){a2=a3.a.c.b.b
a2=D.aW(u.b,a2)}else{a2=a3.a
if(n==null)a2=new D.e(a2.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
else{a2=a2.c.b.b
a2=D.aW(n.a[4],a2)}}a2=B.a([g,f,B.d(a2,L.jh,a0,a0,a0,a0,a0,a0,a0,a0,w.c.u(r),a0,a0,a0,a0,a0)],m)
if(t){o=a3.a.c.c4(u.d)
o=B.jF(o," ","\xa0")
j=a3.a.c.b.b
i=j===F.ao?"\u060c ":" \xb7 "
a2.push(B.d(o+i+new D.e(j).oo(v.a),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))}else if(n!=null){o=a3.a.c
j=o.b.b
i=new D.e(j).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt")
j=j===F.ao?"\u060c ":" \xb7 "
a2.push(B.d(i+j+o.cX(n.a[3]),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))}if(s&&l.length===0)a2.push(B.d(new D.e(a3.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))
a2=B.a([A.nR6(a3,"timer-well",E.buV(B.h(a2,C.k,a0,C.b,C.j,6,C.c),q,a0,!0,a0,a0,a0))],m)
if(s)a2.push(e)
else a2.push(Ar.tr(d,a0,a0,a0,e,8))
return B.h(a2,C.k,L.iN,C.cU,C.j,16,C.c)},
nR6(d,e,f){var x,w=d.c
w.toString
w=E.cg(w)
x=(w==null?$.cb():w).w.a
return new B.n(new B.af(0,0,x.a,x.b),f,new G.ax("today-"+e,y.O))},
nR4(d,e,f,g,h,i){var x,w=null,v=d.c
v.toString
v=E.cg(v)
x=(v==null?$.cb():v).a
return A.nR6(d,e,P.bB(w,!1,new A.lFJ(i,x,A.ni_(d,x),h),w,w,!0,w,!0,w,w,!1,w,!0,C.r,!1,w,w,w,g,w,M.ad,!1,w,f,w,w,w,w))},
oDW(d,e){var x,w,v,u,t,s=d.c
s.toString
x=E.cg(s)
if(x==null)x=$.cb()
w=x.b
v=d.a.c.hq(e)
u=C.d.bT(v,new A.lKc())
s=B.a([],y.bJ)
for(t=0;t<7;++t)s.push(B.U(B.an(e),B.aw(e),B.aG(e)+t,0,0,0,0))
return new G.a5(new A.lKd(s,d,v,u,x.a.d,w,new A.lKe(d,w),e),null)},
nLs(d,e){var x=B.S(d,C.z)
x=x==null?null:x.gS()
return e>=780*C.i.G((x==null?C.w:x).Z(1),1,1.4)},
mYU(d){var x=0,w=B.ar(y.l),v
var $async$mYU=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.nZS(),$async$mYU)
case 3:v=new A.bRi(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mYU,w)},
c_T:function c_T(d,e,f){this.c=d
this.d=e
this.a=f},
c0a:function c0a(){var _=this
_.e=_.d=$
_.c=_.a=null},
iEM:function iEM(d){this.a=d},
iEN:function iEN(d){this.a=d},
iFl:function iFl(d){this.a=d},
iFm:function iFm(d){this.a=d},
iKj:function iKj(d,e){this.a=d
this.b=e},
iJX:function iJX(d,e,f){this.a=d
this.b=e
this.c=f},
iI2:function iI2(d){this.a=d},
iHS:function iHS(d){this.a=d},
iHT:function iHT(d,e){this.a=d
this.b=e},
iHU:function iHU(d,e){this.a=d
this.b=e},
iI1:function iI1(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iFU:function iFU(d,e){this.a=d
this.b=e},
iFV:function iFV(d,e){this.a=d
this.b=e},
iHV:function iHV(d,e){this.a=d
this.b=e},
iHW:function iHW(d,e){this.a=d
this.b=e},
iHX:function iHX(d,e){this.a=d
this.b=e},
iHY:function iHY(d,e){this.a=d
this.b=e},
iHZ:function iHZ(d,e){this.a=d
this.b=e},
iI_:function iI_(d,e){this.a=d
this.b=e},
du_:function du_(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ck6:function ck6(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
lyc:function lyc(d,e){this.a=d
this.b=e},
lyb:function lyb(d,e){this.a=d
this.b=e},
lya:function lya(d,e){this.a=d
this.b=e},
ly8:function ly8(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
ly6:function ly6(d){this.a=d},
ly7:function ly7(d,e,f){this.a=d
this.b=e
this.c=f},
ly5:function ly5(d,e,f){this.a=d
this.b=e
this.c=f},
ly9:function ly9(d,e){this.a=d
this.b=e},
kfW:function kfW(d){this.a=d},
llZ:function llZ(d){this.a=d},
llY:function llY(d){this.a=d},
llu:function llu(d){this.a=d},
llf:function llf(d){this.a=d},
ll1:function ll1(d){this.a=d},
lkJ:function lkJ(d){this.a=d},
lkI:function lkI(d,e){this.a=d
this.b=e},
lkG:function lkG(){},
lkE:function lkE(d,e){this.a=d
this.b=e},
lkH:function lkH(d){this.a=d},
ljB:function ljB(d){this.a=d},
ljC:function ljC(d,e){this.a=d
this.b=e},
ljx:function ljx(d){this.a=d},
ljn:function ljn(d){this.a=d},
lhK:function lhK(d){this.a=d},
ljp:function ljp(d){this.a=d},
ljq:function ljq(d){this.a=d},
lhJ:function lhJ(){},
ljr:function ljr(d,e){this.a=d
this.b=e},
lhI:function lhI(d){this.a=d},
ljs:function ljs(d,e){this.a=d
this.b=e},
lhH:function lhH(d){this.a=d},
ljt:function ljt(d,e,f){this.a=d
this.b=e
this.c=f},
lat:function lat(d){this.a=d},
leY:function leY(d){this.a=d},
lgq:function lgq(){},
lgD:function lgD(d,e){this.a=d
this.b=e},
lgE:function lgE(d,e,f){this.a=d
this.b=e
this.c=f},
lgC:function lgC(d,e,f){this.a=d
this.b=e
this.c=f},
lgF:function lgF(d,e){this.a=d
this.b=e},
lgG:function lgG(d,e){this.a=d
this.b=e},
lgb:function lgb(d,e){this.a=d
this.b=e},
lg_:function lg_(d,e){this.a=d
this.b=e},
lag:function lag(d){this.a=d},
lah:function lah(){},
lai:function lai(d,e,f){this.a=d
this.b=e
this.c=f},
la8:function la8(d,e,f){this.a=d
this.b=e
this.c=f},
laj:function laj(d,e){this.a=d
this.b=e},
lak:function lak(d,e){this.a=d
this.b=e},
lfP:function lfP(d,e,f){this.a=d
this.b=e
this.c=f},
l9K:function l9K(d){this.a=d},
leR:function leR(d){this.a=d},
lel:function lel(d,e){this.a=d
this.b=e},
lef:function lef(d){this.a=d},
lee:function lee(d,e){this.a=d
this.b=e},
ldY:function ldY(d,e){this.a=d
this.b=e},
ldG:function ldG(d,e){this.a=d
this.b=e},
ldZ:function ldZ(d,e){this.a=d
this.b=e},
ldF:function ldF(d,e){this.a=d
this.b=e},
le_:function le_(d,e){this.a=d
this.b=e},
ldE:function ldE(d,e){this.a=d
this.b=e},
le0:function le0(d,e){this.a=d
this.b=e},
ldD:function ldD(d,e){this.a=d
this.b=e},
le2:function le2(d,e,f){this.a=d
this.b=e
this.c=f},
ldC:function ldC(d){this.a=d},
le3:function le3(d,e){this.a=d
this.b=e},
mc1:function mc1(d){this.a=d},
lCR:function lCR(d,e){this.a=d
this.b=e},
lCK:function lCK(d,e){this.a=d
this.b=e},
lCH:function lCH(d){this.a=d},
lBq:function lBq(d){this.a=d},
lBr:function lBr(d){this.a=d},
lBp:function lBp(){},
lBs:function lBs(d){this.a=d},
lBj:function lBj(d,e){this.a=d
this.b=e},
lBi:function lBi(d){this.a=d},
lBL:function lBL(d){this.a=d},
lBy:function lBy(d){this.a=d},
lBx:function lBx(d){this.a=d},
lCk:function lCk(d){this.a=d},
lCl:function lCl(d){this.a=d},
lC2:function lC2(d,e){this.a=d
this.b=e},
lCm:function lCm(d){this.a=d},
lC1:function lC1(d,e){this.a=d
this.b=e},
lCn:function lCn(d){this.a=d},
lC0:function lC0(d,e){this.a=d
this.b=e},
lCp:function lCp(d){this.a=d},
lCq:function lCq(d){this.a=d},
lC_:function lC_(d,e){this.a=d
this.b=e},
c0l:function c0l(d,e){this.c=d
this.a=e},
dvq:function dvq(){this.d=$
this.c=this.a=null},
iOv:function iOv(d){this.a=d},
iO2:function iO2(d){this.a=d},
iNw:function iNw(d,e){this.a=d
this.b=e},
iO3:function iO3(d){this.a=d},
iNu:function iNu(d,e){this.a=d
this.b=e},
iO5:function iO5(d){this.a=d},
iNt:function iNt(d,e){this.a=d
this.b=e},
iO6:function iO6(d,e,f){this.a=d
this.b=e
this.c=f},
lO4:function lO4(d,e){this.a=d
this.b=e},
lN5:function lN5(d,e){this.a=d
this.b=e},
lMG:function lMG(){},
lMH:function lMH(d){this.a=d},
lMI:function lMI(d,e){this.a=d
this.b=e},
lMJ:function lMJ(d){this.a=d},
lNs:function lNs(){},
lFE:function lFE(d,e){this.a=d
this.b=e},
lFD:function lFD(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lJ7:function lJ7(d){this.a=d},
lJc:function lJc(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJk:function lJk(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJj:function lJj(d){this.a=d},
lJi:function lJi(d){this.a=d},
lJf:function lJf(d,e){this.a=d
this.b=e},
lJd:function lJd(d,e,f){this.a=d
this.b=e
this.c=f},
lJg:function lJg(d){this.a=d},
lJh:function lJh(d){this.a=d},
lJe:function lJe(d,e){this.a=d
this.b=e},
lJ9:function lJ9(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJ8:function lJ8(d){this.a=d},
lJa:function lJa(d,e,f){this.a=d
this.b=e
this.c=f},
lJb:function lJb(d,e){this.a=d
this.b=e},
lFJ:function lFJ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lKc:function lKc(){},
lKe:function lKe(d,e){this.a=d
this.b=e},
lKf:function lKf(d,e){this.a=d
this.b=e},
lKd:function lKd(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
lKb:function lKb(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
bhD:function bhD(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
cie:function cie(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
bpr:function bpr(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
kRC:function kRC(){},
kRx:function kRx(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
kRv:function kRv(d){this.a=d},
kRw:function kRw(d){this.a=d},
kRB:function kRB(d){this.a=d},
kRy:function kRy(d){this.a=d},
kRz:function kRz(d){this.a=d},
kRA:function kRA(d){this.a=d},
kRF:function kRF(d){this.a=d},
kRE:function kRE(d){this.a=d},
kRD:function kRD(d,e){this.a=d
this.b=e},
kRu:function kRu(d){this.a=d},
kRr:function kRr(d){this.a=d},
kRt:function kRt(){},
kRs:function kRs(d){this.a=d},
kRG:function kRG(d){this.a=d},
bij:function bij(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ijb:function ijb(d){this.a=d},
bRi:function bRi(d,e){this.c=d
this.a=e},
d8M:function d8M(d){var _=this
_.d=$
_.e=d
_.f=!1
_.c=_.a=null},
hIK:function hIK(d){this.a=d},
hIW:function hIW(d,e){this.a=d
this.b=e},
hIp:function hIp(d,e){this.a=d
this.b=e},
hIh:function hIh(d,e,f){this.a=d
this.b=e
this.c=f},
hIo:function hIo(d,e){this.a=d
this.b=e},
hI4:function hI4(d){this.a=d},
hI5:function hI5(d){this.a=d},
doX:function doX(){},
ir4:function ir4(d){this.a=d},
edP:function edP(d){this.a=d},
aYv(d,e,f){return new E.QW(d,f,e,null)},
n7I(d,e,f,g,h,i,j){return new E.QY(g,i,j,d,h,!0,e,null,null,f,null)}},I,E,N,A0,A1,Ab,AK,AL,Ac,AM,AN,AO,AP,AQ,AR,AS,AT,AU,V,AV,AW,R,W,X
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
L=c[989]
Al=c[306]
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
Aq=c[355]
Ar=c[178]
U=c[210]
As=c[1018]
At=c[1019]
P=c[347]
A5=c[749]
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
M=c[364]
H=c[359]
AD=c[209]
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
A.cu9.prototype={
h(d){var x,w,v=E.cg(d)
if(v==null)v=$.cb()
x=y.L
v=E.zh(new Al.w(B.a([null,v.dx],x),C.n),C.DD)
w=E.cg(d)
return new B.u(v.a,null,new E.aTq(this.e,!1,this.d,B.a([null,(w==null?$.cb():w).dx],x),new A.eCN(this),null),null)}}
A.cv0.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.cg(d)
if(h==null)h=$.cb()
x=B.a2(d,C.aa,y.w).w.a.a
w=j.r
v=w.length===0
u=!v&&x<600&&j.d
t=G.AM(B.J(i,i,i,j.c,!0,i,i,i,i,i,!1,i,!0,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,C.o,i),d,u,!1,!1,!1)
s=B.a([],y.p)
s.push(H.R(t,1))
r=B.h(s,C.k,i,C.b,C.j,0,C.c)
if(v)return new B.aA(h.a.b,!0,r,i)
v=E.cg(d)
v=E.rn((v==null?$.cb():v).ay.d)
s=E.cg(d)
s=E.rn((s==null?$.cb():s).ay.d)
if(x<600)q=M.bl
else q=x<1024?M.cx:M.bM
p=B.a([],y.T)
for(o=w.length,n=0;n<w.length;w.length===o||(0,B.H)(w),++n){m=w[n]
l=m.c
k=E.n5(l)
if(k==null)k=""
p.push(new P.dU(k,m.a,l,!0,m))}return new B.aA(h.a.b,!0,AI.us(r,E.o3h(),p,!1,q,i,i,E.ns_(j.y,i),new P.ch(v.a,s.b),j.x,j.w,j.d),i)}}
A.c_T.prototype={
p(){return new A.c0a()}}
A.c0a.prototype={
ged(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new H.cD(new B.dE(w,C.cK,C.bF),$.a4())}return v},
giQ(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new H.cD(new B.dE(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.ged(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giQ()
x.k1$=w
x.id$=0
this.R()},
cit(){var x=this,w=null,v=x.a
if(v.c.a.c.jG(v.d).length===0)return E.afF(C.aC,w,w,N.Ek,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.qK(v.c.a.c,v.d,new A.iEM(x),new A.iEN(x),L.lu,w)},
b60(){return new AD.t8(new A.iFl(this),new A.iFm(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cG(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bw(new A.iKj(this,d),null,this.a.c.a.c,null)}}
A.du_.prototype={
h(d){var x=this.d.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),w=this.c,v=w.b,u=B.U(2020,1,1,0,0,0,0),t=B.U(2040,12,31,0,0,0,0)
return E.nrL($.dn(),this.e,u,x,t,w.gqG(),v.f)}}
A.ck6.prototype={
h(d){var x,w=this,v=null,u=B.d(w.c,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),t=B.S(d,C.z)
t=t==null?v:t.gS()
t=(t==null?C.w:t).Z(1)>=1.6?B.d(w.e.fO(w.d),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v):v
x=B.S(d,C.z)
x=x==null?v:x.gS()
x=(x==null?C.w:x).Z(1)>=1.6?v:w.e.fO(w.d)
return E.CR(v,new A.lyc(w,d),!1,v,v,t,u,v,x)}}
A.c0l.prototype={
p(){return new A.dvq()}}
A.dvq.prototype={
gc0(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dn()
v=O.uj(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc0()
x.k1$=$.a4()
x.id$=0
this.R()},
h(d){return new B.bw(new A.iOv(this),null,this.gc0(),null)}}
A.bhD.prototype={
h(d){var x=B.bT([1,new Av.wF(this.e)],y.S,y.bA)
return A6.lT(null,B.a([new A6.fu(null,null,B.a([this.c,C.an,this.d],y.p))],y.aY),x,A7.dC,A7.fE)}}
A.cie.prototype={
p(){var x=null,w=y.z
return new A.bpr(new B.al(x,y.r),new H.cD(K.bw,$.a4()),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.bpr.prototype={
gfi(){var x=this.d
return x===$?this.d=Ak.zK(new A.kRC()):x},
m(){var x=this.f
x.k1$=$.a4()
x.id$=0
this.R()},
csD(d,e,f,g){var x=this.c
x.toString
return E.exi(new A.kRx(d,null,f,e,!0),x,y.y)},
cG(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cG=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghU())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.exi(new A.kRB(r),p,y.y),$async$cG)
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
w=(w==null?null:w.ghU())===!0&&x.a.c.jz()}else w=v
else w=v
else w=v
if(w){An.wr()
w=x.gfi()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.n_T(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
ec(){var x=0,w=B.ar(y.H),v=this,u
var $async$ec=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(F.bj),$async$ec)
case 2:if(v.c!=null&&v.a.c.r===F.bj){u=v.a.c
u.fe(F.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ec,w)},
i6(){var x=0,w=B.ar(y.H),v,u=this,t,s
var $async$i6=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:s=u.a.c
if(!s.f||u.r||s.CW!=null){x=1
break}s=u.c
s.toString
x=3
return B.ae(E.exi(new A.kRF(u),s,y.g),$async$i6)
case 3:t=e
if(u.c!=null)if(t!=null)t.b.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$i6,w)},
ays(d,e,f){var x,w,v,u,t,s=this,r=null,q="Commands",p=B.d(d,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),o=B.a([],y.p)
if(e){x=s.a.c
o.push(A.eCM(AK.v9,x.gdU(),new D.e(x.b.b).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")))}if(f)o.push(A.eCM(AL.C9,s.giq(),new D.e(s.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")))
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
o.push(new G.cp(w.a.a/v>=240?new B.n(C.bG,E.eD5(B.d(new D.e(t.c.b.b).j(q,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,u),r):A.eCM(Ac.k4,u,new D.e(t.c.b.b).j(q,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")),x))
return E.eCL(o,r,p)},
a_u(d){return this.ays(d,!1,!1)},
ayr(d,e){return this.ays(d,e,!1)},
cr3(d,e){return this.ays(d,!1,e)},
h(d){return new B.bw(new A.kRu(this),null,this.a.c,null)},
aDz(d){var x,w,v,u=null,t=this.a.c
switch(t.y.a){case 1:t=d.$0()
break
case 0:t=B.J(u,u,u,I.cdm,!1,u,u,u,u,u,!1,u,!1,u,u,u,u,u,u,u,u,u,u,u,u,u,new D.e(t.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen"),u,u,!0,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.o,u)
break
case 2:x=t.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=this.c
v.toString
w=E.afF(B.a([E.N5(!1,B.d(P.T(v).ghR(),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,t.gdU())],y.p),u,x,N.ajy,w)
t=w
break
default:t=u}return t},
aGx(d){var x,w,v,u,t,s=this,r="Hours logged",q="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",p="Erfasste Stunden",o=B.a([],y.s)
for(x=0;x<7;++x){w=s.a.c.b.b
v=B.U(B.an(d),B.aw(d),B.aG(d)+x,0,0,0,0)
o.push(w===F.ao?F.cd[B.b5(v)-1]:new D.e(w).gcr()[B.b5(v)-1])}w=new D.e(s.a.c.b.b).j(r,q,"\u8a18\u9332\u3057\u305f\u6642\u9593",p)
v=B.a([],y.cw)
for(u=s.a.c.hq(d),t=0;t<7;++t)v.push(u[t]/60)
u=s.c
u.toString
u=E.cg(u)
w=B.a([new E.CU(w,v,(u==null?$.cb():u).a.d)],y.bO)
v=new D.e(s.a.c.b.b).j(r,q,"\u8a18\u9332\u3057\u305f\u6642\u9593",p)
u=s.c
u.toString
u=B.S(u,C.z)
u=u==null?null:u.gS()
return E.nrF(132+56*C.i.G((u==null?C.w:u).Z(1)-1,0,1),o,v,w,new Af.r9("","",null,new A.kRG(s)))}}
A.bij.prototype={
h(d){return new G.a5(new A.ijb(this),null)}}
A.bRi.prototype={
p(){return new A.d8M(new B.al(null,y.K))}}
A.d8M.prototype={
gw9(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oG()
w=O.uz(x,v.a.c,$.oaE())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gw9().m()
this.R()},
h(d){return new B.bw(new A.hIK(this),null,this.gw9().b,null)}}
A.doX.prototype={
n5(d){return C.d.cg(L.ia,new A.ir4(d))},
is(d){var x=d.gft()==="en"?N.ajF:new A.edP(new D.e(AV.hpp(d.gft())))
return new B.hU(x,y.ak)},
mQ(d){return!1}}
A.edP.prototype={
a30(d){var x=this.a,w=d===1,v=w?"1 row":""+d+" rows",u=x.dI(d),t=""+d
w=w?"1 Zeile":t+" Zeilen"
return x.j(v,"\u0639\u062f\u062f \u0627\u0644\u0635\u0641\u0648\u0641: "+u,t+"\u884c",w)}}
var z=a.updateTypes(["~(k0)","A(ha)","N9(c)","bX<~>()","a2n(c)","a5()","afA(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","b8(c,cD,~()?)","zG<~>(fD)","a5(c,b?)","kb<l>(c,D)","afB<~>(b(c))","QW(c)","d6(c,f,A,w)","ka<a8?>(c,b?)","afz(c,~(),A)","~(el)","~(ek)","eI(c,D)","~(en)","~(ef)","l(r,ff)","aYu(c,iF<aX>)","Ea(c,Y<V>,b?)","~(bV)","ho(c,b?)","nz(c,b?)","CT(c,bV,Y<V>)","nz(c,Y<V>,b?)","b(l,l,l,vL)","~()","a2s(b)","bw(c,e0)","~(FT)","l(r,l,ff)","afx(c,b?)","HW(dC)","~(ra)","~(eS)"])
A.eCN.prototype={
$4(d,e,f,g){var x=null,w=g.gaq()
if(w==null)w=24
return B.Q(B.bs(this.a.c,new B.bb(w,x,x,x,x,e,x,x,x)),x,x)},
$S:z+13}
A.iEM.prototype={
$2(d,e){var x=null,w=this.a.c
w.toString
w=E.cg(w)
return B.d(e,x,x,x,x,x,x,x,x,x,(w==null?$.cb():w).b.f,C.a1,x,x,x,x)},
$S:59}
A.iEN.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?M.cf:M.f_
x=v.cX(x)
v=t[0]
return E.odQ(null,e.c,x,w,t[3],u,v)},
$S:z+6}
A.iFl.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iFm.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return H.C(B.a([H.R(E.Nc(x,!1,e,x,!0,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.eEq(Ah.qc,f,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,12,x,x)},
$S:z+7}
A.iKj.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bw(new A.iJX(x,v,this.b),null,v,null)},
$S:12}
A.iJX.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2="Erledigt",a3="Reminder",a4="Erinnerung",a5=this.a,a6=this.b,a7=a5.a.c.a.c.jG(a6.b.a),a8=a5.a.c.a.c.x===F.h8,a9=B.a2(this.c,C.aa,y.w).w.a.a>=600,b0=a6.b,b1=a6.c?a6.jl(new D.e(a5.a.c.a.c.b.b)):C.dE,b2=a5.a,b3=b2.c.a.c.b.b,b4=B.d(new D.e(b3).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
b3=E.eCL(C.aC,A.eCM(B.b6(b3===F.ao?A0.mX:Y.nm,h,h,h,h,h,h,h,h,h,h,h,h,h),a5.giw(),new D.e(b3).j("Back","\u0631\u062c\u0648\u0639","\u623b\u308b","Zur\xfcck")),b4)
if(a8){b4=a9?h:a5.b60()
x=b4
b4=b2
b2=x}else{b2=a6.ghU()?a5.a.c.gia():h
b4=a5.a
b2=E.N5(!1,B.d(new D.e(b4.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,h,b2)}b4=b4.c.a.c
w=b4.x
b4=b4.b.b
v=y.p
b4=B.a([E.n7J(new A.iHS(a5),w.a,B.a([B.d(new D.e(b4).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new D.e(b4).pJ(a7.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a8){a6=B.a([a5.cit()],v)
if(a9)a6.push(a5.b60())
C.d.D(b4,a6)}else{w=E.n7K(B.d(b0.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),N.ajz)
u=new D.e(a5.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.Nc(h,!1,a5.ged(),h,!0,b1.v(0,"title"),h,h,h,h,h,h,h,h,u,1,h,!1,new A.iHT(a5,a6),h,h,h,h,h,h,h)
t=new D.e(a5.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.Nc(h,!1,a5.giQ(),h,!0,h,h,h,h,h,h,h,h,h,t,5,3,!1,new A.iHU(a5,a6),h,h,h,h,h,h,h)
s=a5.a.c.a.c.b.b
r=b1.v(0,"due")
q=new D.e(a5.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e)
p=b1.v(0,"estimate")
o=a5.a.c.a.c.b.b
q=E.aYt(new B.a7(C.F,h,h,E.ns3(480,5,new A.iHV(a6,b0),new D.e(o).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),b0.r),h),!0,p,h,q,!1)
p=new D.e(o).j(d,a0,"\u512a\u5148\u5ea6",a1)
o=new D.e(o).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.G)
for(m=y.X,l=0;l<3;++l){k=L.j5[l]
j=new D.e(a5.a.c.a.c.b.b)
n.push(new E.Kh(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}p=E.aYt(E.n7G(new A.iHW(a6,b0),n,o,b0.w,y.W),!0,h,h,p,!1)
o=new D.e(a5.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
n=B.a([],v)
for(m=b0.x.a,l=0;l<3;++l){i=F.hR[l]
j=new D.e(a5.a.c.a.c.b.b)
n.push(new E.buZ(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iHX(a6,i),h,h))}o=E.aYt(Aa.i3(n,K.av,8,8),!0,h,h,o,!1)
n=a5.a.c.a.c.b.b
m=b0.z
n=B.a([E.CR(h,h,!1,h,h,h,B.d(new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),E.n7A(new A.iHY(a6,b0),new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),b0.y),h),E.CR(h,h,!1,h,h,h,B.d(new D.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),E.ns5(new A.iHZ(a6,b0),new D.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),m),h)],v)
if(m){m=a5.a.c.a.c.b.b
n.push(new A.ck6(new D.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b0.Q,new D.e(m),new A.iI_(a6,b0),h))}C.d.D(b4,B.a([new B.a7(C.F,h,h,w,h),u,t,new G.a5(new A.iI1(a5,b0,b1,a6),h),new A.du_(a6,new D.e(s),r,h),q,p,o,E.QT(n,h,h)],v))}return H.pL(!1,A.aYv(B.h(b4,C.k,h,C.b,C.j,16,C.c),b2,b3),new A.iI2(a5),y.cM)},
$S:z+14}
A.iI2.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iHS.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=AU.lo[d]
x.W()
return null},
$S:2}
A.iHT.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iHU.prototype={
$1(d){return this.b.oP(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iI1.prototype={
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
u=E.n7C(k.a.c.a.c.gkX(),l,r.v(0,"project"),l,x,new A.iFU(q,s),u,s.d,p)
x=k.a.c.a.c.b.b
o=new D.e(x).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=new D.e(x).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
x=new D.e(x).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder")
v=B.a([],v)
for(t=0;t<5;++t)v.push(F.bS[t].a)
return H.bc(K.L,B.a([new B.u(j,l,u,l),new B.u(j,l,E.n7C(k.a.c.a.c.gkU(),x,r.v(0,"assignee"),n,o,new A.iFV(q,s),v,s.e,p),l)],y.p),K.av,C.y,K.L,16,16,l)},
$S:z+18}
A.iFU.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:1}
A.iFV.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:1}
A.iHV.prototype={
$1(d){var x=this.a
x.b=this.b.oz(d)
x.W()
return null},
$S:2}
A.iHW.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:z+19}
A.iHX.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iHY.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d)
x.W()
return null},
$S:23}
A.iHZ.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iI_.prototype={
$1(d){var x=this.a
x.b=this.b.oE(d)
x.W()
return null},
$S:2}
A.lyc.prototype={
$0(){return this.blM()},
blM(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.d
t.a=new E.Ne(C.q.cs(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.ae(E.n_Q(new A.lyb(t,s),r,y.j),$async$$0)
case 2:u=e
if(r.e!=null&&u!=null)s.f.$1(u.a*60+u.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lyb.prototype={
$1(d){var x=null,w=this.b
return E.cv5(new A8.fg(new A.lya(this.a,w),x),x,x,B.d(w.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
$S:z+2}
A.lya.prototype={
$2(d,e){var x,w,v,u,t=null,s=y.p,r=B.a([],s)
for(x=[!0,!1],w=this.a,v=this.b,u=0;u<2;++u)r.push(new B.aI(new A.ly8(w,v,x[u],e),t))
return B.h(B.a([H.bc(K.L,r,K.av,C.y,K.L,8,16,t),E.N5(!1,B.d(P.T(d).gm4(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,t,new A.ly9(w,d))],s),C.k,t,C.b,C.j,16,C.c)},
$S:126}
A.ly8.prototype={
$1(d){var x,w,v,u=this,t=null,s=P.T(d),r=u.c,q=r?s.geB():s.geH(),p=B.d(q,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),o=r?24:60,n=y.S,m=J.kz(o,n)
for(x=0;x<o;++x)m[x]=x
w=u.a
v=w.a
v=r?v.a:v.b
return B.h(B.a([new E.aYq(p,!0,t,t),E.ns8(m,new A.ly6(u.b),new A.ly7(w,u.d,r),q,v,100,n)],y.p),C.v,t,C.b,C.f,0,C.c)},
$S:182}
A.ly6.prototype={
$1(d){var x=this.a.e
return C.A.dY(x.dI(d),2,x.dI(0))},
$S:21}
A.ly7.prototype={
$1(d){return this.b.$1(new A.ly5(this.a,this.c,d))},
$S:2}
A.ly5.prototype={
$0(){var x=this,w=x.b,v=w?x.c:x.a.a.a
w=w?x.a.a.b:x.c
return x.a.a=new E.Ne(v,w)},
$S:0}
A.ly9.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.kfW.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d))},
$S:4}
A.llZ.prototype={
$1(d){var x=this.a.e.gbc()
return x==null?null:x.iT()},
$S:96}
A.llY.prototype={
$1(d){return Aj.zH(new A.llu(this.a),C.ac,null,C.ac,y.H)},
$S:z+8}
A.llu.prototype={
$3(d,e,f){var x=this.a
return new B.bw(new A.llf(x),null,x.a.c,null)},
$S:254}
A.llf.prototype={
$2(d,e){return new G.a5(new A.ll1(this.a),null)},
$S:z+9}
A.ll1.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vY(new A.lkE(w,x),new A.lkG(),new A.lkH(w),new A.lkI(w,x),484,new A.lkJ(w),v,null,y.N)},
$S:z+10}
A.lkJ.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:61}
A.lkI.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.gfi()
if(AC.Pb(B.a2(d,C.aa,y.w).w.a.a).a>=2){x=E.cg(d)
if(x==null)x=$.cb()
w=E.cg(d)
if(w==null)w=$.cb()
u=new B.ad(new B.ai(v,v,new B.iS(C.p,C.p,new B.at(x.a.d,w.e,C.O,-1),C.p),v,v,v,v,C.V),C.cM,A.nQe(u),v)}else u=A.nQe(u)
return t.rB(u,this.b)},
$S:7}
A.lkG.prototype={
$1(d){return E.n7F(d,null,y.H)},
$S:z+11}
A.lkE.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new A.c_T(x,e,new G.ax(e,y.O)),this.b)},
$S:89}
A.lkH.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=null,n=this.a,m=n.a.c,l=E.eCL(C.aC,o,B.d(new D.e(m.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o))
m=m.y===L.eq&&m.gjo().length!==0
x=n.a.c.b.b
w=B.d(new D.e(x).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=y.p
m=B.a([AE.oY(E.afF(C.aC,I.dEn,B.d(new D.e(x).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),N.Ek,w),!1,!1,!1,m)],v)
x=n.a.c
if(x.y===L.eq&&x.gj7().length!==0){x=B.d(new D.e(n.a.c.b.b).j("By project","\u062d\u0633\u0628 \u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u5225","Nach Projekt"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=B.a([],v)
for(w=y.R,u=0;u<3;++u){t=F.bh[u]
s=n.a.c
r=s.b.b
q=D.aW(t.b,r)
p=new D.e(r).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben")
s=s.gj7()
s=new D.e(r).dI(new B.aV(s,new A.ljB(t),B.aN(s).l("aV<1>")).gaf(0))
r=n.c.q(w)
r=r==null?o:r.w.c
if(r==null)r=$.cb()
v.push(new E.Ea(new B.N(q,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),new B.N(p,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,new B.N(s,o,r.b.b,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,new A.ljC(n,t),!1,o,o,o))}m.push(E.QT(v,x,o))}return A.aYv(B.h(m,C.k,o,C.b,C.j,24,C.c),o,l)},
$S:z+12}
A.ljB.prototype={
$1(d){return d.d===this.a.a},
$S:z+1}
A.ljC.prototype={
$0(){var x=this.a.a.c
new A.ljx(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.ljx.prototype={
$1(d){d.a=L.Il
d.d=B.cu([this.a.a],y.N)},
$S:z+0}
A.ljn.prototype={
$1(d){var x=this.a.a.c
new A.lhK(d).$1(x.c)
x.W()
return null},
$S:1}
A.lhK.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.ljp.prototype={
$0(){return this.a.a.c.oW()},
$S:0}
A.ljq.prototype={
$0(){var x=this.a.a.c
new A.lhJ().$1(x.c)
x.W()
return null},
$S:0}
A.lhJ.prototype={
$1(d){return d.a=L.fm},
$S:z+0}
A.ljr.prototype={
$0(){var x=this.a.a.c
new A.lhI(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lhI.prototype={
$1(d){var x=B.aR(d.d,y.N)
x.az(0,this.a)
return d.d=x},
$S:z+0}
A.ljs.prototype={
$0(){var x=this.a.a.c
new A.lhH(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lhH.prototype={
$1(d){var x=B.aR(d.e,y.N)
x.az(0,this.a)
return d.e=x},
$S:z+0}
A.ljt.prototype={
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
if(q){q=A.ozV(p)
u.push(E.kK(B.d(new D.e(p.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,!1,r,q))}q=E.afF(u,r,w,N.Ek,x)}else{x=s.c
p=B.d(new D.e(x.a.c.b.b).oj(p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=B.a([],y.p)
for(u=q.length,t=0;t<q.length;q.length===u||(0,B.H)(q),++t)w.push(A.oA6(x,q[t]))
q=E.QT(w,p,AT.ahq)}return q},
$S:289}
A.lat.prototype={
$1(d){return this.a.$0()},
$S:3}
A.leY.prototype={
$0(){return A.nQ1(this.a)},
$S:0}
A.lgq.prototype={
$1(d){return d.lm()},
$S:z+0}
A.lgD.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.lgE.prototype={
$0(){var x=this.a,w=this.b
return A.bq2(x,w,new A.lgC(x,w,this.c))},
$S:0}
A.lgC.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c.y)},
$S:0}
A.lgF.prototype={
$0(){return A.nPQ(this.a,this.b)},
$S:0}
A.lgG.prototype={
$1(d){return this.a.a.c.mz(this.b.a)},
$S:23}
A.lgb.prototype={
$0(){var x=this.a,w=x.a.c.oH(this.b),v=x.gfi(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.n_T(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.lg_(x,w))},
$S:0}
A.lg_.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oR(this.b)
x.z=w.giV()
x.W()
return null},
$S:0}
A.lag.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.lah.prototype={
$1(d){return d.y},
$S:z+1}
A.lai.prototype={
$0(){var x=this.a,w=this.b
return A.bq2(x,w,new A.la8(x,w,this.c))},
$S:0}
A.la8.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c)},
$S:0}
A.laj.prototype={
$0(){return A.ejo(this.a,this.b)},
$S:0}
A.lak.prototype={
$0(){return A.nPQ(this.a,this.b)},
$S:0}
A.lfP.prototype={
$0(){return this.a.a.c.ow(this.b,this.c)},
$S:0}
A.l9K.prototype={
$3(d,e,f){return new E.afz(e,Ag.nT,this.a,N.b5J,null)},
$S:z+15}
A.leR.prototype={
$0(){return A.ldq(this.a)},
$S:9}
A.lel.prototype={
$1(d){var x=null,w=this.b
return E.cv5(new A8.fg(new A.lee(this.a,w),x),x,new A.lef(d),B.d(new D.e(w.a.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
$S:z+2}
A.lef.prototype={
$0(){return B.aB(this.a,!1).eG()},
$S:0}
A.lee.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=this.b,n=new D.e(o.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status"),m=B.a([],y.f)
for(x=y.m,w=0;w<3;++w){v=L.iX[w]
u=new D.e(o.a.c.b.b)
m.push(new E.qq(v,new B.N([u.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),u.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),u.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][v.a],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x))}x=this.a
n=E.aYx(p,m,n,new A.ldY(x,e),x.a,y.A)
m=new D.e(o.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
u=B.a([],y.n)
for(t=y.e,w=0;w<3;++w){v=L.j0[w]
s=new D.e(o.a.c.b.b)
u.push(new E.qq(v,new B.N([s.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),s.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),s.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][v.a],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),t))}t=y.p
m=B.a([n,E.aYx(p,u,m,new A.ldZ(x,e),x.d,y.B)],t)
u=new D.e(o.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
s=B.a([],n)
for(w=0;w<3;++w)s.push(F.bh[w].a)
r=o.a.c
q=y.N
s=E.n7B(p,p,r.gkX(),u,new A.le_(x,e),s,p,x.b,q)
r=new D.e(r.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(w=0;w<5;++w)n.push(F.bS[w].a)
n=B.a([s,E.n7B(p,p,o.a.c.gkU(),r,new A.le0(x,e),n,p,x.c,q)],t)
u=o.a.c.b.b
return B.h(B.a([new U.hI(m,180,16,p),new U.hI(n,180,16,p),H.bc(K.L,B.a([E.N5(!1,B.d(new D.e(u).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p,new A.le2(x,o,d)),E.kK(B.d(new D.e(u).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,new A.le3(o,d))],t),K.av,C.y,K.L,8,12,p)],t),C.k,p,C.b,C.j,16,C.c)},
$S:126}
A.ldY.prototype={
$1(d){return this.b.$1(new A.ldG(this.a,d))},
$S:z+16}
A.ldG.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ldZ.prototype={
$1(d){return this.b.$1(new A.ldF(this.a,d))},
$S:z+17}
A.ldF.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.le_.prototype={
$1(d){return this.b.$1(new A.ldE(this.a,d))},
$S:17}
A.ldE.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.le0.prototype={
$1(d){return this.b.$1(new A.ldD(this.a,d))},
$S:17}
A.ldD.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.le2.prototype={
$0(){var x=this.b.a.c
new A.ldC(this.a).$1(x.c)
x.W()
B.aB(this.c,!1).aQ(null)},
$S:0}
A.ldC.prototype={
$1(d){var x=this.a
d.a=x.a
d.d=x.b
d.e=x.c
d.b=x.d},
$S:z+0}
A.le3.prototype={
$0(){A.nQ1(this.a)
B.aB(this.b,!1).aQ(null)},
$S:0}
A.mc1.prototype={
$1(d){return new B.t(new B.D(0,480,0,B.a2(d,C.aa,y.w).w.a.b*0.8),this.a.$1(d),null)},
$S:214}
A.lCR.prototype={
$0(){return new G.a5(new A.lCK(this.a,this.b),null)},
$S:z+5}
A.lCK.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=a0.b,i=A.nLs(d,j),h=this.a.a,g=this.b,f=y.p,e=B.a([],f)
for(x=0;x<2;++x){w=A4.eM[x]
v=new D.e(g.a.c.b.b)
e.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k))}u=E.n7J(new A.lCH(g),h,e)
e=B.a([],f)
if(i){v=H.R(u,1)
t=B.S(d,C.z)
t=t==null?k:t.gS()
e.push(H.C(B.a([v,new B.u(200+(t==null?C.w:t).Z(120),k,A.nQQ(g),k)],f),C.h,k,C.b,C.j,32,k,k))}else e.push(B.h(B.a([u,A.nQQ(g)],f),C.k,k,C.b,C.j,16,C.c))
switch(h){case 0:j=g.a.c
s=j.jc(j.Q)
j=g.a.c
r=j.b.e
q=AG.vd(j)
j=g.c
j.toString
j=B.S(j,C.z)
j=j==null?k:j.gS()
p=(j==null?C.w:j).Z(1)
j=g.c
j.toString
j=E.cg(j)
o=(j==null?$.cb():j).b
j=g.a.c.b.b
h=new D.e(j).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
v=new D.e(j).gn4()
n=E.nrN(k,h,k,q.b,k,new D.e(j).ps(s,r),168*C.i.G(p,1,1.6),q.a,v)
v=g.a.c.b.b
m=B.h(B.a([B.d(new D.e(v).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),k,k,k,k,k,k,k,k,k,o.r,k,k,k,k,k),B.d(new D.e(v).aX(r),k,k,k,k,k,k,k,k,k,o.b,k,k,k,k,k),B.d(new D.e(g.a.c.b.b).oV(s,r),k,k,k,k,k,k,k,k,k,o.f,k,k,k,k,k)],f),C.v,k,C.b,C.j,4,C.c)
j=B.a([E.buV(p>1.4?B.h(B.a([B.Q(n,k,k),m],f),C.k,k,C.b,C.j,16,C.c):H.C(B.a([n,H.R(m,1)],f),C.h,k,C.b,C.j,16,k,k),k,k,!1,k,k,k)],f)
if(s>0)j.push(g.aGx(g.a.c.Q))
h=A.nQS(g)
j.push(new B.a7(C.F,k,k,E.N5(!1,B.d(new D.e(g.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),Ai.el,k,h),k))
g=new A.bij(!1,B.h(j,C.k,k,C.b,C.j,16,C.c),A.oC4(g,i),k)
j=g
break
case 1:j=i?(j-32)/2:k
l=A.ox9(g)
if(j==null){j=B.a([new U.hI(A.nOC(g),150,12,k),A.nOh(g)],f)
if(l!=null)j.push(l)
j.push(A.nNZ(g,220))}else{h=B.aL(A.nOC(g),y.l)
if(l!=null)h.push(l)
j=B.a([new U.hI(h,150,12,k),new A.bij(!1,A.nOh(g),A.nNZ(g,Math.max(220,j*7/12-31)),k)],f)}j=B.h(j,C.k,k,C.b,C.j,24,C.c)
break
default:j=k}e.push(j)
return B.h(e,C.k,k,C.b,C.j,24,C.c)},
$S:16}
A.lCH.prototype={
$1(d){var x=this.a.a.c
x.w=A4.eM[d]
x.W()
return null},
$S:2}
A.lBq.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lBr.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.a.c,t=u.b.b
u=u.Q
x=B.S(d,C.z)
x=x==null?w:x.gS()
u=new B.b2(B.a(new D.e(t).oZ(u,e.b<(x==null?C.w:x).Z(320)).split(" \u2013 "),y.s),new A.lBp(),y.c_).aC(0," \u2013 ")
t=v.a.c
t=new D.e(t.b.b).qg(t.Q)
v=v.c
v.toString
v=E.cg(v)
return B.d(u,w,w,w,w,w,w,t,w,w,(v==null?$.cb():v).b.c,C.a1,w,w,w,w)},
$S:98}
A.lBp.prototype={
$1(d){return B.jF(d," ","\xa0")},
$S:11}
A.lBs.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lBj.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:113}
A.lBi.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:90}
A.lBL.prototype={
$0(){return A.lBw(this.a)},
$S:9}
A.lBy.prototype={
$1(d){var x=null,w=this.a.a.c,v=w.b.b,u=B.d(new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cv5(new A.c0l(w,x),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),new A.lBx(d),u)},
$S:z+2}
A.lBx.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lCk.prototype={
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
A.lCl.prototype={
$1(d){var x=this.a
new A.lC2(x,d).$0()
x.W()
return null},
$S:z+38}
A.lC2.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lCm.prototype={
$1(d){var x=this.a
new A.lC1(x,d).$0()
x.W()
return null},
$S:8}
A.lC1.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lCn.prototype={
$1(d){var x=this.a
new A.lC0(x,d).$0()
x.W()
return null},
$S:z+20}
A.lC0.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lCp.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+21}
A.lCq.prototype={
$1(d){var x=this.a
new A.lC_(x,d).$0()
x.W()
return null},
$S:8}
A.lC_.prototype={
$0(){return this.a.e=C.i.a1(this.b*60)},
$S:0}
A.iOv.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c,r=s.b.b,q=new D.e(r),p=t.gc0(),o=p.f?p.jl(q):C.dE,n=q.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),m=p.r?u:D.qM(p.a,p.b),l=B.U(2020,1,1,0,0,0,0),k=B.U(2040,12,31,0,0,0,0),j=y.p
j=B.a([E.nrM($.dn(),o.v(0,"start"),l,u,n,k,p.gpC(),m),E.QT(B.a([new A.ck6(q.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),p.c,q,new A.iO2(t),u)],j),u,u)],j)
x=o.v(0,"end")
if(x!=null)j.push(E.cuu(u,x,u,u,u))
n=q.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
p=p.d
m=B.a([],y.M)
for(l=y.t,w=0;w<3;++w){v=F.bh[w]
m.push(new E.qq(v.a,new B.N(D.aW(v.b,r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),l))}j.push(E.aYx(o.v(0,"project"),m,n,new A.iO3(t),p,y.N))
r=q.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
p=q.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
j.push(E.Nc(u,!1,u,u,!0,o.v(0,"note"),u,u,u,u,p,u,u,u,r,4,2,!1,new A.iO5(t),u,u,u,u,u,u,u))
j.push(E.N5(!1,B.d(q.j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.iO6(t,s,d)))
return B.h(j,C.k,u,C.b,C.j,16,C.c)},
$S:85}
A.iO2.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.iNw(x,d).$0()
w.W()
return null},
$S:2}
A.iNw.prototype={
$0(){return this.a.gc0().c=this.b},
$S:0}
A.iO3.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.iNu(x,d).$0()
w.W()
return null},
$S:1}
A.iNu.prototype={
$0(){return this.a.gc0().d=this.b},
$S:0}
A.iO5.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.iNt(x,d).$0()
w.W()
return null},
$S:1}
A.iNt.prototype={
$0(){return this.a.gc0().e=this.b},
$S:0}
A.iO6.prototype={
$0(){if(this.b.ou(this.a.gc0()))B.aB(this.c,!1).aQ(!0)},
$S:0}
A.lO4.prototype={
$0(){return new G.a5(new A.lN5(this.a,this.b),null)},
$S:z+5}
A.lN5.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=null,b1="\u060c ",b2=" \xb7 ",b3="Fieldwork Studio",b4=B.S(b5,C.z)
b4=b4==null?b0:b4.gS()
b4=b6.b/(b4==null?C.w:b4).Z(1)
x=b4>=540
w=this.a
v=w.a.c.gnN()
u=$.dn()
t=B.U(B.an(u),B.aw(u),B.aG(u)+(1-B.b5(u)),0,0,0,0)
u=B.d(new D.e(w.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
s=y.p
r=B.a([],s)
for(q=y.O,p=this.b,o=p.a.c,n=y.x,m=0;m<5;++m){l=F.bS[m]
k=l.a
j=w.a.c
i=j.b.b
h=l.b
g=Ap.i8(new AP.GR(C.K,b0,32,b0,32,AQ.eF,new E.X3(D.aW(h,i),b0,32,W.ep(b0,b0,new B.aJ(o,n),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,X.aS,b0,b0),new G.ax("today-team-lead-"+k,q)),b0),1.15,0)
i=D.aW(h,i)
f=j.jk(k)
A:{if(f!=null){k=w.a.c.b.b
k=D.aW(f.b,k)
break A}k=new D.e(w.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}r.push(new E.Ea(new B.N(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.N(k,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.a6(!0,g,b0),b0,b0,b0,!1,b0,b0,b0))}e=E.QT(r,u,b0)
u=B.d(new D.e(w.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r=B.a([],s)
if(v.length===0){o=w.a.c.b.b
n=B.d(new D.e(o).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r.push(E.CR(b0,b0,!1,b0,b0,B.d(new D.e(o).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),n,b0,b0))}for(o=v.length,m=0;n=v.length,m<n;v.length===o||(0,B.H)(v),++m)r.push(A.oDb(w,v[m]))
o=w.a.c.b.b
k=B.d(new D.e(o).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
o=n===0?b0:new D.e(o).nY(new B.aV(v,new A.lMG(),B.aN(v).l("aV<1>")).gaf(0),v.length)
o=o==null?b0:B.d(o,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r.push(E.CR(Ay.TO,new A.lMH(w),!1,b0,b0,o,k,b0,b0))
d=E.QT(r,u,Ax.il)
u=w.a.c.b.b
r=new D.e(u).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
o=u===F.ao?b1:b2
u=B.d(r+o+new D.e(u).j(b3,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",b3),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
o=B.a([],s)
if(w.a.c.gnZ().length===0)o.push(E.CR(b0,b0,!1,b0,b0,b0,B.d(new D.e(w.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),b0,b0))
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
o.push(new E.Ea(new B.N(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.N(a2+g+B.jF(a1," ","\xa0"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.c4(Ab.kD,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,new G.ax("today-blocks-lead-"+j.a,q)),b0,b0,b0,!1,b0,b0,b0))}a3=E.QT(o,u,b0)
u=B.d(new D.e(w.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r=B.a([],s)
if(w.a.c.gmJ().length===0)r.push(E.CR(b0,b0,!1,b0,b0,b0,B.d(new D.e(w.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),b0,b0))
for(o=w.a.c.gmJ(),n=o.length,m=0;m<o.length;o.length===n||(0,B.H)(o),++m){a4=o[m]
k=w.a.c
j=k.b.b
i=D.aW(a4.b,j)
h=new D.e(j).gcr()[B.b5(a4.f)-1]
j=j===F.ao?b1:b2
k=k.c4(a4.d)
r.push(new E.Ea(new B.N(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.N(h+j+B.jF(k," ","\xa0"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.c4(Az.qa,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,new G.ax("today-later-lead-"+a4.a,q)),b0,b0,new A.lMI(w,a4),!1,b0,b0,b0))}a5=E.QT(r,u,b0)
u=w.a.c.jw(F.iS)
a6=O.lm(new A.lMJ(w),w.a.c.a.e.$0(),u,y.k)
u=new A.lNs()
a7=new G.cp(A.oDH(w),w.w)
a8=new G.cp(A.oDW(w,t),w.y)
a9=new G.cp(d,w.x)
r=w.a.c.b.b
q=$.dn()
o=new D.e(r).gcr()[B.b5(q)-1]
n=r===F.ao?b1:b2
p=p.b
q=B.d((o+n+new D.e(r).hI(q)).toUpperCase(),b0,b0,b0,b0,b0,b0,b0,b0,b0,p.r,b0,b0,b0,b0,b0)
w=new D.e(w.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
w=B.a([B.h(B.a([q,B.J(b0,b0,b0,B.d(w,b0,b0,b0,b0,b0,b0,b0,b0,b0,b4<260?p.b:p.a,b0,b0,b0,b0,b0),!1,b0,b0,b0,b0,b0,!1,b0,!1,b0,b0,!0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,C.o,b0)],s),C.v,b0,C.b,C.j,4,C.c)],s)
if(x)w.push(new A.bhD(a7,a8,24,b0))
else C.d.D(w,B.a([a7,a8],s))
if(x)C.d.D(w,B.a([new A.bhD(a9,e,24,b0),H.C(B.a([H.R(u.$1(B.a([a3,a5],s)),1),H.R(a6,1)],s),C.v,b0,C.b,C.j,24,b0,b0)],s))
else C.d.D(w,B.a([a9,a3,e,a6,a5],s))
return u.$1(w)},
$S:10}
A.lMG.prototype={
$1(d){return d.y},
$S:z+1}
A.lMH.prototype={
$0(){return this.a.bv(F.d7)},
$S:0}
A.lMI.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lMJ.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=B.d(new D.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),h=B.a([],y.p)
if(J.fh(j.a.c.z.a[0]))h.push(E.CR(k,k,!1,k,k,k,B.d(new D.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k))
for(x=G.a_(j.a.c.z.a[0],0,y.b0),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=e.b,t=y.O;v.B();){s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
r=s.b
q=r.a
switch(q[1].a){case 0:p=S.cW
break
case 1:p=A5.lH
break
case 2:p=AR.TH
break
case 3:p=Ab.kD
break
default:p=k}o=j.a.c
o=new D.e(o.b.b).l5(r,o.cX(q[3]))
n=j.a.c.b.b
m=D.aW(q[4],n)
l=n===F.ao?"\u060c ":" \xb7 "
q=q[0]
u.toString
q=new D.e(n).oS(q,u)
h.push(new E.Ea(new B.N(o,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N(m+l+B.jF(q," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.c4(p,k,k,k,k,k,k,k,k,k,k,k,k,new G.ax("today-feed-lead-"+s.a,t)),k,k,k,!1,k,k,k))}return E.QT(h,i,k)},
$S:z+22}
A.lNs.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,20,C.c)},
$S:60}
A.lFE.prototype={
$0(){var x=this.b
return this.a.a.c.iP(B.a([x.a],y.s),!x.y)},
$S:0}
A.lFD.prototype={
$3(d,e,f){var x,w,v,u,t=this,s=null,r=e.k(0,C.B),q=e.k(0,C.t),p=t.a,o=p.y,n=o!==r,m=B.d(t.b,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),l=t.c,k=l&&t.d!=null,j=t.e
k=k?B.h(B.a([B.d(j,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),t.d],y.p),C.v,s,C.b,C.j,4,C.c):B.d(j,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
l=l?s:t.d
j=W.ep(s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,X.aS,s,new B.aJ(B.dl(s,s,s,s,o?C.kj:C.aL,s,s,s,s,s,s,s,s,s,s,s,s,!0,s,s,s,s,s,s,s,s),y.aP))
o=t.f
x=n?o.d:o.c
w=n?o.b:o.d
v=q||e.k(0,C.T)?A.ni_(t.r,o):C.E
u=r?1:0
u=E.fT(s,o.d,s,s,s,s,x,C.E,w,s,s,s,v,s,s,C.n,u)
return E.CR(new E.nz(u,s,B.Q(n?B.b6(S.cW,s,s,o.b,s,s,s,s,s,s,s,17,s,s):s,s,s),new G.ax("today-plan-lead-"+p.a,y.O)),s,!1,s,j,k,m,l,s)},
$S:z+23}
A.lJ7.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.lJc.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.a
s=t.c
s.toString
x=2
return B.ae(A.nkm(s,new A.lJk(v.b,t,v.c,v.d,v.e),y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giV()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lJk.prototype={
$1(d){var x,w,v,u,t,s=this,r=null,q=s.a,p=B.d(q,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),o=s.b,n=new D.e(o.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),m=B.a([],y.b8)
for(x=s.c,w=x.length,v=0;v<x.length;x.length===w||(0,B.H)(x),++v){u=x[v]
t=o.a.c
m.push(new A3.bV(D.aW(u.b,t.b.b),r,r,r,t.c4(u.d),C.ap,r,!0,u.a))}x=s.d
w=s.e
return E.cv5(A3.qB(!0,m,r,new A.lJe(o,w),new A.lJf(x,o),r,new A.lJg(w),new A.lJh(x),r,360,r,new A.lJi(d),r,q),n,new A.lJj(d),p)},
$S:z+2}
A.lJj.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lJi.prototype={
$1(d){var x=d.x
x.toString
B.fS(x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+24}
A.lJf.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=e.b,s=this.b,r=s.a.c.b.b
return new B.bw(new A.lJd(this.a,e,s),B.ea(E.Nc(x,!1,e.a,x,!0,x,x,t,x,x,new D.e(r).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,x,1,x,!1,x,e.c,x,Ac.k4,new D.e(r).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x),C.m,x),t,x)},
$S:z+32}
A.lJd.prototype={
$2(d,e){var x=null,w=this.a.a,v=w.d,u=this.b.b.gbz()?A.ni_(this.c,w):C.E
return new E.nz(E.fT(x,v,0,x,x,x,w.c,C.E,v,x,x,x,u,x,x,C.n,0),x,e,x)},
$S:z+26}
A.lJg.prototype={
$2(d,e){var x=null
return new B.n(I.coe,B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,this.a.r,x,x,x,x,x),x)},
$S:97}
A.lJh.prototype={
$3(d,e,f){var x=null,w=f.k(0,C.t),v=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.b6(A5.lH,x,x,x,x,x,x,x,x,x,x,x,x,x),t=B.aR(f.dW(AB.xT),y.cD)
if(w)t.E(0,C.Y)
return E.QU(!1,u,!1,v,t,w?W.ep(x,x,new B.aJ(this.a.a.z,y.x),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,X.aS,x,x):x,x)},
$S:z+27}
A.lJe.prototype={
$1(d){var x=null
return new B.n(Ao.aX,B.d(new D.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,this.b.f,x,x,x,x,x),x)},
$S:27}
A.lJ9.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u==null,s=w.b,r=s.a
if(t){u=r.c.b.b
r=w.c
r=r==null?C.ac:d.dW(r.a)
x=new D.e(u).ob(r)}else x=new D.e(r.c.b.b).aX(u.a[2])
u=s.a
u=t?new D.e(u.c.b.b).oK(x):new D.e(u.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt")+", "+x
t=t?C.U:s.c.q(y.I).w
return B.J(v,v,v,A_.cK(C.F,B.d(x,L.ji,v,v,v,v,v,v,v,v,w.d.a.v6(w.e,Ad.a5,48,1),v,t,v,v,v),Z.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)},
$S:95}
A.lJ8.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:76}
A.lJa.prototype={
$4$primary(d,e,f,g){var x=null,w=this.b,v=w.d
return A.nR4(this.a,d,e,f,new B.t(new B.D(0,1/0,48+v.b*v.c-2*w.e,1/0),B.Q(new B.n(C.hx,new B.aI(new A.lJb(e,this.c),x),x),x,x),x),g)},
$S:1565}
A.lJb.prototype={
$1(d){var x=null,w=d.q(y.D)
if(w==null)w=C.bt
return B.d(this.a,x,x,x,x,x,x,x,x,x,this.b.e.u(w.w.b),C.a1,x,x,x,x)},
$S:37}
A.lFJ.prototype={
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
A.lKc.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.lKe.prototype={
$4(d,e,f,g){var x=null,w=this.a,v=this.b
return A.nR4(w,"stat-"+d,e+", "+f,new A.lKf(w,g),new B.n(AN.z2,B.h(B.a([B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,v.r,x,x,x,x,x),A_.cK(C.F,B.d(f,x,x,x,x,x,x,x,!1,x,v.b,x,x,x,x,x),Z.aB)],y.p),C.k,x,C.cU,C.j,4,C.c),x),!1)},
$S:z+29}
A.lKf.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lKd.prototype={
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
a2=a2===F.ao?F.cd[B.b5(h)-1]:new D.e(a2).gcr()[B.b5(h)-1]}w.push(new H.bn(1,C.a8,new E.bvs(g+f+j,B.h(B.a([new H.bn(1,C.a8,new B.a7(Ae.be,a6,a6,new AM.uZ(0.72,e,C.K,new B.aA(d,!0,new B.u(a6,a1,a6,a6),new G.ax("today-day-slot-"+a0,q)),a6),a6),a6),new B.d6(C.K,a6,a6,new B.N(a2,a6,o.u(n),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,new G.ax("today-day-label-"+a0,q)),a6)],b4),C.k,a6,C.b,C.j,4,C.c),a6),a6))}a3=H.C(w,C.h,a6,C.b,C.j,0,a6,a6)
w=B.a([new D.e(m.a.c.b.b).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")],y.s)
for(v=G.a_(v,0,u),u=J.P(v.a),v=v.b,t=new G.a0(u,v);t.B();){s=t.c
s=s>=0?new B.v(v+s,u.gF()):B.M(B.Z())
r=m.a.c.b.b
w.push(new D.e(r).gcr()[B.b5(s.b)-1]+" "+new D.e(r).aX(l[s.a]))}w=C.d.aC(w,", ")
a4=B.J(a6,a6,a6,E.buV(new G.a5(new A.lKb(k,m,p,a3),a6),a6,L.iO,!1,a6,AO.axz,a6),!1,a6,a6,a6,a6,a6,!0,a6,!1,a6,a6,a6,a6,a6,a6,a6,!0,a6,a6,a6,a6,a6,w,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6)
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
w.push(B.h(B.a([b3,u.$4("hours",new D.e(v).j(b0,b1,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",b2),new D.e(v).aX(m.jc(t)),F.fa)],b4),C.k,a6,C.b,C.j,8,C.c))}else{b3=s.c
b4=b3.b.b
b3=u.$4("tasks",new D.e(b4).j(a7,a8,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",a9),new D.e(b4).dI(b3.gj7().length),F.d7)
m=m.a.c
b4=m.b.b
w.push(new A.bhD(b3,u.$4("hours",new D.e(b4).j(b0,b1,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",b2),new D.e(b4).aX(m.jc(t)),F.fa),8,a6))}if(b6.d<1/0)w.push(H.R(a4,1))
else w.push(a4)
return B.h(w,C.k,a6,C.b,C.j,14,C.c)},
$S:16}
A.lKb.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=u.a
if(v===0)v=new D.e(t.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst")
else{t=t.c.b.b
v=new D.e(t).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden").toUpperCase()+"\xa0\xb7\xa0"+new D.e(t).aX(0)+"\u2060\u2013\u2060"+new D.e(u.a.c.b.b).aX(v)}v=B.a([B.d(v,w,w,w,w,w,w,w,w,w,x.c.r,w,w,w,w,w)],y.p)
if(e.d<1/0)v.push(H.R(x.d,1))
else{u=B.S(d,C.z)
u=u==null?w:u.gS()
v.push(new B.u(w,62+(u==null?C.w:u).Z(24),x.d,w))}return B.h(v,C.k,w,C.b,C.j,4,C.c)},
$S:16}
A.kRC.prototype={
$1(d){return new E.a2s(d,null)},
$S:z+31}
A.kRx.prototype={
$1(d){var x=this,w=null,v=B.d(x.a,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return E.n7D(B.a([E.bv3(!1,!1,B.d(x.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),new A.kRv(d)),E.bv3(!0,x.e,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),new A.kRw(d))],y.p),w,v)},
$S:z+4}
A.kRv.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.kRw.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.kRB.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.n7D(B.a([E.bv3(!1,!1,B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kRy(d)),E.bv3(!1,!0,B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kRz(d)),E.bv3(!0,!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kRA(d))],y.p),u,v)},
$S:z+4}
A.kRy.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.kRz.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.kRA.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.kRF.prototype={
$1(d){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new D.e(p).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),n=new D.e(p).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
p=new D.e(p).j("No matching commands","\u0644\u0627 \u062a\u0648\u062c\u062f \u0623\u0648\u0627\u0645\u0631 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30b3\u30de\u30f3\u30c9\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Befehle")
x=B.a([],y.E)
for(w=0;w<4;++w){v=F.bJ[w]
u=new D.e(q.a.c.b.b)
t=v.a
x.push(new E.FT([u.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),u.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),u.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),u.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],new A.kRD(q,v),new B.c4(A1.U9[t],r,r,r,r,r,r,r,r,r,r,r,r,r),r))}u=new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
t=B.b6(AJ.r8,r,r,r,r,r,r,r,r,r,r,r,r,r)
x.push(new E.FT(u,A.nQS(q),t,r))
x.push(new E.FT(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.giq(),B.b6(Aw.ox,r,r,r,r,r,r,r,r,r,r,r,r,r),r))
u=q.a.c
if(u.as!=null){u=new D.e(u.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
t=q.c
t.toString
s=A2.et()
x.push(new E.FT(u,q.gia(),r,Am.ie(t,new B.cH(C.cT,!A2.et(),!1,!1,s,C.aO),!0)))}return B.J(r,r,r,new B.t(I.bbM,E.nrJ(!0,x,p,n,new A.kRE(d),r),r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,o,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r)},
$S:341}
A.kRE.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$S:z+33}
A.kRD.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.kRu.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=this.a,m=n.a.c
if(!m.f){m=m.b.b
x=B.d(new D.e(m).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
return A.aYv(E.afF(B.a([E.N5(!1,B.d(new D.e(m).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,o,new A.kRr(n))],y.p),o,o,N.bgS,x),o,o)}m=B.a([],y.cF)
for(x=G.a_(B.a([new B.v(n.w,M.aG),new B.v(n.x,M.bp),new B.v(n.y,M.bp),new B.v(n.z,M.aG)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=u.a
s=u.b
u=n.a.c.b.b
m.push(new E.a2t(s.a,new D.e(u).gki()[t].a,new D.e(u).gki()[t].b,s.b))}x=n.a.c
w=x.CW
v=B.a([],y.v)
for(r=0;r<4;++r){u=F.bJ[r].a
q=A1.U9[u]
p=new D.e(n.a.c.b.b)
v.push(new E.X4(new B.c4(q,o,o,o,o,o,o,o,o,o,o,o,o,o),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)))}u=n.a.c
q=u.as
u=u.r.a
switch(u){case 0:p=A.oEh(n)
break
case 1:p=A.oAt(n)
break
case 2:p=A.oCm(n)
break
case 3:p=A.oCh(n)
break
default:p=o}return E.ns7(new A.cv0(p,q==null,v,u,new A.kRs(n),new G.a5(new A.kRt(),o),o),x.gpF(),w,m)},
$S:135}
A.kRr.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fe(F.bj)
return null},
$S:0}
A.kRt.prototype={
$2(d,e){var x,w=null,v=e.b<100,u=v?C.K:C.F
v=v?"S":"Stint"
x=E.cg(d)
return new B.n(C.bG,new B.a7(u,w,w,B.J(w,w,w,B.d(v,w,w,w,w,w,w,w,w,w,(x==null?$.cb():x).b.c,w,w,w,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),w),w)},
$S:150}
A.kRs.prototype={
$1(d){return this.a.bv(F.bJ[d])},
$S:2}
A.kRG.prototype={
$3(d,e,f){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+34}
A.ijb.prototype={
$2(d,e){var x,w,v,u,t=null
if(A.nLs(d,e.b)){x=this.a
return H.C(B.a([H.R(x.d,1),H.R(x.e,1)],y.p),C.v,t,C.b,C.j,32,t,t)}x=this.a
w=y.p
v=x.e
u=x.d
return B.h(x.c?B.a([v,u],w):B.a([u,v],w),C.k,t,C.b,C.j,24,C.c)},
$S:47}
A.hIK.prototype={
$2(d,e){var x,w,v,u,t,s=null,r=this.a,q=r.gw9(),p=q.b
if(p.c)x=R.i_
else x=r.f?V.o8:R.xD
w=new A.hIW(r,p)
v=w.$1(C.ae)
u=w.$1(C.I)
t=s
switch(p.a.a){case 0:break
case 1:t=C.ae
break
case 2:t=C.I
break}return E.nrE(t,new A.hIo(r,p),u,!1,new A.cie(q,x,new A.hIp(r,p),r.e),new B.lN(p.b.b,s,s),I.dUC,s,L.ia,v,"Stint")},
$S:z+35}
A.hIW.prototype={
$1(d){var x=this.b,w=E.o5e(x.r,x.f,d)
if(x.c)return w.lD(R.i_)
if(this.a.f)return w.lD(V.o8)
return w},
$S:z+36}
A.hIp.prototype={
$1(d){var x=this.b
new A.hIh(this.a,x,d).$0()
x.W()
return null},
$S:z+37}
A.hIh.prototype={
$0(){var x=this.c
this.b.c=x.i(0,R.i_)
this.a.f=x.i(0,V.o8)},
$S:0}
A.hIo.prototype={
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
w.D(0,B.bT([new B.cH(C.f9,r,!1,!1,s,C.aO),new A.hI4(u),new B.cH(C.cT,r,!1,!1,s,C.aO),new A.hI5(u)],o,x))}return new O.ho(p,B.hy(new Aq.hx(w,e,q),n),q)},
$S:z+25}
A.hI4.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i6()},
$S:0}
A.hI5.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.ir4.prototype={
$1(d){return d.gft()===this.a.gft()},
$S:486};(function installTearOffs(){var x=a._instance_0u
x(A.c0a.prototype,"giw","cd",3)
var w
x(w=A.bpr.prototype,"gia","hl",30)
x(w,"giq","ec",3)
x(w,"gkT","i6",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.i,[A.cu9,A.cv0,A.du_,A.ck6,A.bhD,A.bij])
x(B.d7,[A.eCN,A.iFl,A.iFm,A.iHS,A.iHT,A.iHU,A.iFU,A.iFV,A.iHV,A.iHW,A.iHX,A.iHY,A.iHZ,A.iI_,A.lyb,A.ly8,A.ly6,A.ly7,A.kfW,A.llZ,A.llY,A.llu,A.lkJ,A.lkI,A.lkG,A.lkH,A.ljB,A.ljx,A.ljn,A.lhK,A.lhJ,A.lhI,A.lhH,A.lat,A.lgq,A.lgG,A.lag,A.lah,A.l9K,A.lel,A.ldY,A.ldZ,A.le_,A.le0,A.ldC,A.mc1,A.lCH,A.lBp,A.lBj,A.lBi,A.lBy,A.lCl,A.lCm,A.lCn,A.lCq,A.iO2,A.iO3,A.iO5,A.lMG,A.lNs,A.lFD,A.lJ7,A.lJk,A.lJi,A.lJh,A.lJe,A.lJ9,A.lJa,A.lJb,A.lFJ,A.lKe,A.kRC,A.kRx,A.kRB,A.kRF,A.kRE,A.kRs,A.kRG,A.hIW,A.hIp,A.ir4])
x(B.k,[A.c_T,A.c0l,A.cie,A.bRi])
x(B.m,[A.c0a,A.dvq,A.bpr,A.d8M])
x(B.dV,[A.iEM,A.iEN,A.iKj,A.iJX,A.iI2,A.iI1,A.lya,A.llf,A.ll1,A.lkE,A.lee,A.lCK,A.lBr,A.lCp,A.iOv,A.lN5,A.lMJ,A.lJf,A.lJd,A.lJg,A.lJ8,A.lKc,A.lKd,A.lKb,A.kRu,A.kRt,A.ijb,A.hIK,A.hIo])
x(B.dR,[A.lyc,A.ly5,A.ly9,A.ljC,A.ljp,A.ljq,A.ljr,A.ljs,A.ljt,A.leY,A.lgD,A.lgE,A.lgC,A.lgF,A.lgb,A.lg_,A.lai,A.la8,A.laj,A.lak,A.lfP,A.leR,A.lef,A.ldG,A.ldF,A.ldE,A.ldD,A.le2,A.le3,A.lCR,A.lBq,A.lBs,A.lBL,A.lBx,A.lCk,A.lC2,A.lC1,A.lC0,A.lC_,A.iNw,A.iNu,A.iNt,A.iO6,A.lO4,A.lMH,A.lMI,A.lFE,A.lJc,A.lJj,A.lKf,A.kRv,A.kRw,A.kRy,A.kRz,A.kRA,A.kRD,A.kRr,A.hIh,A.hI4,A.hI5])
w(A.doX,B.eh)
w(A.edP,E.Kg)})()
B.cz(b.typeUniverse,JSON.parse('{"cu9":{"i":[],"b":[]},"cv0":{"i":[],"b":[]},"c_T":{"k":[],"b":[]},"c0l":{"k":[],"b":[]},"cie":{"k":[],"b":[]},"bpr":{"m":["cie"]},"bRi":{"k":[],"b":[]},"c0a":{"m":["c_T"]},"du_":{"i":[],"b":[]},"ck6":{"i":[],"b":[]},"dvq":{"m":["c0l"]},"bhD":{"i":[],"b":[]},"bij":{"i":[],"b":[]},"d8M":{"m":["bRi"]},"doX":{"eh":["Kg"],"eh.T":"Kg"},"edP":{"Kg":[]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eS"),g:x("FT"),F:x("Kh<eS>"),X:x("Kh<en>"),u:x("qq<ra>"),Y:x("qq<ef>"),t:x("qq<l>"),e:x("qq<ek>"),m:x("qq<el>"),J:x("qq<r>"),P:x("QX<l>"),j:x("Ne"),k:x("aX"),D:x("jg"),I:x("e2"),o:x("o<Kf>"),E:x("o<FT>"),v:x("o<X4>"),Q:x("o<N6>"),V:x("o<CS>"),c:x("o<Kh<eS>>"),G:x("o<Kh<en>>"),Z:x("o<qq<ra>>"),a:x("o<qq<ef>>"),M:x("o<qq<l>>"),n:x("o<qq<ek>>"),f:x("o<qq<el>>"),aZ:x("o<qq<r>>"),bO:x("o<CU>"),d:x("o<QX<l>>"),cR:x("o<QY>"),_:x("o<Nb>"),cF:x("o<a2t>"),bJ:x("o<aX>"),b8:x("o<bV>"),T:x("o<dU>"),U:x("o<+(dN<m<k>>,jv)>"),q:x("o<+destructive,glyph,name,run(A,j,l,~())>"),s:x("o<l>"),aY:x("o<fu>"),p:x("o<b>"),cw:x("o<r>"),L:x("o<bf?>"),r:x("al<fk>"),z:x("al<m<k>>"),K:x("al<bpr>"),c_:x("b2<l,l>"),w:x("eT"),W:x("en"),by:x("ra"),b:x("+(dN<m<k>>,jv)"),b0:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),a5:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),C:x("h_"),aa:x("ef"),N:x("l"),ak:x("hU<Kg>"),bA:x("pi"),B:x("ek"),A:x("el"),aF:x("lE<l>"),O:x("ax<l>"),l:x("b"),cD:x("V"),x:x("aJ<f?>"),aP:x("aJ<aD?>"),R:x("aUs"),y:x("A"),i:x("r"),S:x("x"),cM:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){var x=a.makeConstList
I.bbM=new B.D(0,560,0,460)
I.bgK=new E.a2o(null,54,null)
I.a2R=new E.a2o(null,64,null)
I.dRN=x([I.bgK,I.a2R,I.a2R,I.a2R],y.p)
I.cdm=new B.cx(C.x,C.b,C.j,C.k,null,C.c,null,12,I.dRN,null)
I.coe=new B.K(12,16,12,4)
I.dEn=new B.c4(A1.aCk,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.biQ=new A.doX()
I.dUC=x([I.biQ],B.L("o<eh<@>>"))
I.fkT=new B.aJ(AA.ch,B.L("aJ<h3?>"))
I.euu=new W.bf(null,null,null,null,null,null,null,null,null,I.fkT,null,null,null,null,null,null,null,null,null,null,null,null,null,X.aS)
I.fiU=new G.ax("task-column",y.O)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"peU","oaE",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.nqv(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["jVWmzP46Z7U6FU0DYI5FPH5lQQQ="]=a.current})($__dart_deferred_initializers__);