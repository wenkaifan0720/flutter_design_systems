((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A3,A4,Aj,Ak,Al,Am,H,Y,An,Ao,U,Ap,Aq,Ar,A5,As,At,A6,Au,Av,V,Aw,Ax,A7,W,Ay,A8,A9,Az,A={
nAH(d,e,f,g,h,i){return new A.cMd(f,i,d,g,h,e)},
cMd:function cMd(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
fyK:function fyK(d,e,f){this.a=d
this.b=e
this.c=f},
cMH:function cMH(d,e,f,g){var _=this
_.d=d
_.r=e
_.w=f
_.a=g},
fAm:function fAm(d,e){this.a=d
this.b=e},
cM0:function cM0(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.a=j},
b5C:function b5C(d,e,f){this.f=d
this.b=e
this.a=f},
nAC(d){return new A.cM5(d,null)},
cM5:function cM5(d,e){this.d=d
this.a=e},
dwi:function dwi(d,e){this.b=d
this.a=e},
nOh(d){var x,w,v,u,t=R.we(d.a.c).a,s=t[3],r=t[1],q=t[0],p=t[2]
t=d.a.c.b.b
x=new D.e(t).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
t=new D.e(t).aX(s)
w=new D.e(d.a.c.b.b).mF(s)
v=r===0
u=v?null:new D.e(d.a.c.b.b).aX(Math.abs(r))
v=v?null:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche")
w=A.nc_(u,r>0,v,x,t,w)
t=d.a.c.b.b
x=new D.e(t).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
t=new D.e(t).aX(q)
v=new D.e(d.a.c.b.b).mF(q)
return B.a([w,A.nc_(null,!0,new D.e(d.a.c.b.b).pZ(p),x,t,v)],y.g)},
owo(d){var x,w,v,u=d.a.c.glk().length
A:{if(0===u){x=null
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpz(),u)
x=A.nc_(null,!0,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,x,null)
break A}return x},
nNV(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=R.wc(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glb()
r=E.nAG(t.b,60,0,t.a,p,R.wd(s),r,t.c)
return B.h(B.a([E.avc(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),E.fy0(r)],y.p),C.k,x,C.b,C.j,0,C.c)},
nNl(d,e){var x,w,v,u,t,s=null,r="Estimate and actual time",q="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",p="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",o="Gesch\xe4tzte und tats\xe4chliche Zeit",n=d.a.c.b.b,m=new D.e(n).j(r,q,p,o)
n=new D.e(n).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.cL(x)
n=B.d(n,s,s,s,s,s,s,s,s,s,(x==null?$.cK():x).b.f,s,s,s,s,s)
x=d.a.c
w=new D.e(x.b.b).j(r,q,p,o)
x=R.wa(x)
v=d.a.c
u=new D.e(v.b.b).glb()
v=R.wb(v)
t=y.p
u=B.h(B.a([n,E.nAN(new D.e(d.a.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.kfo(d),e,w,v,x,u)],t),C.k,s,C.b,C.j,12,C.c)
return B.h(B.a([E.avc(B.d(m,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),s),E.fy0(u)],t),C.k,s,C.b,C.j,0,C.c)},
ozY(d){var x=null
return B0.vG(B.J(x,x,x,B.tS(C.m,x,d.f,C.dZ,B.uK(),new A.llk(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lll(d),y.H)},
ozn(d){return new A.leE(d)},
nPC(d){var x
d.e.fK(I.ds)
x=d.a.c
new A.lg6().$1(x.c)
x.W()},
ozI(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.c,i=k.gjo(),h=J.hg(d.a.c.z.a[3])&&j.gne()
k=d.a.c
x=k.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b5o(B.a([E.Z9(E.AG(!1,B.b6(AY.qa,l,l,l,l,l,l,l,l,l,l,l,l,l),l,k.gdU(),x,l),x),d.giC()],v),l,w)
w=d.a.c.b.b
w=B.a([E.nAO(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.lia(d),new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aI(new A.lib(d,j),l)],v)
if(j.gj_()>0){k=B.a([],v)
x=j.a
if(x!==L.fl)k.push(E.nAx(B.d(new D.e(d.a.c.b.b).tk(x),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),new A.lic(d),!0))
for(x=j.d,x=x.gaO(x);x.B();){v=x.gF()
k.push(new E.av6(new B.N(d.a.c.c4(v),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),!0,new A.lid(d,v),l))}for(x=j.e,x=x.gaO(x);x.B();){v=x.gF()
k.push(new E.av6(new B.N(d.a.c.cW(v),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),!0,new A.lie(d,v),l))}w.push(Ag.i3(k,I.av,8,8))}if(d.a.c.e)w.push(A.oyf(d))
k=B.b6(h?Aq.ze:U.FU,l,l,l,l,l,l,l,l,l,l,l,l,l)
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
if(h){p=A.ozn(d)
x.toString
p=E.jW(B.d(new D.e(r.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,!1,l,p)
r=p}else r=l
o=E.bGI(r,k,q,K.TR,v)
x.toString
if(t.y!==L.eq){k=B.aL(w,y.l)
k.push(d.jS(new A.lif(o)))
return E.nbX(A.avb(B.h(k,C.k,l,C.b,C.j,16,C.c),l,!1,1040,!0,u),t.gdU())}k=d.c
k.toString
n=B.a2(k,l,y.w).w
k=n.a.a
if(k>=1024)m=32
else m=k>=600?24:16
k=d.a.c
return E.nbX(A.avb(new H.a5(new A.lig(m,n,w,i,o,d),l),l,!0,1040,!1,u),k.gdU())},
oyf(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nP5(d,V.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.nc1(B.d(new D.e(m.b.b).on(V.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,K.aCZ),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bc(I.L,B.a([m,E.av5(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.gom())],w),I.ax,C.y,I.L,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.aF,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mz(o)
q.D(0,r.d)
r=new V.lE(q,u).gaf(0)===0?p:s.d
v.push(new E.Da(K.b4G,r,new B.N(s.a,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,s.x,!1,p))}return B.h(B.a([x,E.nc2(v,!1,new A.l8t(d,n),m)],w),C.k,p,C.b,C.j,8,C.c)},
oyu(d,e){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cs([p],o),m=d.a.c
if(m.e)x=V.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
if(o.e){o=d.c
o.toString
o=E.cL(o)
if(o==null)o=$.cK()
o=new A.Mk(E.fAM(x,new A.l8W(),K.aad,C.n,q,o),q)}else o=new E.Z1(2,o.cW(e.e),36,q,q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c4(e.d)
v=d.a.c.b.b
u=v===G.ao?"\u060c ":" \xb7 "
t=E.wH(!0,!1,new B.a6(!0,o,q),3,4,new A.l8X(d,e),x,q,!1,q,B.d(m+u+new D.e(v).hI(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),w,q,q,q)
if(d.a.c.e)t=new B.cU(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=d.c
o.toString
o=E.cL(o)
s=(o==null?$.cK():o).a.x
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
v=B.a([F.R(E.nAS(t,B.a([new Ah.ej(w,q,new A.l8Y(d,n,e),!1,q),new Ah.ej(new D.e(v.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.l9_(d,n),!0,q)],y.P)),1)],y.p)
if(!d.a.c.e)v.push(new B.n(AX.mh,A.oyD(d,n,p),q))
return A7.ls(q,F.C(v,C.h,q,C.b,C.j,0,q,q),o,q,C.dt,q,C.fS,q,q,q,q,q,q,q,q)},
nP5(d,e){var x,w,v,u=null,t=e.gf9(e)&&J.n8(d.a.c.z.a[3],new A.l8k(e)).cK(0,new A.l7L()),s=d.a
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
return B.a([new A0.cV(x,u,u,new A.l7M(d,e,t),u,u,u,u,!1,!1),new A0.cV(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,new A.l7N(d,e),u,u,u,u,!1,!1),new A0.cV(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,new A.l7O(d,e),u,u,u,u,!0,!1)],y.r)},
oyD(d,e,f){var x,w="Task actions",v="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",u="Aufgabenaktionen",t=A.nP5(d,e),s=d.a.c.b.b,r=new D.e(s).j(w,v,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",u),q=s===G.ao?"\u060c ":" \xb7 "
s=new D.e(s).j(w,v,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",u)
x=B.aL(B.fm(t,0,B.jc(2,"count",y.S),B.aM(t).c),y.E)
x.push(AW.HK)
x.push(C.d.gb5(t))
return E.nbU(new A.l9G(r+q+f),x,s)},
bpN(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpN=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cG(),$async$bpN)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpN,w)},
nPq(d,e){return A.bpN(d,e,new A.lfS(d,e))},
ej2(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ej2=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.maP(null,new A.lfz(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ej2)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpN(d,e,new A.lfg(d,e,u)),$async$ej2)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ej2,w)},
lac(d){return A.oyQ(d)},
oyQ(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$lac=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.maP(new A.lcZ(u,d),new A.lcH(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lac)
case 2:return B.ap(null,w)}})
return B.aq($async$lac,w)},
oz6(d){return new A.lej(d)},
oFY(d){return new H.a5(new A.m3G(d),null)},
maP(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mbo(x,i))
if(v==null)v=C.aC
return E.nnh(new A.mbp(e),g,v,w,i)}return E.crN(new A.mbq(d,h,e,f,i),g,i)},
oAV(d){var x,w,v,u,t,s=null,r="Zeiterfassung",q=d.a.c,p=q.w,o=new D.e(q.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),n=B.a([],y.o)
for(x=y.a,w=0;w<2;++w){v=AJ.eL[w]
u=new D.e(d.a.c.b.b)
n.push(new E.rA(v,new B.N([u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),x))}t=E.nc0(q.gVa(),o,n,p,y.aG)
q=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
q=E.b5o(B.a([d.giC()],y.p),s,q)
return A.avb(d.jS(new A.lxz(t,d,p)),s,!1,1136,!0,q)},
nQ3(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qg(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Z9(E.AG(!1,B.b6(B1.r9,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lry(d),x,v),x)
w=F.R(B.J(v,v,v,new B.a6(!0,new H.a5(new A.lrz(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.C(B.a([x,w,E.Z9(E.AG(!1,B.b6(B2.r8,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lr6(d),u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
oAi(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.ml(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gS()
x=(a0==null?C.w:a0).Z(1)>=1.6
if(a2.length===0)return E.bGI(d,Av.tx,d,K.TR,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pt(a1,a4)
w=y.p
v=B.a([],w)
for(u=a3.a.c.nj(a1),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a3.a.c.b.b).ni(r)
p=a3.a.c
p=new D.e(p.b.b).aX(p.hq(a1)[B.b5(r)-1])
o=B.a([],w)
for(n=C.d.gaO(a2),m=new B.mb(n,new A.lqq(r));m.B();){l=n.gF().a
k=l[4]
j=a3.a.c.b.b
i=D.aW(l[3],j)
j=new D.e(j).fO(l[5])
h=new D.e(a3.a.c.b.b).fO(l[1])
g=a3.a.c
f=g.b.b===G.ao?"\u060c ":" \xb7 "
g=g.c4(l[4])
e=x?"\n"+new D.e(a3.a.c.b.b).aX(l[1]-l[5]):""
l=x?d:new B.N(new D.e(a3.a.c.b.b).aX(l[1]-l[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.L5(new B.N(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),4,new B.N(j+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new A.Mk(new A.bma(k,d),d),d,l,d,d,!1,d,!1,!0,4,d,d,d))}v.push(new E.a4R(r,new B.N(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,d))}return E.nAt(v,a0,Bd.dF,!0,new A.lqr(a3,a1),y.k)},
oB4(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Hours logged",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",k="\u8a18\u9332\u3057\u305f\u6642\u9593",j="Erfasste Stunden",i=y.k,h=J.kz(7,i)
for(x=0;x<7;++x)h[x]=B.U(B.an(e),B.av(e),B.aF(e)+x,0,0,0,0)
w=d.a.c.hq(e)
v=y.s
u=B.a([],v)
for(i=H.a_(h,0,i),t=J.P(i.a),i=i.b,s=new H.a0(t,i);s.B();){r=s.c
r=r>=0?new B.v(i+r,t.gF()):B.M(B.Z())
q=d.a.c.b.b
u.push(new D.e(q).gcr()[B.b5(r.b)-1]+" "+new D.e(q).aX(w[r.a]))}i=d.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
i=(i==null?C.w:i).Z(12)
t=d.a.c.b.b
s=new D.e(t).j(m,l,k,j)
t=C.d.aC(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=h[p]
u=d.a.c.b.b
v.push(u===G.ao?G.cd[B.b5(o)-1]:new D.e(u).gcr()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(m,l,k,j)
r=B.a([],y.n)
for(p=0;p<7;++p)r.push(w[p]/60)
u=B.a([new E.L3(u,r)],y.i)
r=new D.e(d.a.c.b.b).j(m,l,k,j)
return B.J(n,n,n,new B.a6(!0,E.nAv(180*C.i.G(i/12,1,1.6),v,r,u,new A.lxG(d)),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,t)},
lrJ(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lrJ=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.K)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.maP(new A.ls3(u,d),new A.ls4(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lrJ)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n1K(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$lrJ,w)},
lsu(d){return new A.lsG(d)},
oAs(d){return new A.lsQ(d)},
lwp(d){var x=0,w=B.ar(y.H),v
var $async$lwp=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.crN(new A.lwW(d),v,y.y),$async$lwp)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fe(G.bj)}return B.ap(null,w)}})
return B.aq($async$lwp,w)},
lpx(d,e,f,g,h,i,j){var x=null
return E.wH(!0,!1,x,1,x,new A.lqi(i,d,e,h,f,g,j),!1,x,x,x,x,B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,B.d(f.$1(i),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
oAH(d){var x,w,v,u,t,s,r,q,p=null,o="Fieldwork Studio",n="Weekly target",m="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",l="Wochenziel",k=d.a.c,j=k.b,i=B.d(new D.e(j.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
k=k.cW("maya")
x=B.d(d.a.c.cW("maya"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=d.a.c.b.b
x=E.wH(!0,!1,new B.a6(!0,new E.Z1(2,k,36,p,p),p),1,p,p,!1,p,p,p,B.d(new D.e(w).j(o,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",o),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x,p,p,p)
w=B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
k=y.p
v=E.Z5(B.a([x,E.wH(!0,!0,B4.G2,1,p,A.oAs(d),!1,p,!1,p,p,w,p,p,p)],k),i)
i=d.a.c.b.b
w=B.d(new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
i=A.lpx(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gD5(),new A.lvq(j),L.iw,j.a,y.h)
x=new D.e(d.a.c.b.b).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
u=j.d
if(u==null)u=0
t=E.Z5(B.a([i,A.lpx(d,x,new A.lvr(d),new A.lvs(j),Bi.xo,u,y.bk),A.lpx(d,new D.e(d.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lvu(),new A.lvv(j),G.i8,j.b,y.aa),A.lpx(d,new D.e(d.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.lvw(d),new A.lvx(j),Bj.GQ,j.c,y.y)],k),w)
w=d.a.c.b.b
u=B.d(new D.e(w).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=B.d(new D.e(w).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
i=B.a([B.d(N.et()?"Cmd":"Ctrl",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),B.d("K",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)],k)
i=E.wH(!0,!1,p,1,p,p,!1,p,p,p,p,w,new E.b5G(p,i,N.et()?"Command K":"Control K",p),p,p)
x=B.d(new D.e(d.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=B.a([B.d(N.et()?"Cmd":"Ctrl",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),B.d("S",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)],k)
s=E.Z5(B.a([i,E.wH(!0,!1,p,1,p,p,!1,p,p,p,p,x,new E.b5G(p,w,N.et()?"Command S":"Control S",p),p,p)],k),u)
i=d.a.c.b.b
x=E.avc(B.d(new D.e(i).j(n,m,"\u9031\u306e\u76ee\u6a19\u6642\u9593",l),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p)
w=j.e
u=new D.e(i).gn4()
r=B.h(B.a([x,E.nAM(p,5,60,5,new A.lvy(j),new D.e(i).j(n,m,"\u9031\u306e\u76ee\u6a19\u6642\u9593",l),w/60,u)],k),C.k,p,C.b,C.j,0,C.c)
u=d.a.c.b.b
w=B.d(new D.e(u).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
q=E.Z5(B.a([E.wH(!0,!1,Ay.x9,1,8,p,!1,p,p,p,p,B.d(new D.e(u).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p,p)],k),w)
w=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
return A.avb(new H.a5(new A.lvz(v,r,q,t,s,d),p),p,!1,1136,!0,E.b5o(B.a([d.giC()],k),p,w))},
oDp(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===G.ao?"\u060c ":" \xb7 "
return x},
oDx(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b5o(B.a([E.Z9(E.AG(!1,B.b6(AT.ow,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.gip(),w,x),w),new H.co(d.giC(),d.z)],y.p),x,v)
return A.avb(d.jS(new A.lNy(d)),x,!1,1136,!0,v)},
oCa(d,e,f,g){var x=null,w=new A.lEH()
return B.h(B.a([w.$2(E.avc(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),E.avc(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)),w.$3$level(B.iy(e.bl9(),d.x,x,x),f.bl9(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oCV(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jk("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj7()
v=B.aM(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lGy(k),v),v.l("b7.E"))
w=d.c
w.toString
w=E.cL(w)
t=(w==null?$.cK():w).a
w=d.c
w.toString
w=E.cL(w)
s=(w==null?$.cK():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?m:w.gS()
q=(w==null?C.w:w).Z(1)
w=new A.lG8(d,k,s,x,t)
v=C.i.G(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.cx:t.ch
n=y.p
o=F.C(B.a([new A.c5O(x,8*v,AO.ny),new F.au(1,C.R,B.d(p.toUpperCase(),AP.m7,m,m,m,m,m,m,m,m,s.w.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=j==null?m:j.a
p=d.c
p.toString
p=Q.bS(p)!==O.ab?C.ac:AH.iq
v=B.a([o,Q.fn(new A.lGz(x,d,j,s),m,C.dt,p,new H.ax(v,y.cb),m,new B.k1(t.ch,t.ay),y.d1)],n)
if(x)v.push(B.d(d.a.c.c4(j.d)+A.oDp(d)+new D.e(d.a.c.b.b).oo(k.a),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))
else{if(r!=null){p=r.a
p=p[1]===G.lc&&p[3]==="maya"}else p=!1
if(p){p=d.a.c
v.push(B.d(new D.e(p.b.b).l5(r,p.cW(r.a[3])),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))}else if(u.length===0)v.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))}v=B.h(v,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.e.$0())
else{l=p.c.jw(C.eI)
l=P.lm(new A.lGA(w),d.a.c.a.e.$0(),l,y.k)}return new H.a5(new A.lGB(d,u,new A.lH7(x,d,q,u),x,E.pJ(m,m,B.h(B.a([v,l],n),C.k,m,C.cU,C.j,8,C.c),!0,AL.lb,m,I.b3,!0,m,m)),L.iL)},
oDg(d){var x=$.dn(),w=B.U(B.an(x),B.av(x),B.aF(x)+(1-B.b5(x)),0,0,0,0)
return new H.a5(new A.lJr(d,d.a.c.jc(w),d.a.c.hq(w)),null)},
oCz(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.z.a[4]
l=l==null?n:l.b
x=e.a
w=l===x
v=m.c4(e.d)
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
q=E.cL(q)
q=Bm.ep(n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,Bn.aS,n,new B.aJ(B.dl(n,n,(q==null?$.cK():q).a.ch,n,C.ki,n,n,n,n,n,n,n,n,n,n,n,n,!0,n,n,n,n,n,n,n,n),y.aP))}else q=n
p=d.c
p.toString
p=E.cL(p)
if(p==null)p=$.cK()
p=E.fAM(t,new A.lF0(),K.aad,C.n,n,p)
o=w?M.foW:n
return new B.cU(B.J(n,n,t,E.wH(!0,!1,new B.a6(!0,new A.Mk(p,new H.ax("today-plan-lead-"+x,l)),n),1,n,new A.lF1(d,e),!1,m,!1,q,r,s,o,n,n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),new H.ax("plan-"+x,l))},
mYH(d){var x=0,w=B.ar(y.l),v
var $async$mYH=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o1L(),$async$mYH)
case 3:v=new A.bRc(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mYH,w)},
nk8(d){return AA.zF(new A.mcd(d),C.ac,null,C.ac,y.H)},
c_u:function c_u(d,e,f){this.c=d
this.d=e
this.a=f},
c_M:function c_M(){var _=this
_.e=_.d=$
_.c=_.a=null},
iE5:function iE5(d){this.a=d},
iE6:function iE6(d){this.a=d},
iEH:function iEH(d){this.a=d},
iEI:function iEI(d){this.a=d},
iK4:function iK4(d){this.a=d},
iJq:function iJq(d,e){this.a=d
this.b=e},
iFP:function iFP(d){this.a=d},
iJ9:function iJ9(d,e){this.a=d
this.b=e},
iJa:function iJa(d,e){this.a=d
this.b=e},
iFO:function iFO(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iFh:function iFh(d,e){this.a=d
this.b=e},
iFi:function iFi(d,e){this.a=d
this.b=e},
iJb:function iJb(d,e){this.a=d
this.b=e},
iJc:function iJc(d,e){this.a=d
this.b=e},
iFJ:function iFJ(d,e){this.a=d
this.b=e},
iFK:function iFK(d,e){this.a=d
this.b=e},
iFL:function iFL(d,e){this.a=d
this.b=e},
iFM:function iFM(d,e){this.a=d
this.b=e},
iFN:function iFN(d){this.a=d},
bXM:function bXM(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
ii4:function ii4(d,e){this.a=d
this.b=e},
iia:function iia(d,e){this.a=d
this.b=e},
ihY:function ihY(d,e){this.a=d
this.b=e},
ihU:function ihU(d,e){this.a=d
this.b=e},
ihQ:function ihQ(d,e){this.a=d
this.b=e},
ihH:function ihH(d,e){this.a=d
this.b=e},
ihA:function ihA(d,e){this.a=d
this.b=e},
ihI:function ihI(d,e,f){this.a=d
this.b=e
this.c=f},
ihy:function ihy(d){this.a=d},
ihz:function ihz(d,e){this.a=d
this.b=e},
kfo:function kfo(d){this.a=d},
lll:function lll(d){this.a=d},
llk:function llk(d){this.a=d},
llb:function llb(d){this.a=d},
lkX:function lkX(d){this.a=d},
lkI:function lkI(d){this.a=d},
ljQ:function ljQ(d){this.a=d},
ljP:function ljP(d,e){this.a=d
this.b=e},
ljN:function ljN(){},
ljL:function ljL(d,e){this.a=d
this.b=e},
lji:function lji(d,e){this.a=d
this.b=e},
ljO:function ljO(d){this.a=d},
leE:function leE(d){this.a=d},
lg6:function lg6(){},
lia:function lia(d){this.a=d},
lgM:function lgM(d){this.a=d},
lib:function lib(d,e){this.a=d
this.b=e},
lgL:function lgL(d){this.a=d},
lic:function lic(d){this.a=d},
lgK:function lgK(){},
lid:function lid(d,e){this.a=d
this.b=e},
lgJ:function lgJ(d){this.a=d},
lie:function lie(d,e){this.a=d
this.b=e},
lgH:function lgH(d){this.a=d},
lif:function lif(d){this.a=d},
lig:function lig(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lgG:function lgG(d,e){this.a=d
this.b=e},
l8t:function l8t(d,e){this.a=d
this.b=e},
l8p:function l8p(d){this.a=d},
l8W:function l8W(){},
l8X:function l8X(d,e){this.a=d
this.b=e},
l8Y:function l8Y(d,e,f){this.a=d
this.b=e
this.c=f},
l8G:function l8G(d,e,f){this.a=d
this.b=e
this.c=f},
l9_:function l9_(d,e){this.a=d
this.b=e},
l8k:function l8k(d){this.a=d},
l7L:function l7L(){},
l7M:function l7M(d,e,f){this.a=d
this.b=e
this.c=f},
l7C:function l7C(d,e,f){this.a=d
this.b=e
this.c=f},
l7N:function l7N(d,e){this.a=d
this.b=e},
l7O:function l7O(d,e){this.a=d
this.b=e},
l9G:function l9G(d){this.a=d},
lfS:function lfS(d,e){this.a=d
this.b=e},
lfG:function lfG(d,e){this.a=d
this.b=e},
lfz:function lfz(d){this.a=d},
lf7:function lf7(d,e){this.a=d
this.b=e},
lfg:function lfg(d,e,f){this.a=d
this.b=e
this.c=f},
lej:function lej(d){this.a=d},
lcH:function lcH(d,e){this.a=d
this.b=e},
lce:function lce(d,e){this.a=d
this.b=e},
lbP:function lbP(d,e,f){this.a=d
this.b=e
this.c=f},
lb4:function lb4(d,e){this.a=d
this.b=e},
lal:function lal(d,e){this.a=d
this.b=e},
lb5:function lb5(d,e){this.a=d
this.b=e},
laN:function laN(d,e){this.a=d
this.b=e},
lb6:function lb6(d,e){this.a=d
this.b=e},
laM:function laM(d,e){this.a=d
this.b=e},
lb7:function lb7(d,e){this.a=d
this.b=e},
laL:function laL(d,e){this.a=d
this.b=e},
lcZ:function lcZ(d,e){this.a=d
this.b=e},
lcf:function lcf(d,e){this.a=d
this.b=e},
lcg:function lcg(d,e,f){this.a=d
this.b=e
this.c=f},
lbQ:function lbQ(d){this.a=d},
m3G:function m3G(d){this.a=d},
br_:function br_(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
mbp:function mbp(d){this.a=d},
mbo:function mbo(d,e){this.a=d
this.b=e},
mbq:function mbq(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
maV:function maV(d,e){this.a=d
this.b=e},
maW:function maW(d){this.a=d},
lxz:function lxz(d,e,f){this.a=d
this.b=e
this.c=f},
lxg:function lxg(d,e,f){this.a=d
this.b=e
this.c=f},
lry:function lry(d){this.a=d},
lrz:function lrz(d,e){this.a=d
this.b=e},
lr6:function lr6(d){this.a=d},
lqr:function lqr(d,e){this.a=d
this.b=e},
lqq:function lqq(d){this.a=d},
lxG:function lxG(d){this.a=d},
lsG:function lsG(d){this.a=d},
ls4:function ls4(d,e){this.a=d
this.b=e},
ls3:function ls3(d,e){this.a=d
this.b=e},
lrV:function lrV(d,e){this.a=d
this.b=e},
lsQ:function lsQ(d){this.a=d},
lwW:function lwW(d){this.a=d},
lwQ:function lwQ(d){this.a=d},
lwy:function lwy(d){this.a=d},
lqi:function lqi(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lqb:function lqb(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lpZ:function lpZ(d,e){this.a=d
this.b=e},
lqa:function lqa(d,e,f){this.a=d
this.b=e
this.c=f},
lpL:function lpL(d,e){this.a=d
this.b=e},
lvq:function lvq(d){this.a=d},
ltn:function ltn(d,e){this.a=d
this.b=e},
lvr:function lvr(d){this.a=d},
lvs:function lvs(d){this.a=d},
ltm:function ltm(d,e){this.a=d
this.b=e},
lvu:function lvu(){},
lvv:function lvv(d){this.a=d},
ltk:function ltk(d,e){this.a=d
this.b=e},
lvw:function lvw(d){this.a=d},
lvx:function lvx(d){this.a=d},
ltj:function ltj(d,e){this.a=d
this.b=e},
lvy:function lvy(d){this.a=d},
lti:function lti(d,e){this.a=d
this.b=e},
lvz:function lvz(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aVd:function aVd(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c8P:function c8P(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jFX:function jFX(d){this.a=d},
jFO:function jFO(d,e){this.a=d
this.b=e},
aTU:function aTU(d,e){this.c=d
this.a=e},
c00:function c00(){this.d=$
this.c=this.a=null},
iMQ:function iMQ(d){this.a=d},
iMl:function iMl(d){this.a=d},
iLR:function iLR(d,e){this.a=d
this.b=e},
iMm:function iMm(d){this.a=d},
iLQ:function iLQ(d,e){this.a=d
this.b=e},
iMn:function iMn(d){this.a=d},
iLP:function iLP(d,e){this.a=d
this.b=e},
lNy:function lNy(d){this.a=d},
lMv:function lMv(d){this.a=d},
lLm:function lLm(){},
lLn:function lLn(d){this.a=d},
lLo:function lLo(d){this.a=d},
lLq:function lLq(d,e){this.a=d
this.b=e},
lLr:function lLr(d,e){this.a=d
this.b=e},
lMX:function lMX(){},
lEH:function lEH(){},
lGy:function lGy(d){this.a=d},
lH7:function lH7(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHJ:function lHJ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHv:function lHv(d){this.a=d},
lHw:function lHw(d){this.a=d},
lG8:function lG8(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lGz:function lGz(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lGA:function lGA(d){this.a=d},
lGB:function lGB(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJr:function lJr(d,e,f){this.a=d
this.b=e
this.c=f},
lJg:function lJg(d){this.a=d},
lJh:function lJh(d){this.a=d},
lF1:function lF1(d,e){this.a=d
this.b=e},
lF0:function lF0(){},
Mk:function Mk(d,e){this.c=d
this.a=e},
bma:function bma(d,e){this.c=d
this.a=e},
jMJ:function jMJ(d){this.a=d},
c5O:function c5O(d,e,f){this.c=d
this.d=e
this.a=f},
cjz:function cjz(d,e,f){this.b=d
this.c=e
this.a=f},
VJ:function VJ(d,e,f){this.c=d
this.d=e
this.a=f},
dFL:function dFL(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
jgK:function jgK(){},
drf:function drf(d,e,f){this.c=d
this.d=e
this.a=f},
ix1:function ix1(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
bry:function bry(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m_C:function m_C(){},
m_k:function m_k(d){this.a=d},
lZr:function lZr(d){this.a=d},
lZs:function lZs(d){this.a=d},
lZt:function lZt(d){this.a=d},
m01:function m01(d,e){this.a=d
this.b=e},
lYW:function lYW(d){this.a=d},
lXZ:function lXZ(d){this.a=d},
lY0:function lY0(d){this.a=d},
lY_:function lY_(d){this.a=d},
edD:function edD(d){this.a=d},
bRc:function bRc(d,e){this.c=d
this.a=e},
edz:function edz(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kO2:function kO2(d){this.a=d},
kO3:function kO3(d){this.a=d},
kO4:function kO4(d){this.a=d},
kO0:function kO0(d){this.a=d},
kO1:function kO1(d){this.a=d},
kO_:function kO_(d,e){this.a=d
this.b=e},
kNZ:function kNZ(d){this.a=d},
kNY:function kNY(d){this.a=d},
mcd:function mcd(d){this.a=d},
clU:function clU(d,e){this.c=d
this.a=e},
avb(d,e,f,g,h,i){return new E.SH(d,i,e,h,f,g,null)},
nc_(d,e,f,g,h,i){return new E.Z8(g,h,i,d,e,null,f,null)}},M,E,K,AA,D,P,AB,Aa,L,AC,AD,N,Z,AE,Ab,AF,S,G,AG,AH,AI,R,AJ,Ac,AK,Ad,A_,AL,AM,AN,AO,AP,Ae,AQ,Q,AR,AS,X,T,AT,AU,AV,Af,A0,AW,AX,Ag,AY,AZ,O,F,I,B_,B0,B1,B2,B3,B4,B5,B6,B7,B8,B9,Ba,Bb,Bc,Ah,Bd,Be,A1,Ai,A2,Bf,Bg,Bh,Bi,Bj,Bk,Bl,Bm,Bn
J=c[1]
B=c[0]
C=c[2]
A3=c[1052]
A4=c[1053]
Aj=c[1054]
Ak=c[1055]
Al=c[371]
Am=c[1064]
H=c[361]
Y=c[614]
An=c[1063]
Ao=c[1071]
U=c[1068]
Ap=c[1069]
Aq=c[1073]
Ar=c[1060]
A5=c[1067]
As=c[1119]
At=c[408]
A6=c[792]
Au=c[1066]
Av=c[1077]
V=c[360]
Aw=c[456]
Ax=c[1025]
A7=c[184]
W=c[419]
Ay=c[738]
A8=c[598]
A9=c[1120]
Az=c[529]
A=a.updateHolder(c[43],A)
M=c[1118]
E=c[70]
K=c[809]
AA=c[354]
D=c[245]
P=c[240]
AB=c[185]
Aa=c[306]
L=c[989]
AC=c[731]
AD=c[325]
N=c[192]
Z=c[279]
AE=c[386]
Ab=c[452]
AF=c[221]
S=c[330]
G=c[986]
AG=c[562]
AH=c[651]
AI=c[352]
R=c[220]
AJ=c[992]
Ac=c[284]
AK=c[991]
Ad=c[178]
A_=c[210]
AL=c[1021]
AM=c[692]
AN=c[355]
AO=c[1018]
AP=c[1019]
Ae=c[1020]
AQ=c[749]
Q=c[347]
AR=c[997]
AS=c[171]
X=c[329]
T=c[372]
AT=c[1017]
AU=c[995]
AV=c[1042]
Af=c[254]
A0=c[263]
AW=c[1010]
AX=c[624]
Ag=c[308]
AY=c[1009]
AZ=c[209]
O=c[364]
F=c[359]
I=c[381]
B_=c[275]
B0=c[236]
B1=c[1013]
B2=c[1014]
B3=c[228]
B4=c[1016]
B5=c[201]
B6=c[1005]
B7=c[1006]
B8=c[379]
B9=c[319]
Ba=c[162]
Bb=c[1030]
Bc=c[1022]
Ah=c[272]
Bd=c[637]
Be=c[864]
A1=c[1038]
Ai=c[1041]
A2=c[1039]
Bf=c[1040]
Bg=c[218]
Bh=c[163]
Bi=c[1044]
Bj=c[1045]
Bk=c[173]
Bl=c[1000]
Bm=c[311]
Bn=c[383]
A.cMd.prototype={
h(d){var x,w,v=null,u=E.cL(d)
if(u==null)u=$.cK()
x=B.S(d,C.jj)
x=x==null?v:x.as
w=E.JX(B.a([null,u.as],y.L))
return Q.bB(v,!1,new A.fyK(this,u,x!==!0),v,v,!0,v,!0,v,v,!1,v,!0,C.r,!1,w,v,v,this.f,v,O.ad,!1,v,this.r,v,v,v,v)}}
A.cMH.prototype={
h(d){var x=this,w=null,v=x.w,u=x.r,t=E.cL(d)
t=(t==null?$.cK():t).bn
return new B.cU(B.J(w,w,w,new A.b5C(u,E.wH(!0,!1,w,1,w,new A.fAm(x,v),!1,w,!1,t,w,x.d,new B.a6(!0,E.nAT(v,w,u),w),w,w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,C.o,w),w)}}
A.cM0.prototype={
h(d){var x,w=this,v=E.cL(d)
if(v==null)v=$.cK()
x=E.cL(d)
x=B.a([null,(x==null?$.cK():x).y1],y.L)
return E.nbV(E.ua(new Aa.w(x,C.n),E.nVL(!0,w.d,w.r,w.f,w.x,w.e)),v.y1)}}
A.b5C.prototype={
aS(d){return d.f!==this.f}}
A.cM5.prototype={
h(d){var x,w,v,u,t,s,r=null,q=E.cL(d)
if(q==null)q=$.cK()
x=q.b.f
w=this.d
v=w.length===0?r:B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
if(v==null)return C.an
u=x.r
if(u==null)u=14
t=x.as
if(t==null)t=1
s=q.a.cy
return new B.n(AG.ei,B.J(r,r,r,F.C(B.a([new B.u(r,u*t,B.Q(B.a9(E.mT(d,Az.dw,s,16),r,!1,r,new A.dwi(s,r),C.r,!1),r,r),r),Ab.aD,F.R(E.mf(v,r,r,x.u(s),r),1)],y.p),C.v,r,C.b,C.j,0,r,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),r)}}
A.dwi.prototype={
J(d,e){var x,w,v=e.d8(C.J),u=e.gaE()
$.B()
x=B.F()
w=this.b
x.r=w.C(w.a*0.45).gt()
x.z=AC.lQ
return d.bV(v,u/2+1,x)},
X(d){return!d.b.i(0,this.b)}}
A.c_u.prototype={
p(){return new A.c_M()}}
A.c_M.prototype={
ged(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cC(new B.dE(w,C.cK,C.bF),$.a4())}return v},
giQ(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cC(new B.dE(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.ged(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giQ()
x.k1$=w
x.id$=0
this.R()},
ciJ(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return E.bGI(v,Ar.xa,v,K.TR,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.cL(u)
if(x==null)x=$.cK()
u=w.a
return new P.qJ(u.c.a.c,u.d,new A.iE5(x),new A.iE6(w),L.lt,v)},
ciK(){return new AZ.t7(new A.iEH(this),new A.iEI(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cG(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iK4(this),null,this.a.c.a.c,null)}}
A.bXM.prototype={
h(d){var x=this,w=null
return E.wH(!0,!1,w,1,w,new A.ii4(x,d),!1,w,w,w,w,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w,B.d(x.c.fO(x.e),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))}}
A.br_.prototype={
h(d){var x,w,v=null,u=this.c,t=u?0:-48
t=B.dI(this.d?0:-48,M.dHa,v,v,0,0,t,v)
x=y.p
w=B.a([],x)
if(!u)w.push(K.aaa)
w.push(this.e)
return B.ea(new B.ac(C.N,v,C.a0,C.C,B.a([t,B.h(w,C.k,v,C.b,C.f,0,C.c)],x),v),C.m,v)}}
A.aVd.prototype={
p(){return new A.c8P(this.$ti.l("c8P<1>"))}}
A.c8P.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nAL(t,w.e,new A.jFX(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aTU.prototype={
p(){return new A.c00()}}
A.c00.prototype={
gc_(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dn()
v=P.ui(x.i(0,B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc_()
x.k1$=$.a4()
x.id$=0
this.R()},
h(d){return new B.bv(new A.iMQ(this),null,this.gc_(),null)}}
A.Mk.prototype={
h(d){return B.b9(B.Q(this.c,null,null),24,null)}}
A.bma.prototype={
h(d){var x=E.cL(d),w=(x==null?$.cK():x).a,v=C.q.a5(C.d.ei(G.bh,new A.jMJ(this)),3)
A:{if(0===v){x=w.as
break A}if(1===v){x=w.Q
break A}x=w.z
break A}return B.b9(new E.L2(E.fxZ(x,w).l3(4),K.qc.na(16),!0,null,null),16,null)}}
A.c5O.prototype={
h(d){var x,w,v,u,t,s=null,r=E.cL(d),q=(r==null?$.cK():r).a
r=Q.bS(d)!==O.ab?C.ac:B8.ip
x=this.d
w=this.c
v=w?q.as.a:q.d
u=Ac.e3(w?q.as.b:q.id,-1,C.O,1)
t=B.a([],y.V)
if(w)t.push(new B.ce(0,C.aM,q.as.a.C(0.45),C.J,x))
return A7.ls(s,s,s,s,C.aJ,new B.ai(v,s,u,s,t,s,s,C.bD),r,s,x,s,s,s,s,s,x)}}
A.cjz.prototype={
J(d,e){var x,w,v,u=this.b
if(u<=0)return
x=$.B()
w=B.F()
v=this.c
w.r=v.C(v.gbl()*u).gt()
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
A.VJ.prototype={
bl9(){var x,w,v,u,t,s=null,r=y.p,q=B.a([],r)
for(x=H.a_(this.d,0,y.l),w=J.P(x.a),x=x.b,v=new H.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=B.a([],r)
if(u.a>0)t.push(K.aaa)
t.push(u.b)
C.d.D(q,t)}return E.pJ(s,s,B.h(q,C.k,s,C.b,C.f,0,C.c),!0,this.a,s,C.H,!0,s,s)},
h(d){var x=null
return E.Z5(this.d,B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))}}
A.dFL.prototype={
h(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=E.cL(a8)
if(a7==null)a7=$.cK()
x=a7.a
w=$.dn()
v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.q.cs(C.d.aM(u,480,new A.jgK())+479,480)*480
s=this.c
r=a7.b.w
q=B.d(s.aX(t),a6,a6,a6,a6,a6,a6,a6,a6,a6,r,a6,a6,a6,a6,a6)
p=y.p
o=B.a([],p)
for(u=H.a_(u,0,y.S),n=J.P(u.a),u=u.b,m=new H.a0(n,u),l=x.ch,k=y.O,j=this.e,i=x.ay,h=s.a===G.ao,g=w.a,f=w.b,w=w.c;m.B();){e=m.c
e=e>=0?new B.v(u+e,n.gF()):B.M(B.Z())
d=e.a
a0=e.b
e=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
e=s.gcr()[B.b5(e)-1]
a1=s.aX(a0)
a2=""+d
a3=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a3=a3.a===g&&a3.b===f&&a3.c===w
if(j){a4=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a4=(h?G.cd[B.b5(a4)-1]:s.gcr()[B.b5(a4)-1])[0]}else{a4=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a4=h?G.cd[B.b5(a4)-1]:s.gcr()[B.b5(a4)-1]}a5=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a2=B.h(B.a([new F.bn(1,C.a8,new A.drf(a0/t,a3,new H.ax("today-day-slot-"+a2,k)),a6),new B.N(a4,a6,r.yz(a5.a===g&&a5.b===f&&a5.c===w?i:l,0),a6,a6,a6,a6,a6,a6,a6,1,a6,a6,a6,a6,a6,new H.ax("today-day-label-"+a2,k))],p),C.h,a6,C.b,C.j,8,C.c)
o.push(new F.bn(1,C.a8,new B.di(new B.fZ(a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,e+", "+a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6,a6,a6,a6),!1,!1,a6,!0,!1,a2,a6),a6))}return E.pJ(a6,a6,B.h(B.a([q,F.R(F.C(o,C.k,A1.AG,C.b,C.j,0,a6,a6),1)],p),C.k,a6,C.b,C.j,4,C.c),!0,L.iM,a6,AM.f3,!1,a6,a6)}}
A.drf.prototype={
h(d){var x,w=null,v=E.cL(d),u=(v==null?$.cK():v).a,t=this.d?u.as:u.Q
v=t.a
x=AS.rK(v,B.a([u.d],y.Z),3)
return B.Q(new B.u(14,w,new H.a5(new A.ix1(this,u,x,x.i(0,v)?t.c:B.dH(I.fQ,x)),w),w),w,w)}}
A.bry.prototype={
gfi(){var x=this.d
return x===$?this.d=AB.zI(new A.m_C()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.R()},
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
return B.ae(E.crN(new A.m_k(r),p,y.y),$async$cG)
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
bv(d){return this.bmG(d)},
bmG(d){var x=0,w=B.ar(y.H),v,u=this,t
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
dt(d){return this.cHi(d)},
cHi(d){var x=0,w=B.ar(y.H),v=this,u,t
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
hl(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===G.d7){v=v.as
v=(v==null?w:v.ghT())===!0&&x.a.c.jz()}else v=u
else v=u
else v=u
if(v){AF.wp()
v=x.gfi()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.n1K(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
ec(){var x=0,w=B.ar(y.H),v=this,u
var $async$ec=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(G.bj),$async$ec)
case 2:if(v.c!=null&&v.a.c.r===G.bj){u=v.a.c
u.fe(G.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ec,w)},
i5(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.CW!=null)return
x=p.c
x.toString
n=n.b.b
w=new D.e(n).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
n=B.d(new D.e(n).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=B.a([],y.c)
for(u=0;u<4;++u){t=G.bJ[u]
s=new D.e(p.a.c.b.b)
v.push(new S.bV([s.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),s.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),s.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),s.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t.a],o,o,new A.m01(p,t),o,C.ap,o,!0,o))}v.push(new S.bV(new D.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,A.lsu(p),o,C.ap,o,!0,o))
v.push(new S.bV(new D.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),o,o,p.gip(),o,C.ap,o,!0,o))
s=p.a.c
if(s.as!=null){s=new D.e(s.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
r=p.c
r.toString
q=N.et()
v.push(new S.bV(s,o,o,p.gi9(),o,C.ap,Z.ie(r,new B.cG(C.cT,!N.et(),!1,!1,q,C.aO),!0),!0,o))}E.o4p(v,x,n,w)},
giC(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.aa,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Z9(E.AG(!1,B.b6(Y.h3,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=N.et()
v=r+"  "+Z.ie(w,new B.cG(C.f8,!N.et(),!1,!1,v,C.aO),!0)
v=E.Z9(E.AG(!1,B.b6(AK.r6,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,v,t),v)
r=v}return r},
jS(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.y.a){case 1:r=d.$0()
break
case 2:x=B.b6(Am.FV,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=r.b.b
v=B.d(new D.e(w).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=B.d(new D.e(w).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
u=this.c
u.toString
v=E.bGI(E.jW(B.d(Q.T(u).ghQ(),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),Bc.v7,!1,s,r.gdU()),x,w,K.aac,v)
r=v
break
case 0:r=new D.e(r.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(t=0;t<4;++t)x.push(M.dGR)
r=B.J(s,s,s,B.h(x,C.k,s,C.b,C.j,8,C.c),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bv(new A.lYW(this),null,this.a.c,null)}}
A.edD.prototype={
h(d){var x,w,v=null,u=E.cL(d)
if(u==null)u=$.cK()
x=u.a
w=E.fxZ(x.as,x)
return B.J(v,v,v,F.C(B.a([B.b9(new E.L2(w,K.qc.na(40),!0,B.Q(B.b6(B7.r7,v,v,w.e,v,v,v,v,v,v,v,18,v,v),v,v),v),40,v),new F.au(1,C.R,B.d("Stint",v,v,v,v,v,v,v,v,v,u.b.c,v,v,v,v,v),v)],y.p),C.h,v,C.b,C.j,12,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,"Stint",v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)}}
A.bRc.prototype={
p(){return new A.edz(new B.al(null,y.t))}}
A.edz.prototype={
gfz(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oG()
w=P.uy(x,v.a.c,$.oa0())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfz().m()
this.R()},
h(d){return new B.bv(new A.kO2(this),null,this.gfz().b,null)}}
A.clU.prototype={
p(){var x=null,w=y.z
return new A.bry(new F.cC(I.bw,$.a4()),new B.al(x,y.f),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["~(k0)","a4Q(c)","A(ha)","~()","bX<~>()","eH(c,D)","a5()","Z7<~>(b(c))","~(ew)","Da(c)","b8(c,cC,~()?)","a5(c,b?)","ka<l>(c,D)","bC(c,Y<V>,b?)","SH(c)","k9<a8?>(c,b?)","LZ(c)","ave()","yo(c,D)","br_(c,x)","b5A(c,W<x>)","b5w(c,ck)","ava(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","b5P(c,ck)","b5z(c)","fg(c)","~(el)","ho(c,b?)","hv(c,D)","hv(c)","~(Y<en>)","aTU(c)","~(eS)","l(ef)","~(ef)","VJ(c,iF<aX>)","~(bV)","b5M(c,~(~()))","a4X(b)","av3(c,b?)","a4W(dC)","~(ek)"])
A.fyK.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=this.b,j=new Aa.w(B.a([null,k.as],y.L),e),i=E.wI(j,E.uJ(k,K.iT,e,this.c,A8.ai,!1,l),k.d.a,A8.ai),h=j.gbg()
h=h==null?l:h.b
if(h==null)h=76
x=k.b
w=x.r
h=E.tR(d,h,w,l)
x=x.x
v=E.tR(d,0,x,l)
u=B.S(d,C.z)
u=u==null?l:u.gS()
if(u==null)u=C.w
t=w.r
t.toString
t=u.Z(t)
u=w.as
if(u==null)u=1
s=B.S(d,C.z)
s=s==null?l:s.gS()
if(s==null)s=C.w
r=j.gaq()
q=s.Z(r==null?18:r)
s=j.gdk()
v=E.Ad(j,1/0,1/0,h+v,0)
h=j.gic()
r=k.c
r=k.e.na(48+r.b*r.c)
k=j.V(d.q(y.I).w)
if(k==null)k=As.RV
p=y.p
o=B.a([],p)
n=i.e
m=this.a
C.d.D(o,B.a([new B.u(l,Math.max(q,t*u),B.Q(B.bs(m.e,new B.bb(q,l,l,l,l,n,l,l,l)),l,l),l),Ab.aD],p))
o.push(F.R(E.mf(m.c,2,C.X,w.I(j.gH()).u(n),l),1))
w=B.a([F.C(o,C.v,l,C.b,C.j,0,l,l)],p)
C.d.D(w,B.a([AE.ar,E.mf(m.d,1,l,x.u(B.z(n,i.a,0.25)),C.bV)],p))
return new Q.bC(s,O.a7,new B.t(v,new E.tF(i,r,!0,h,new B.n(k,B.h(w,C.k,l,C.cU,C.f,0,C.c),l),l),l),l)},
$S:z+13}
A.fAm.prototype={
$0(){return this.b.$1(!this.a.r)},
$S:0}
A.iE5.prototype={
$2(d,e){var x=null
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,this.a.b.w,C.a1,x,x,x,x)},
$S:59}
A.iE6.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
v=v.cW(x)
w=t[0]
return E.cMj(!0,null,x==="maya",e.c,v,t[3],u,w)},
$S:z+22}
A.iEH.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iEI.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.R(E.a4V(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.AG(!1,Ax.qb,x,f,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+10}
A.iK4.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iJq(x,v),null,v,null)},
$S:12}
A.iJq.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0="Task details",a1="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a2="Estimate (minutes)",a3="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a4="Sch\xe4tzung (Minuten)",a5="Priority",a6="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a7="Priorit\xe4t",a8=this.a,a9=this.b,b0=a8.a.c.a.c.jG(a9.b.a),b1=a8.a.c.a.c,b2=b1.x===G.h7,b3=a9.b,b4=a9.c?a9.jl(new D.e(b1.b.b)):C.dE
b1=a8.a
x=b1.c
w=E.b5o(C.aC,a8.giv(),B.d(new D.e(x.a.c.b.b).j(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
if(b2){x=a8.ciK()
v=x
x=b1
b1=v}else{b1=x.c
b1.toString
x=N.et()
x=Z.ie(b1,new B.cG(C.cT,!N.et(),!1,!1,x,C.aO),!0)
b1=a9.ghT()?a8.a.c.gi9():d
u=a8.a
x=E.Z9(E.zw(!1,B.d(new D.e(u.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),Au.pj,!1,d,b1),x)
b1=x
x=u}x=x.c.a.c
u=x.b.b
t=new D.e(u).j(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
s=x.x
r=y.Q
q=y.p
s=B.a([E.nc0(x.gV9(),t,B.a([new E.rA(G.xY,B.d(new D.e(u).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r),new E.rA(G.h7,B.d(new D.e(u).pJ(b0.length),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r)],y.x),s,y.m)],q)
if(b2)s.push(a8.ciJ())
else{x=E.nc1(B.d(b3.a,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.b6(A5.aBL,d,d,d,d,d,d,d,d,d,d,d,d,d),d)
u=new D.e(a8.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.a4V(d,!1,a8.ged(),!0,d,b4.v(0,"title"),d,d,d,d,d,d,d,u,d,1,d,!1,new A.iJ9(a8,a9),d,d,d,d,d)
t=new D.e(a8.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.a4V(d,!1,a8.giQ(),!0,d,d,d,d,d,d,d,d,d,t,d,7,3,!1,new A.iJa(a8,a9),d,d,d,d,d)
r=new D.e(a8.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.U(2020,1,1,0,0,0,0)
o=B.U(2040,12,31,0,0,0,0)
o=E.nAz($.dn(),b4.v(0,"due"),p,r,o,a9.gqG(),b3.f)
r=B.d(new D.e(a8.a.c.a.c.b.b).j(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
p=C.q.G(b3.r,5,480)
p=B.a([new B.a6(!0,new E.a4S(r,!0,d),d),new B.a7(C.F,d,d,E.nAR(480,5,new A.iJb(a9,b3),new D.e(a8.a.c.a.c.b.b).j(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),5,p),d)],q)
n=b4.v(0,"estimate")
if(n!=null)p.push(A.nAC(n))
r=B.h(p,C.k,d,C.b,C.j,0,C.c)
p=a8.a.c.a.c.b.b
m=B.d(new D.e(p).j(a5,a6,"\u512a\u5148\u5ea6",a7),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
p=new D.e(p).j(a5,a6,"\u512a\u5148\u5ea6",a7)
l=y.W
k=B.cs([b3.w],l)
j=B.a([],y.u)
for(i=y.J,h=0;h<3;++h){g=L.j3[h]
f=new D.e(a8.a.c.a.c.b.b)
j.push(new E.rA(g,new B.N([f.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),f.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),f.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][g.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),i))}p=B.h(B.a([new B.a6(!0,new E.a4S(m,!0,d),d),E.nbY(!0,new A.iJc(a9,b3),j,k,p,l)],q),C.k,d,C.b,C.j,0,C.c)
m=B.d(new D.e(a8.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
l=B.a([],q)
for(k=b3.x.a,h=0;h<3;++h){e=G.hQ[h]
j=new D.e(a8.a.c.a.c.b.b)
l.push(new E.av6(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][e.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k.k(0,e),new A.iFJ(a9,e),d))}m=B.h(B.a([new B.a6(!0,new E.a4S(m,!0,d),d),Ag.i3(l,I.av,8,8)],q),C.v,d,C.b,C.j,0,C.c)
l=b3.y
k=a8.a.c.a.c.b.b
j=b3.z
k=B.a([new B.cU(B.J(d,d,l,E.wH(!0,!1,d,1,d,new A.iFK(a9,b3),!1,d,!1,d,d,B.d(new D.e(k).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.a6(!0,new B.fK(!0,E.cLZ(!1,new A.iFL(a9,b3),d,!1,l),d),d),d,d),!1,d,d,d,d,d,!1,d,!1,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,C.o,d),d),new A.cMH(B.d(new D.e(k).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),j,new A.iFM(a9,b3),d)],q)
if(j){l=a8.a.c.a.c.b.b
k.push(new A.bXM(new D.e(l),new D.e(l).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b3.Q,new A.iFN(a9),d))}C.d.D(s,B.a([new B.a7(C.F,d,d,x,d),u,t,new H.a5(new A.iFO(a8,b3,b4,a9),d),o,r,p,m,E.Z5(k,d)],q))}return F.pL(!1,A.avb(B.h(s,C.k,d,C.b,C.j,24,C.c),b1,!1,640,!0,w),new A.iFP(a8),y.X)},
$S:z+15}
A.iFP.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iJ9.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iJa.prototype={
$1(d){return this.b.oP(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iFO.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gS()
w=(x==null?C.w:x).Z(1)<1.5}else w=!1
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
s=E.nbQ(x.a.c.a.c.gkX(),q.v(0,"project"),l,v,new A.iFh(p,u),s,!0,u.d,o)
v=x.a.c.a.c.b.b
n=new D.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new D.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=B.a([],t)
for(r=0;r<5;++r)t.push(G.bS[r].a)
return F.bc(I.L,B.a([new B.u(k,l,s,l),new B.u(k,l,E.nbQ(x.a.c.a.c.gkU(),q.v(0,"assignee"),v,n,new A.iFi(p,u),t,!0,u.e,o),l)],y.p),I.av,C.y,I.L,24,16,l)},
$S:z+5}
A.iFh.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:1}
A.iFi.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:1}
A.iJb.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oz(C.i.a1(d))
x.W()}},
$S:91}
A.iJc.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d.gai(d))
x.W()
return null},
$S:z+30}
A.iFJ.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iFK.prototype={
$0(){var x=this.a,w=this.b
x.b=w.n_(!w.y)
x.W()
return null},
$S:0}
A.iFL.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d===!0)
x.W()
return null},
$S:23}
A.iFM.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iFN.prototype={
$1(d){var x=this.a
x.b=x.b.oE(d)
x.W()
return null},
$S:2}
A.ii4.prototype={
$0(){return this.blv()},
blv(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new Q.ew(C.q.cs(o,60),C.q.a5(o,60),0)
o=new A.iia(q,p)
u=v.b
t=y.j
x=B.a2(u,C.aa,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.ae(E.nnh(o,u,B.a([new B.aI(new A.ihH(q,p),null)],y.p),s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.ae(E.crN(new A.ihI(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.f.$1(r.a*60+r.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.iia.prototype={
$1(d){return new Af.fg(new A.ihY(this.a,this.b),null)},
$S:7}
A.ihY.prototype={
$2(d,e){var x=this.a
return E.nAW(this.b.d,1,new A.ihU(x,e),null,x.a)},
$S:z+37}
A.ihU.prototype={
$1(d){return this.b.$1(new A.ihQ(this.a,d))},
$S:z+8}
A.ihQ.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ihH.prototype={
$1(d){var x=null
return E.zw(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ihA(this.a,d))},
$S:z+9}
A.ihA.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.ihI.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.bGo(B.a([E.av5(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.ihy(d)),E.zw(!1,B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ihz(this.a,d))],y.p),u,v)},
$S:z+1}
A.ihy.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.ihz.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.kfo.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d))},
$S:4}
A.lll.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iT()},
$S:96}
A.llk.prototype={
$1(d){return A.nk8(new A.llb(this.a))},
$S:106}
A.llb.prototype={
$1(d){var x=this.a
return new B.bv(new A.lkX(x),null,x.a.c,null)},
$S:137}
A.lkX.prototype={
$2(d,e){return new H.a5(new A.lkI(this.a),null)},
$S:z+11}
A.lkI.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return R.vX(new A.ljL(w,x),new A.ljN(),new A.ljO(w),new A.ljP(w,x),462,new A.ljQ(w),v,null,y.N)},
$S:z+12}
A.ljQ.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:61}
A.ljP.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.ozI(x),this.b)},
$S:7}
A.ljN.prototype={
$1(d){return E.nbW(d,null,y.H)},
$S:z+7}
A.ljL.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new H.a5(new A.lji(e,x),null),this.b)},
$S:89}
A.lji.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c_u(this.b,x,new H.ax(x,y.O))}return x},
$S:10}
A.ljO.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.b5o(C.aC,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===L.eq&&t.gjo().length!==0
x=B.b6(B6.v2,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.avb(A.oFY(B_.oY(E.nAB(v,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,!1,1040,!1,s)},
$S:z+14}
A.leE.prototype={
$0(){return A.nPC(this.a)},
$S:0}
A.lg6.prototype={
$1(d){return d.lm()},
$S:z+0}
A.lia.prototype={
$1(d){var x=this.a.a.c
new A.lgM(d).$1(x.c)
x.W()
return null},
$S:1}
A.lgM.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lib.prototype={
$1(d){var x,w=null,v=this.a,u=A.oz6(v),t=this.b,s=t.gj_(),r=v.a
if(s===0)t=new D.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new D.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(s).dI(t.gj_())+")"}u=E.jW(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),U.G0,!1,w,u)
t=v.a.c
s=t.e
r=B.b6(s?Y.es:Ap.tw,w,w,w,w,w,w,w,w,w,w,w,w,w)
t=t.b.b
x=[u,E.jW(B.d(s?new D.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),r,!1,w,new A.lgL(v))]
return Ad.tq(C.d.gai(x),w,w,8,C.d.gb5(x),4)},
$S:z+16}
A.lgL.prototype={
$0(){return this.a.a.c.oW()},
$S:0}
A.lic.prototype={
$1(d){var x=this.a.a.c
new A.lgK().$1(x.c)
x.W()
return null},
$S:3}
A.lgK.prototype={
$1(d){return d.a=L.fl},
$S:z+0}
A.lid.prototype={
$1(d){var x=this.a.a.c
new A.lgJ(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lgJ.prototype={
$1(d){return d.d=d.d.dW(B.cs([this.a],y.X))},
$S:z+0}
A.lie.prototype={
$1(d){var x=this.a.a.c
new A.lgH(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lgH.prototype={
$1(d){return d.e=d.e.dW(B.cs([this.a],y.X))},
$S:z+0}
A.lif.prototype={
$0(){return this.a},
$S:z+17}
A.lig.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=e.b,r=u.a
s=s-2*r>1040?s-r-1040:r
x=B.aL(u.c,y.l)
w=u.d
v=w.length
if(v===0)x.push(u.e)
else x.push(E.avc(B.d(new D.e(u.f.a.c.b.b).oj(v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t))
v=y.p
return B9.t8(0,t,C.m,t,C.u,t,I.h5,t,t,t,!1,t,C.x,!1,B.a([new F.Ci(new B.af(r,8,s,48+u.b.r.d),new Ba.LY(B.a([new Bg.oc(B.h(x,C.k,t,C.b,C.j,16,C.c),t),Bh.Jh(new A.lgG(w,u.f),w.length,t)],v),t),t)],v))},
$S:z+18}
A.lgG.prototype={
$2(d,e){var x=this.a,w=x[e]
return new A.br_(e===0,e===x.length-1,A.oyu(this.b,w),new H.ax("task-well-row-"+w.a,y.O))},
$S:z+19}
A.l8t.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.r)
for(x=J.P(e),w=this.b;x.B();)t.push(w[x.gF()])
return E.nbU(new A.l8p(v),t,u)},
$S:z+20}
A.l8p.prototype={
$2(d,e){return E.AG(!1,A6.nS,null,e.e,new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),null)},
$S:z+21}
A.l8W.prototype={
$2(d,e){var x=null
return B.a9(x,x,!1,x,new A.cjz(e,d,x),A9.xS,!1)},
$S:501}
A.l8X.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l8Y.prototype={
$0(){var x=this.a,w=this.b
return A.bpN(x,w,new A.l8G(x,w,this.c))},
$S:0}
A.l8G.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c.y)},
$S:0}
A.l9_.prototype={
$0(){return A.nPq(this.a,this.b)},
$S:0}
A.l8k.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.l7L.prototype={
$1(d){return d.y},
$S:z+2}
A.l7M.prototype={
$0(){var x=this.a,w=this.b
return A.bpN(x,w,new A.l7C(x,w,this.c))},
$S:0}
A.l7C.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c)},
$S:0}
A.l7N.prototype={
$0(){return A.ej2(this.a,this.b)},
$S:0}
A.l7O.prototype={
$0(){return A.nPq(this.a,this.b)},
$S:0}
A.l9G.prototype={
$2(d,e){var x=this.a
return E.Z9(E.AG(!1,A6.nS,null,e.e,x,null),x)},
$S:z+23}
A.lfS.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oH(this.b),u=w.gfi(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.n1K(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lfG(w,v))},
$S:0}
A.lfG.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oR(this.b)
x.z=w.giV()
x.W()
return null},
$S:0}
A.lfz.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bh[w]
t.push(new E.L5(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.Mk(new A.bma(v.a,u),u),u,u,u,new A.lf7(d,v),!1,u,!1,!0,1,u,u,u))}return E.Z5(t,u)},
$S:z+24}
A.lf7.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lfg.prototype={
$0(){return this.a.a.c.ow(this.b,this.c)},
$S:0}
A.lej.prototype={
$0(){return A.lac(this.a)},
$S:9}
A.lcH.prototype={
$1(d){return new Af.fg(new A.lce(this.a,this.b),null)},
$S:z+25}
A.lce.prototype={
$2(d,e){return B.h(B.a([new H.a5(new A.lbP(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:126}
A.lbP.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gS()
w=e.b/(x==null?C.w:x).Z(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.G)
for(q=y.d,p=0;p<3;++p){o=L.iV[p]
n=new D.e(x.a.c.b.b)
r.push(new E.yA(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.fA2(r,u,new A.lb4(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.F)
for(m=y.q,p=0;p<3;++p){o=L.iZ[p]
l=new D.e(x.a.c.b.b)
n.push(new E.yA(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.fA2(n,u,new A.lb5(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(G.bh[p].a)
l=x.a.c
k=y.N
m=E.nbP(j,j,l.gkX(),r,new A.lb6(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(G.bS[p].a)
return F.bc(I.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.nbP(j,j,x.a.c.gkU(),l,new A.lb7(t,q),n,j,t.d,k),j)],y.p),I.av,C.y,I.L,16,24,j)},
$S:z+5}
A.lb4.prototype={
$1(d){return this.b.$1(new A.lal(this.a,d))},
$S:z+26}
A.lal.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lb5.prototype={
$1(d){return this.b.$1(new A.laN(this.a,d))},
$S:z+41}
A.laN.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lb6.prototype={
$1(d){return this.b.$1(new A.laM(this.a,d))},
$S:17}
A.laM.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lb7.prototype={
$1(d){return this.b.$1(new A.laL(this.a,d))},
$S:17}
A.laL.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.lcZ.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.av5(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lcf(w,d)),E.zw(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lcg(this.a,w,d))],y.p)},
$S:195}
A.lcf.prototype={
$0(){A.nPC(this.a)
this.b.$0()},
$S:0}
A.lcg.prototype={
$0(){var x=this.b.a.c
new A.lbQ(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lbQ.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m3G.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+28}
A.mbp.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+29}
A.mbo.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mbq.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.maV(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a3(u.c.$1(d),C.m,t,C.u,t,t,t,t,t,t,!1,C.x)
w=B.a([],y.p)
v=J.cv(r)
if(v.gaf(r)>1)C.d.D(w,v.qe(r,v.gaf(r)-1))
w.push(E.av5(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.maW(d)))
if(v.gf9(r))w.push(v.gb5(r))
return E.bGo(w,x,s)},
$S:z+1}
A.maV.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.maW.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lxz.prototype={
$0(){return new H.a5(new A.lxg(this.a,this.b,this.c),null)},
$S:z+6}
A.lxg.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=e.b,m=n>=760,l=y.p,k=B.a([],l),j=this.a,i=this.b
if(m)k.push(F.C(B.a([F.R(j,1),new B.u(280,o,A.nQ3(i),o)],l),C.h,o,C.b,C.j,32,o,o))
else C.d.D(k,B.a([j,A.nQ3(i)],l))
switch(this.c.a){case 0:n=i.c
n.toString
n=E.cL(n)
x=(n==null?$.cK():n).b
n=i.a.c
w=n.jc(n.Q)
n=i.a.c
v=n.b.e
u=B3.vc(n)
n=i.c
n.toString
n=B.S(n,C.z)
n=n==null?o:n.gS()
t=(n==null?C.w:n).Z(1)
n=i.a.c.b.b
j=new D.e(n).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(n).gn4()
r=E.nAF(o,j,o,u.b,o,new D.e(n).ps(w,v),160*C.i.G(t,1,1.6),u.a,s)
s=i.a.c.b.b
q=B.h(B.a([B.d(new D.e(s).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),o,o,o,o,o,o,o,o,o,x.w,o,o,o,o,o),B.d(new D.e(s).aX(v),o,o,o,o,o,o,o,o,o,x.d,o,o,o,o,o),B.d(new D.e(i.a.c.b.b).oV(w,v),o,o,o,o,o,o,o,o,o,x.f,o,o,o,o,o)],l),C.v,o,C.b,C.j,4,C.c)
s=B.a([],l)
if(t>1.4)C.d.D(s,B.a([B.Q(r,o,o),q],l))
else s.push(F.C(B.a([r,F.R(q,1)],l),C.h,o,C.b,C.j,24,o,o))
if(w>0)s.push(A.oB4(i,i.a.c.Q))
n=A.lsu(i)
s.push(E.zw(!1,B.d(new D.e(i.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),W.el,!1,o,n))
s=B.h(s,C.k,o,C.b,C.j,12,C.c)
i=A.oAi(i,m)
n=m?F.C(B.a([F.R(s,2),F.R(i,3)],l),C.v,o,C.b,C.j,24,o,o):B.h(B.a([s,i],l),C.k,o,C.b,C.j,24,C.c)
break
case 1:n=m?(n-24)/2:o
p=A.owo(i)
if(n==null){n=B.a([new A_.hI(A.nOh(i),150,8,o),A.nNV(i)],l)
if(p!=null)n.push(p)
n.push(A.nNl(i,220))}else{j=B.aL(A.nOh(i),y.l)
if(p!=null)j.push(p)
n=B.a([new A_.hI(j,150,8,o),new A_.hI(B.a([A.nNV(i),A.nNl(i,Math.max(220,n*7/12-42))],l),300,24,o)],l)}n=B.h(n,C.k,o,C.b,C.j,24,C.c)
break
default:n=o}k.push(n)
return B.h(k,C.k,o,C.b,C.j,24,C.c)},
$S:16}
A.lry.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lrz.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.cL(p)
x=(p==null?$.cK():p).b.r
p=this.b
w=B.bd(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gS()
t=B5.ks(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).oZ(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:98}
A.lr6.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lqr.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:113}
A.lqq.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:90}
A.lxG.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:4}
A.lsG.prototype={
$0(){return A.lrJ(this.a)},
$S:9}
A.ls4.prototype={
$1(d){return new A.aTU(this.a.a.c,this.b)},
$S:z+31}
A.ls3.prototype={
$1(d){var x=null
return B.a([E.zw(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),W.el,!1,x,new A.lrV(this.a,d))],y.p)},
$S:200}
A.lrV.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ou(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lsQ.prototype={
$0(){return A.lwp(this.a)},
$S:9}
A.lwW.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bGo(B.a([E.av5(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lwQ(d)),E.zw(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lwy(d))],y.p),x,v)},
$S:z+1}
A.lwQ.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lwy.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lqi.prototype={
$0(){return this.blK()},
blK(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.maP(new A.lqa(p,u,r),new A.lqb(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lqb.prototype={
$1(d){var x=this,w=x.f
return new A.aVd(x.b,x.c,x.d,x.e,new A.lpZ(x.a,w),null,w.l("aVd<0>"))},
$S(){return this.f.l("aVd<0>(c)")}}
A.lpZ.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lqa.prototype={
$1(d){var x=null
return B.a([E.zw(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lpL(this.a,d))],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lpL.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lvq.prototype={
$1(d){var x=this.a
new A.ltn(x,d).$0()
x.W()
return null},
$S:z+32}
A.ltn.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lvr.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vw(d)},
$S:4}
A.lvs.prototype={
$1(d){var x=this.a
new A.ltm(x,d).$0()
x.W()
return null},
$S:8}
A.ltm.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lvu.prototype={
$1(d){return d.c},
$S:z+33}
A.lvv.prototype={
$1(d){var x=this.a
new A.ltk(x,d).$0()
x.W()
return null},
$S:z+34}
A.ltk.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lvw.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:304}
A.lvx.prototype={
$1(d){var x=this.a
new A.ltj(x,d).$0()
x.W()
return null},
$S:3}
A.ltj.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lvy.prototype={
$1(d){var x=this.a
new A.lti(x,d).$0()
x.W()
return null},
$S:8}
A.lti.prototype={
$0(){return this.a.e=C.i.a1(this.b*60)},
$S:0}
A.lvz.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.C(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.aa,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:47}
A.jFX.prototype={
$1(d){var x=this.a
x.n(new A.jFO(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jFO.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iMQ.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qL(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.nAA($.dn(),p.v(0,"start"),m,o,l,q.gpC(),n),E.Z5(B.a([new A.bXM(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iMl(t),u)],k),u)],k)
x=p.v(0,"end")
if(x!=null)k.push(A.nAC(x))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.C)
for(m=y.Y,w=0;w<3;++w){v=G.bh[w]
n.push(new E.yA(v.a,new B.N(D.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.fA2(n,o,new A.iMm(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.a4V(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,u,s,u,5,2,!1,new A.iMn(t),u,u,u,u,u))
return B.h(k,C.k,u,C.b,C.f,16,C.c)},
$S:85}
A.iMl.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLR(x,d).$0()
w.W()
return null},
$S:2}
A.iLR.prototype={
$0(){return this.a.gc_().c=this.b},
$S:0}
A.iMm.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLQ(x,d).$0()
w.W()
return null},
$S:1}
A.iLQ.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iMn.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLP(x,d).$0()
w.W()
return null},
$S:1}
A.iLP.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.lNy.prototype={
$0(){return new H.a5(new A.lMv(this.a),null)},
$S:z+6}
A.lMv.prototype={
$2(b6,b7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2=null,b3="\u060c ",b4=" \xb7 ",b5=B.S(b6,C.z)
b5=b5==null?b2:b5.gS()
x=(b5==null?C.w:b5).Z(1)
w=b7.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===G.ao?b3:b4
b5=this.a
t=b5.a.c.gnN()
s=new D.e(b5.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=y.p
q=B.a([],r)
if(t.length===0)q.push(E.wH(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.oCz(b5,t[o]))
p=b5.a.c.b.b
m=B.d(new D.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
p=n===0?b2:new D.e(p).nY(new B.aV(t,new A.lLm(),B.aM(t).l("aV<1>")).gaf(0),t.length)
p=p==null?b2:B.d(p,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
q.push(E.wH(!0,!1,M.foI,1,b2,new A.lLn(b5),!1,b2,b2,b2,p,m,b2,b2,b2))
l=new A.VJ(s,q,AU.ik)
k=b5.a.c.gnZ()
q=new D.e(b5.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
s=B.a([],r)
if(k.length===0)s.push(E.wH(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=H.a_(k,0,y._),n=J.P(p.a),p=p.b,m=new H.a0(n,p),j=y.w,i=y.O;m.B();){h=m.c
h=h>=0?new B.v(p+h,n.gF()):B.M(B.Z())
g=h.b
f=g.a
e=f[4]
d=b5.a.c.b.b
a0=D.aW(f[3],d)
d=new D.e(d).nM(g)
a1=b5.c
a1.toString
a1=B.a2(a1,C.z,j)
a1=a1==null?b2:a1.w
a1=a1==null?b2:a1.gS()
if((a1==null?C.w:a1).Z(1)>=1.5)a1="\n"
else a1=b5.a.c.b.b===G.ao?b3:b4
s.push(new E.L5(new B.N(a0,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.N(d+a1+b5.a.c.c4(f[4]),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.Mk(new A.bma(e,b2),new H.ax("today-blocks-lead-"+h.a,i)),b2,b2,b2,b2,!1,b2,!1,!0,2,b2,b2,b2))}s.push(E.wH(!0,!1,M.foT,1,b2,new A.lLo(b5),!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
a2=new A.VJ(q,s,A2.nx)
a3=b5.a.c.gmJ()
s=new D.e(b5.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(a3.length===0)q.push(E.wH(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=a3.length,o=0;o<a3.length;a3.length===p||(0,B.H)(a3),++o){a4=a3[o]
n=b5.a.c.b.b
m=D.aW(a4.b,n)
n=new D.e(n).gcr()[B.b5(a4.f)-1]
h=b5.c
h.toString
h=B.a2(h,C.z,j)
h=h==null?b2:h.w
h=h==null?b2:h.gS()
if((h==null?C.w:h).Z(1)>=1.5)h="\n"
else h=b5.a.c.b.b===G.ao?b3:b4
q.push(new E.L5(new B.N(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.N(n+h+b5.a.c.c4(a4.d),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.Mk(Aj.C8,new H.ax("today-later-lead-"+a4.a,i)),b2,b2,b2,new A.lLq(b5,a4),!1,b2,!1,!0,2,b2,b2,b2))}a5=new A.VJ(s,q,A2.nz)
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
break A}q.push(new E.L5(new B.N(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.N(n,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.a6(!0,new E.Z1(2,h,36,b2,new H.ax("today-team-lead-"+p,i)),b2),b2,b2,b2,b2,!1,b2,!1,!0,1,b2,b2,b2))}a8=new A.VJ(s,q,A2.m8)
s=b5.a.c.jw(G.iQ)
a9=P.lm(new A.lLr(b5,u),b5.a.c.a.e.$0(),s,y.k)
s=new A.lMX()
b0=new H.co(A.oCV(b5),b5.w)
b1=new H.co(A.oDg(b5),b5.y)
q=b5.a.c.b.b
p=$.dn()
n=new D.e(q).gcr()[B.b5(p)-1]
m=q===G.ao?b3:b4
p=new D.e(q).hI(p)
q=b5.c
q.toString
q=E.cL(q)
if(q==null)q=$.cK()
q=B.d((n+m+p).toUpperCase(),b2,b2,b2,b2,b2,b2,b2,b2,b2,q.b.w,b2,b2,b2,b2,b2)
p=new D.e(b5.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
m=b5.c
m.toString
m=E.cL(m)
q=B.a([B.h(B.a([q,B.J(b2,b2,b2,B.d(p,b2,b2,b2,b2,b2,b2,b2,b2,b2,(m==null?$.cK():m).b.b,b2,b2,b2,b2,b2),!1,b2,b2,b2,b2,b2,!1,b2,!1,b2,b2,!0,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,C.o,b2)],r),C.v,b2,C.b,C.j,4,C.c)],r)
if(v)C.d.D(q,B.a([X.lT(b2,B.a([new X.fu(b2,b2,B.a([b0,C.an,b1],r))],y.T),A1.nX,T.dC,T.fE),A.oCa(b5,l,a8,t.length!==0),F.C(B.a([F.R(s.$1(B.a([a2,a5],r)),1),F.R(a9,1)],r),C.v,b2,C.b,C.j,24,b2,b2)],r))
else C.d.D(q,B.a([b0,b1,B.iy(l,b5.x,b2,b2),a2,a8,a9,a5],r))
return s.$1(q)},
$S:10}
A.lLm.prototype={
$1(d){return d.y},
$S:z+2}
A.lLn.prototype={
$0(){return this.a.bv(G.d7)},
$S:0}
A.lLo.prototype={
$0(){return this.a.bv(G.f9)},
$S:0}
A.lLq.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lLr.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new D.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fh(j.a.c.z.a[0]))h.push(E.wH(!0,!1,k,1,k,k,!1,k,k,k,k,B.d(new D.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k,k))
for(x=H.a_(j.a.c.z.a[0],0,y.b0),w=J.P(x.a),x=x.b,v=new H.a0(w,x),u=this.b,t=e.b,s=y.O;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.Z())
q=r.b
p=q.a
switch(p[1].a){case 0:o=Y.cW
break
case 1:o=AQ.lG
break
case 2:o=Ak.zc
break
case 3:o=Bb.kC
break
default:o=k}n=j.a.c
n=new D.e(n.b.b).l5(q,n.cW(p[3]))
m=j.a.c.b.b
l=D.aW(p[4],m)
p=p[0]
t.toString
p=new D.e(m).oS(p,t)
h.push(new E.L5(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,new B.N(l+u+B.jF(p," "," "),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new A.Mk(new B.c4(o,k,k,k,k,k,k,k,k,k,k,k,k,k),new H.ax("today-feed-lead-"+r.a,s)),k,k,k,k,!1,k,!1,!0,3,k,k,k))}return new A.VJ(i,h,Bf.pK)},
$S:z+35}
A.lMX.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lEH.prototype={
$3$level(d,e,f){var x=f?T.fE:T.m5
return X.lT(null,B.a([new X.fu(null,null,B.a([d,C.an,e],y.p))],y.T),A1.nX,T.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:170}
A.lGy.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.lH7.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.crN(new A.lHJ(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giV()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lHJ.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a,l=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),k=o.b,j=B.a([E.av5(B.d(new D.e(k.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,new A.lHv(d))],y.p),i=k.a.c.b.b,h=new D.e(i).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
i=B.d(new D.e(i).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
x=o.c
w=C.i.G(x,1,1.6)
x=x>1.4?3:5
v=B.a([],y.c)
for(u=o.d,t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.H)(u),++r){q=u[r]
p=k.a.c
v.push(new S.bV(D.aW(q.b,p.b.b),n,n,n,n,B.a([p.c4(q.d)],s),n,!0,q.a))}return E.bGo(j,B.J(n,n,n,new A.cM0(v,new A.lHw(d),h,i,!0,52*w*x,n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),l)},
$S:z+1}
A.lHv.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lHw.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+36}
A.lG8.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).ob(s)
u=new D.e(u.a.c.b.b).oK(x)
t=w.e
t=w.d?t.cx:t.ch
return new B.hf(B.J(v,v,v,AI.cJ(C.F,B.d(x,L.jh,v,v,v,v,v,v,v,v,w.c.b.v6(t,Al.a5,44,1.1),v,C.U,v,v,v),Aw.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lGz.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=D.aW(x.c.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,L.jg,w,w,w,w,w,w,w,w,x.d.d.u(e),w,w,w,w,w)},
$S:332}
A.lGA.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:76}
A.lGB.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.zw(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Ao.G1,!1,Ae.hH,s.goq())
s=u.b.length===0
x=s?t:u.c
w=E.jW(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.FY,!1,Ae.i0,x)
if(u.d)v=Ad.tq(q,t,t,8,w,4)
else{s=s?t:u.c
v=E.zw(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.FX,!1,t,s)}s=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lJr.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Open tasks",l="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",k="Offene Aufgaben",j="Hours this week",i="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",h="Stunden diese Woche",g=B.S(d,C.z)
g=g==null?n:g.gS()
x=(g==null?C.w:g).Z(1)
w=e.b/x
g=this.a
v=g.a.c
u=new D.e(v.b.b).dI(v.gj7().length)
t=new D.e(g.a.c.b.b).aX(this.b)
v=g.a.c.b.b
s=B.d(new D.e(v).j(m,l,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=B.d(u,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
q=A.nAH(A3.v6,Ai.w4,s,new A.lJg(g),new D.e(v).j(m,l,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",k)+", "+u,r)
r=B.d(new D.e(v).j(j,i,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",h),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
s=B.d(t,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
p=A.nAH(A4.rb,Ai.w5,r,new A.lJh(g),new D.e(v).j(j,i,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",h)+", "+t,s)
o=new A.dFL(new D.e(v),this.c,w<260,n)
v=y.p
s=B.a([],v)
if(x>=1.5&&w<300)s.push(B.h(B.a([q,p],v),C.k,n,C.b,C.j,4,C.c))
else s.push(new AD.eb(F.C(B.a([F.R(q,1),F.R(p,1)],v),C.k,n,C.b,C.j,4,n,n),n))
if(e.d<1/0)s.push(F.R(o,1))
else s.push(new B.u(n,136*C.i.G(x,1,1.5),o,n))
return B.h(s,C.k,n,C.b,C.j,12,C.c)},
$S:16}
A.lJg.prototype={
$0(){return this.a.bv(G.d7)},
$S:0}
A.lJh.prototype={
$0(){return this.a.bv(G.f9)},
$S:0}
A.lF1.prototype={
$0(){var x=this.b
return this.a.a.c.iP(B.a([x.a],y.s),!x.y)},
$S:0}
A.lF0.prototype={
$2(d,e){var x=null
return B.a9(x,x,!1,x,new A.cjz(e,d,x),A9.xS,!1)},
$S:501}
A.jMJ.prototype={
$1(d){return d.a===this.a.c},
$S:93}
A.jgK.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ix1.prototype={
$2(d,e){var x,w=this,v=null,u=w.b,t=Ac.e3(u.go,-1,C.O,1),s=w.a.c
if(s<=0)s=Be.oe
else{x=e.d
x=new B.fV(C.nD,v,C.au,new B.u(14,C.i.G(x*s,14,x),B.h(B.a([F.R(new B.aA(w.c,!0,v,v),1),new B.u(v,3,new B.aA(w.d,!0,v,v),v)],y.p),C.k,v,C.b,C.j,0,C.c),v),v)
s=x}return new B.ad(new B.ai(u.d,v,t,C.nD,v,v,v,C.V),C.S,new B.a7(At.be,v,v,s,v),v)},
$S:242}
A.m_C.prototype={
$1(d){return new E.a4X(d,null)},
$S:z+38}
A.m_k.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bGo(B.a([E.av5(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lZr(d)),E.jW(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lZs(d)),E.zw(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lZt(d))],y.p),u,v)},
$S:z+1}
A.lZr.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZs.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZt.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m01.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lYW.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Add entry",g="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",f="\u8a18\u9332\u3092\u8ffd\u52a0",e="Eintrag hinzuf\xfcgen",d="maya",a0="Fieldwork Studio",a1=this.a,a2=a1.a.c
if(!a2.f){x=B.b6(A5.aBe,i,i,i,i,i,i,i,i,i,i,i,i,i)
a2=a2.b.b
w=B.d(new D.e(a2).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return A.avb(E.bGI(E.zw(!1,B.d(new D.e(a2).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i,new A.lXZ(a1)),x,i,K.dGZ,w),i,!1,1040,!0,i)}a2=B.a([],y.D)
for(x=H.a_(B.a([new B.v(a1.w,O.aG),new B.v(a1.x,O.bp),new B.v(a1.y,O.bp),new B.v(a1.z,O.aG)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new H.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=u.a
s=u.b
u=a1.a.c.b.b
a2.push(new E.a4Z(s.a,new D.e(u).gkh()[t].a,new B.N(new D.e(u).gkh()[t].b,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),s.b))}x=a1.a.c
w=x.CW
v=B.a([],y.e)
for(r=0;r<4;++r){u=G.bJ[r].a
q=An.rq[u]
p=new D.e(a1.a.c.b.b)
v.push(new E.Z3(new B.c4(q,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)))}u=a1.a.c
q=u.r
p=u.as
o=u.b.b
n=new D.e(o).j(h,g,f,e)
m=new D.e(o).j(h,g,f,e)
n=E.Z9(E.AG(!0,W.el,i,A.lsu(a1),m,i),n)
m=A.lsu(a1)
m=E.zw(!1,B.d(new D.e(o).j(h,g,f,e),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),W.el,!1,i,m)
u=u.cW(d)
o=B.d(a1.a.c.cW(d),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
l=a1.a.c
k=l.b.b
j=B.d(new D.e(k).j(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
o=E.Z5(B.a([E.wH(!0,!1,new B.a6(!0,new E.Z1(2,u,36,i,i),i),1,i,new A.lY_(a1),!1,new D.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")+", "+l.cW(d),!1,i,j,o,i,i,i)],y.p),i)
switch(a1.a.c.r.a){case 0:u=A.oDx(a1)
break
case 1:u=A.ozY(a1)
break
case 2:u=A.oAV(a1)
break
case 3:u=A.oAH(a1)
break
default:u=i}return E.nAX(new E.b5D(v,q.a,new A.lY0(a1),u,i,!1,M.frh,n,m,o,p==null,i),x.gpF(),w,a2)},
$S:135}
A.lXZ.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fe(G.bj)
return null},
$S:0}
A.lY0.prototype={
$1(d){return this.a.bv(G.bJ[d])},
$S:2}
A.lY_.prototype={
$0(){return this.a.bv(G.o4)},
$S:0}
A.kO2.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfz().b,u=new A.kO3(w),t=new A.kO4(v),s=t.$1(C.ae),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.I
break}return E.nAu(q,new A.kO_(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kO0(u),new A.kO1(u),L.i9,s,"Stint")},
$S:z+39}
A.kO3.prototype={
$1(d){var x=this.a
return new A.clU(x.gfz(),x.e)},
$S:7}
A.kO4.prototype={
$1(d){var x=this.a,w=E.o4C(x.r,x.f,d)
if(x.c){x=w.b
return E.Ey(w.ax,w.fx,w.R8,w.w,w.p1,w.y2,w.as,w.p3,w.ba,w.p4,w.cf,w.bW,w.a,w.y1,w.x2,Bl.hZ,w.go,w.ah,w.x1,w.cw,w.to,w.Q,w.r,w.y,w.ch,w.U,w.dx,w.f,w.k1,w.fr,w.c0,w.xr,w.cy,w.at,w.z,w.c3,w.fy,w.M,w.bf,w.aD,w.c6,w.e,w.k4,w.cJ,w.bH,w.aJ,w.cn,w.bk,w.cx,w.d,w.cu,w.rx,w.k3,w.RG,w.bd,w.ry,w.b6,w.b3,w.bn,w.cE,w.p2,w.k2,w.x,w.ay,w.CW,x,w.am,w.id,w.db,w.Y,w.ok,w.aB,w.dy,w.bP)}return w},
$S:z+40}
A.kO0.prototype={
$1(d){return B.a([A.nk8(this.a)],y.R)},
$S:152}
A.kO1.prototype={
$1(d){return A.nk8(this.a)},
$S:106}
A.kO_.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oF(!0,q)
r=this.a
x=B.az(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cG(C.cT,!u,!1,!1,u,C.aO),new A.kNY(r))}e.toString
return new P.ho(s,B.hy(Bk.Do(new AN.hx(x,e,t),new A.kNZ(r)),q),t)},
$S:z+27}
A.kNZ.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.kNY.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.mcd.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127};(function installTearOffs(){var x=a._instance_0u
x(A.c_M.prototype,"giv","cd",4)
var w
x(w=A.bry.prototype,"gi9","hl",3)
x(w,"gip","ec",4)
x(w,"gkT","i5",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.i,[A.cMd,A.cMH,A.cM0,A.cM5,A.bXM,A.br_,A.Mk,A.bma,A.c5O,A.VJ,A.dFL,A.drf,A.edD])
x(B.d7,[A.fyK,A.iEH,A.iEI,A.iJ9,A.iJa,A.iFh,A.iFi,A.iJb,A.iJc,A.iFJ,A.iFL,A.iFM,A.iFN,A.iia,A.ihU,A.ihH,A.ihI,A.kfo,A.lll,A.llk,A.llb,A.ljQ,A.ljP,A.ljN,A.ljO,A.lg6,A.lia,A.lgM,A.lib,A.lic,A.lgK,A.lid,A.lgJ,A.lie,A.lgH,A.l8k,A.l7L,A.lfz,A.lcH,A.lb4,A.lb5,A.lb6,A.lb7,A.lcZ,A.lbQ,A.mbp,A.mbo,A.mbq,A.maV,A.lqr,A.lqq,A.lxG,A.ls4,A.ls3,A.lwW,A.lqb,A.lpZ,A.lqa,A.lvq,A.lvr,A.lvs,A.lvu,A.lvv,A.lvw,A.lvx,A.lvy,A.jFX,A.iMl,A.iMm,A.iMn,A.lLm,A.lMX,A.lEH,A.lGy,A.lHJ,A.lHw,A.lG8,A.lGz,A.jMJ,A.m_C,A.m_k,A.lY0,A.kO3,A.kO4,A.kO0,A.kO1,A.mcd])
x(B.dR,[A.fAm,A.iFK,A.ii4,A.ihQ,A.ihA,A.ihy,A.ihz,A.leE,A.lgL,A.lif,A.l8X,A.l8Y,A.l8G,A.l9_,A.l7M,A.l7C,A.l7N,A.l7O,A.lfS,A.lfG,A.lf7,A.lfg,A.lej,A.lal,A.laN,A.laM,A.laL,A.lcf,A.lcg,A.maW,A.lxz,A.lry,A.lr6,A.lsG,A.lrV,A.lsQ,A.lwQ,A.lwy,A.lqi,A.lpL,A.ltn,A.ltm,A.ltk,A.ltj,A.lti,A.jFO,A.iLR,A.iLQ,A.iLP,A.lNy,A.lLn,A.lLo,A.lLq,A.lH7,A.lHv,A.lJg,A.lJh,A.lF1,A.lZr,A.lZs,A.lZt,A.m01,A.lXZ,A.lY_,A.kNZ,A.kNY])
w(A.b5C,B.aG)
x(B.hK,[A.dwi,A.cjz])
x(B.k,[A.c_u,A.aVd,A.aTU,A.bRc,A.clU])
x(B.m,[A.c_M,A.c8P,A.c00,A.bry,A.edz])
x(B.dV,[A.iE5,A.iE6,A.iK4,A.iJq,A.iFP,A.iFO,A.ihY,A.lkX,A.lkI,A.ljL,A.lji,A.lig,A.lgG,A.l8t,A.l8p,A.l8W,A.l9G,A.lce,A.lbP,A.m3G,A.lxg,A.lrz,A.lvz,A.iMQ,A.lMv,A.lLr,A.lGA,A.lGB,A.lJr,A.lF0,A.jgK,A.ix1,A.lYW,A.kO2,A.kO_])})()
B.cy(b.typeUniverse,JSON.parse('{"cMd":{"i":[],"b":[]},"cMH":{"i":[],"b":[]},"cM0":{"i":[],"b":[]},"b5C":{"aG":[],"aN":[],"b":[]},"cM5":{"i":[],"b":[]},"dwi":{"X":[]},"c_u":{"k":[],"b":[]},"br_":{"i":[],"b":[]},"aVd":{"k":[],"b":[]},"aTU":{"k":[],"b":[]},"c00":{"m":["aTU"]},"VJ":{"i":[],"b":[]},"bry":{"m":["clU"]},"bRc":{"k":[],"b":[]},"clU":{"k":[],"b":[]},"c_M":{"m":["c_u"]},"bXM":{"i":[],"b":[]},"c8P":{"m":["aVd<1>"]},"Mk":{"i":[],"b":[]},"bma":{"i":[],"b":[]},"c5O":{"i":[],"b":[]},"cjz":{"X":[]},"dFL":{"i":[],"b":[]},"drf":{"i":[],"b":[]},"edD":{"i":[],"b":[]},"edz":{"m":["bRc"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eS"),k:x("aX"),I:x("e2"),V:x("o<ce>"),Z:x("o<f>"),i:x("o<L3>"),e:x("o<Z3>"),u:x("o<rA<en>>"),x:x("o<rA<uB>>"),o:x("o<rA<xb>>"),C:x("o<yA<l>>"),F:x("o<yA<ek>>"),G:x("o<yA<el>>"),g:x("o<Z8>"),D:x("o<a4Z>"),v:x("o<eo>"),c:x("o<bV>"),r:x("o<cV>"),P:x("o<ej>"),U:x("o<+(dN<m<k>>,jv)>"),R:x("o<d5<@>>"),s:x("o<l>"),T:x("o<fu>"),p:x("o<b>"),n:x("o<r>"),L:x("o<bf?>"),J:x("rA<en>"),Q:x("rA<uB>"),a:x("rA<xb>"),Y:x("yA<l>"),q:x("yA<ek>"),d:x("yA<el>"),f:x("al<fk>"),z:x("al<m<k>>"),K:x("al<c00>"),t:x("al<bry>"),w:x("eT"),W:x("en"),E:x("cV"),j:x("ew"),b:x("+(dN<m<k>>,jv)"),b0:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),cl:x("h_"),aa:x("ef"),N:x("l"),B:x("ek"),A:x("el"),m:x("uB"),aG:x("xb"),aF:x("lE<l>"),O:x("ax<l>"),cb:x("ax<l?>"),l:x("b"),aP:x("aJ<aD?>"),y:x("A"),bk:x("r"),S:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){M.dGR=new E.b5H(null,56,12,null)
M.dHa=new E.L7(null,!0,null,null,null,null,C.H,null,!0,null)
M.foI=new A.Mk(A3.v6,AV.oR)
M.foT=new A.Mk(A4.rb,null)
M.foW=new A.c5O(!0,8,AR.kQ)
M.frh=new A.edD(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pel","oa0",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.nqe(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(P.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["xH/2pinBBMOqHVjUstOBsi7e0hU="]=a.current})($__dart_deferred_initializers__);