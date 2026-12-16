((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A3,A4,Aj,Ak,Al,Am,H,Y,An,Ao,U,Ap,Aq,Ar,A5,As,At,A6,Au,Av,V,Aw,A7,W,Ax,A8,A9,Ay,A={
nzL(d,e,f,g,h,i){return new A.cLx(f,i,d,g,h,e)},
cLx:function cLx(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
fym:function fym(d,e,f){this.a=d
this.b=e
this.c=f},
cM0:function cM0(d,e,f,g){var _=this
_.d=d
_.r=e
_.w=f
_.a=g},
fzZ:function fzZ(d,e){this.a=d
this.b=e},
cLk:function cLk(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.a=j},
b5n:function b5n(d,e,f){this.f=d
this.b=e
this.a=f},
nzG(d){return new A.cLp(d,null)},
cLp:function cLp(d,e){this.d=d
this.a=e},
dw1:function dw1(d,e){this.b=d
this.a=e},
nNl(d){var x,w,v,u,t=R.we(d.a.c).a,s=t[3],r=t[1],q=t[0],p=t[2]
t=d.a.c.b.b
x=new D.e(t).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
t=new D.e(t).aW(s)
w=new D.e(d.a.c.b.b).mF(s)
v=r===0
u=v?null:new D.e(d.a.c.b.b).aW(Math.abs(r))
v=v?null:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche")
w=A.nb6(u,r>0,v,x,t,w)
t=d.a.c.b.b
x=new D.e(t).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
t=new D.e(t).aW(q)
v=new D.e(d.a.c.b.b).mF(q)
return B.a([w,A.nb6(null,!0,new D.e(d.a.c.b.b).pX(p),x,t,v)],y.g)},
ovq(d){var x,w,v,u=d.a.c.glk().length
A:{if(0===u){x=null
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpy(),u)
x=A.nb6(null,!0,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,x,null)
break A}return x},
nMZ(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=R.wc(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).gl9()
r=E.nzK(t.b,60,0,t.a,p,R.wd(s),r,t.c)
return B.h(B.a([E.av7(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),E.fxD(r)],y.p),C.k,x,C.b,C.j,0,C.c)},
nMp(d,e){var x,w,v,u,t,s=null,r="Estimate and actual time",q="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",p="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",o="Gesch\xe4tzte und tats\xe4chliche Zeit",n=d.a.c.b.b,m=new D.e(n).j(r,q,p,o)
n=new D.e(n).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.cL(x)
n=B.d(n,s,s,s,s,s,s,s,s,s,(x==null?$.cK():x).b.f,s,s,s,s,s)
x=d.a.c
w=new D.e(x.b.b).j(r,q,p,o)
x=R.wa(x)
v=d.a.c
u=new D.e(v.b.b).gl9()
v=R.wb(v)
t=y.p
u=B.h(B.a([n,E.nzR(new D.e(d.a.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.keM(d),e,w,v,x,u)],t),C.k,s,C.b,C.j,12,C.c)
return B.h(B.a([E.av7(B.d(m,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),s),E.fxD(u)],t),C.k,s,C.b,C.j,0,C.c)},
oz_(d){var x=null
return B0.vG(B.J(x,x,x,B.tS(C.m,x,d.f,C.dZ,B.uK(),new A.lkE(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lkF(d),y.H)},
oyp(d){return new A.ldX(d)},
nOG(d){var x
d.e.fJ(I.ds)
x=d.a.c
new A.lfq().$1(x.c)
x.W()},
oyK(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.c,i=k.gjo(),h=J.hg(d.a.c.z.a[3])&&j.gne()
k=d.a.c
x=k.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b59(B.a([E.Z5(E.AF(!1,B.b6(AY.qb,l,l,l,l,l,l,l,l,l,l,l,l,l),l,k.gdU(),x,l),x),d.giB()],v),l,w)
w=d.a.c.b.b
w=B.a([E.nzS(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.lhu(d),new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aI(new A.lhv(d,j),l)],v)
if(j.gj_()>0){k=B.a([],v)
x=j.a
if(x!==L.fl)k.push(E.nzB(B.d(new D.e(d.a.c.b.b).tk(x),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),new A.lhw(d),!0))
for(x=j.d,x=x.gaO(x);x.B();){v=x.gF()
k.push(new E.av1(new B.N(d.a.c.c4(v),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),!0,new A.lhx(d,v),l))}for(x=j.e,x=x.gaO(x);x.B();){v=x.gF()
k.push(new E.av1(new B.N(d.a.c.cW(v),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),!0,new A.lhy(d,v),l))}w.push(Ag.i3(k,I.av,8,8))}if(d.a.c.e)w.push(A.oxh(d))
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
if(h){p=A.oyp(d)
x.toString
p=E.jV(B.d(new D.e(r.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,!1,l,p)
r=p}else r=l
o=E.bGu(r,k,q,K.TQ,v)
x.toString
if(t.y!==L.ep){k=B.aL(w,y.l)
k.push(d.jR(new A.lhz(o)))
return E.nb3(A.av6(B.h(k,C.k,l,C.b,C.j,16,C.c),l,!1,1040,!0,u),t.gdU())}k=d.c
k.toString
n=B.a2(k,l,y.w).w
k=n.a.a
if(k>=1024)m=32
else m=k>=600?24:16
k=d.a.c
return E.nb3(A.av6(new H.a5(new A.lhA(m,n,w,i,o,d),l),l,!0,1040,!1,u),k.gdU())},
oxh(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nO9(d,V.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.nb8(B.d(new D.e(m.b.b).om(V.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,K.aCX),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bc(I.K,B.a([m,E.av0(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.gol())],w),I.ax,C.y,I.K,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.aF,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.my(o)
q.D(0,r.d)
r=new V.lE(q,u).gaf(0)===0?p:s.d
v.push(new E.D9(K.b4C,r,new B.N(s.a,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,s.x,!1,p))}return B.h(B.a([x,E.nb9(v,!1,new A.l7N(d,n),m)],w),C.k,p,C.b,C.j,8,C.c)},
oxw(d,e){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cs([p],o),m=d.a.c
if(m.e)x=V.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
if(o.e){o=d.c
o.toString
o=E.cL(o)
if(o==null)o=$.cK()
o=new A.Mi(E.fAo(x,new A.l8f(),K.aab,C.n,q,o),q)}else o=new E.YY(2,o.cW(e.e),36,q,q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c4(e.d)
v=d.a.c.b.b
u=v===G.ao?"\u060c ":" \xb7 "
t=E.wH(!0,!1,new B.a6(!0,o,q),3,4,new A.l8g(d,e),x,q,!1,q,B.d(m+u+new D.e(v).hH(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),w,q,q,q)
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
v=B.a([F.R(E.nzW(t,B.a([new Ah.ej(w,q,new A.l8h(d,n,e),!1,q),new Ah.ej(new D.e(v.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.l8j(d,n),!0,q)],y.P)),1)],y.p)
if(!d.a.c.e)v.push(new B.n(AX.mh,A.oxF(d,n,p),q))
return A7.ls(q,F.C(v,C.h,q,C.b,C.j,0,q,q),o,q,C.dt,q,C.fR,q,q,q,q,q,q,q,q)},
nO9(d,e){var x,w,v,u=null,t=e.gf6(e)&&J.n8(d.a.c.z.a[3],new A.l7E(e)).cJ(0,new A.l74()),s=d.a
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
return B.a([new A0.cV(x,u,u,new A.l75(d,e,t),u,u,u,u,!1,!1),new A0.cV(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,new A.l76(d,e),u,u,u,u,!1,!1),new A0.cV(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,new A.l77(d,e),u,u,u,u,!0,!1)],y.r)},
oxF(d,e,f){var x,w="Task actions",v="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",u="Aufgabenaktionen",t=A.nO9(d,e),s=d.a.c.b.b,r=new D.e(s).j(w,v,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",u),q=s===G.ao?"\u060c ":" \xb7 "
s=new D.e(s).j(w,v,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",u)
x=B.aL(B.fm(t,0,B.jb(2,"count",y.S),B.aM(t).c),y.E)
x.push(AW.HK)
x.push(C.d.gb5(t))
return E.nb0(new A.l9_(r+q+f),x,s)},
bpz(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpz=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cH(),$async$bpz)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpz,w)},
nOu(d,e){return A.bpz(d,e,new A.lfb(d,e))},
eiH(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$eiH=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.ma2(null,new A.leT(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$eiH)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpz(d,e,new A.leA(d,e,u)),$async$eiH)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$eiH,w)},
l9w(d){return A.oxS(d)},
oxS(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$l9w=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.ma2(new A.lci(u,d),new A.lc0(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$l9w)
case 2:return B.ap(null,w)}})
return B.aq($async$l9w,w)},
oy8(d){return new A.ldD(d)},
oEZ(d){return new H.a5(new A.m3_(d),null)},
ma2(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.ab,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.maC(x,i))
if(v==null)v=C.aC
return E.nmm(new A.maD(e),g,v,w,i)}return E.cr6(new A.maE(d,h,e,f,i),g,i)},
ozX(d){var x,w,v,u,t,s=null,r="Zeiterfassung",q=d.a.c,p=q.w,o=new D.e(q.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),n=B.a([],y.o)
for(x=y.a,w=0;w<2;++w){v=AJ.eL[w]
u=new D.e(d.a.c.b.b)
n.push(new E.rA(v,new B.N([u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),x))}t=E.nb7(q.gV4(),o,n,p,y.aG)
q=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
q=E.b59(B.a([d.giB()],y.p),s,q)
return A.av6(d.jR(new A.lwT(t,d,p)),s,!1,1136,!0,q)},
nP7(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qf(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Z5(E.AF(!1,B.b6(B1.r9,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lqS(d),x,v),x)
w=F.R(B.J(v,v,v,new B.a6(!0,new H.a5(new A.lqT(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.C(B.a([x,w,E.Z5(E.AF(!1,B.b6(B2.r8,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lqq(d),u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
ozk(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.ml(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gR()
x=(a0==null?C.w:a0).Z(1)>=1.6
if(a2.length===0)return E.bGu(d,Av.tx,d,K.TQ,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pt(a1,a4)
w=y.p
v=B.a([],w)
for(u=a3.a.c.nj(a1),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a3.a.c.b.b).ni(r)
p=a3.a.c
p=new D.e(p.b.b).aW(p.hq(a1)[B.b5(r)-1])
o=B.a([],w)
for(n=C.d.gaO(a2),m=new B.mb(n,new A.lpK(r));m.B();){l=n.gF().a
k=l[4]
j=a3.a.c.b.b
i=D.aW(l[3],j)
j=new D.e(j).fN(l[5])
h=new D.e(a3.a.c.b.b).fN(l[1])
g=a3.a.c
f=g.b.b===G.ao?"\u060c ":" \xb7 "
g=g.c4(l[4])
e=x?"\n"+new D.e(a3.a.c.b.b).aW(l[1]-l[5]):""
l=x?d:new B.N(new D.e(a3.a.c.b.b).aW(l[1]-l[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.L2(new B.N(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),4,new B.N(j+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new A.Mi(new A.blX(k,d),d),d,l,d,d,!1,d,!1,!0,4,d,d,d))}v.push(new E.a4M(r,new B.N(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,d))}return E.nzx(v,a0,Bd.dF,!0,new A.lpL(a3,a1),y.k)},
oA6(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Hours logged",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",k="\u8a18\u9332\u3057\u305f\u6642\u9593",j="Erfasste Stunden",i=y.k,h=J.kz(7,i)
for(x=0;x<7;++x)h[x]=B.U(B.an(e),B.av(e),B.aF(e)+x,0,0,0,0)
w=d.a.c.hq(e)
v=y.s
u=B.a([],v)
for(i=H.a_(h,0,i),t=J.O(i.a),i=i.b,s=new H.a0(t,i);s.B();){r=s.c
r=r>=0?new B.v(i+r,t.gF()):B.M(B.Z())
q=d.a.c.b.b
u.push(new D.e(q).gcr()[B.b5(r.b)-1]+" "+new D.e(q).aW(w[r.a]))}i=d.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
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
u=B.a([new E.L0(u,r)],y.i)
r=new D.e(d.a.c.b.b).j(m,l,k,j)
return B.J(n,n,n,new B.a6(!0,E.nzz(180*C.i.G(i/12,1,1.6),v,r,u,new A.lx_(d)),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,t)},
lr2(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lr2=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.K)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.ma2(new A.lrn(u,d),new A.lro(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lr2)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n0T(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$lr2,w)},
lrO(d){return new A.ls_(d)},
ozu(d){return new A.ls9(d)},
lvJ(d){var x=0,w=B.ar(y.H),v
var $async$lvJ=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.cr6(new A.lwf(d),v,y.y),$async$lvJ)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fd(G.bj)}return B.ap(null,w)}})
return B.aq($async$lvJ,w)},
loR(d,e,f,g,h,i,j){var x=null
return E.wH(!0,!1,x,1,x,new A.lpC(i,d,e,h,f,g,j),!1,x,x,x,x,B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,B.d(f.$1(i),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
ozJ(d){var x,w,v,u,t,s,r,q,p=null,o="Fieldwork Studio",n="Weekly target",m="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",l="Wochenziel",k=d.a.c,j=k.b,i=B.d(new D.e(j.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
k=k.cW("maya")
x=B.d(d.a.c.cW("maya"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=d.a.c.b.b
x=E.wH(!0,!1,new B.a6(!0,new E.YY(2,k,36,p,p),p),1,p,p,!1,p,p,p,B.d(new D.e(w).j(o,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",o),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x,p,p,p)
w=B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
k=y.p
v=E.Z1(B.a([x,E.wH(!0,!0,B4.G2,1,p,A.ozu(d),!1,p,!1,p,p,w,p,p,p)],k),i)
i=d.a.c.b.b
w=B.d(new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
i=A.loR(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gD2(),new A.luK(j),L.iw,j.a,y.h)
x=new D.e(d.a.c.b.b).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
u=j.d
if(u==null)u=0
t=E.Z1(B.a([i,A.loR(d,x,new A.luL(d),new A.luM(j),Bi.xn,u,y.bk),A.loR(d,new D.e(d.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.luO(),new A.luP(j),G.i7,j.b,y.aa),A.loR(d,new D.e(d.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.luQ(d),new A.luR(j),Bj.GQ,j.c,y.y)],k),w)
w=d.a.c.b.b
u=B.d(new D.e(w).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=B.d(new D.e(w).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
i=B.a([B.d(N.et()?"Cmd":"Ctrl",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),B.d("K",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)],k)
i=E.wH(!0,!1,p,1,p,p,!1,p,p,p,p,w,new E.b5r(p,i,N.et()?"Command K":"Control K",p),p,p)
x=B.d(new D.e(d.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=B.a([B.d(N.et()?"Cmd":"Ctrl",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),B.d("S",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)],k)
s=E.Z1(B.a([i,E.wH(!0,!1,p,1,p,p,!1,p,p,p,p,x,new E.b5r(p,w,N.et()?"Command S":"Control S",p),p,p)],k),u)
i=d.a.c.b.b
x=E.av7(B.d(new D.e(i).j(n,m,"\u9031\u306e\u76ee\u6a19\u6642\u9593",l),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p)
w=j.e
u=new D.e(i).gn4()
r=B.h(B.a([x,E.nzQ(p,5,60,5,new A.luS(j),new D.e(i).j(n,m,"\u9031\u306e\u76ee\u6a19\u6642\u9593",l),w/60,u)],k),C.k,p,C.b,C.j,0,C.c)
u=d.a.c.b.b
w=B.d(new D.e(u).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
q=E.Z1(B.a([E.wH(!0,!1,Ax.x8,1,8,p,!1,p,p,p,p,B.d(new D.e(u).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p,p)],k),w)
w=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
return A.av6(new H.a5(new A.luT(v,r,q,t,s,d),p),p,!1,1136,!0,E.b59(B.a([d.giB()],k),p,w))},
oCr(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===G.ao?"\u060c ":" \xb7 "
return x},
oCz(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b59(B.a([E.Z5(E.AF(!1,B.b6(AT.ow,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.gip(),w,x),w),new H.co(d.giB(),d.z)],y.p),x,v)
return A.av6(d.jR(new A.lMS(d)),x,!1,1136,!0,v)},
oBc(d,e,f,g){var x=null,w=new A.lE0()
return B.h(B.a([w.$2(E.av7(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),E.av7(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)),w.$3$level(B.iy(e.bkO(),d.x,x,x),f.bkO(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oBX(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jk("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj6()
v=B.aM(w).l("aU<1>")
u=B.aL(new B.aU(w,new A.lFS(k),v),v.l("b7.E"))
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
w=w==null?m:w.gR()
q=(w==null?C.w:w).Z(1)
w=new A.lFs(d,k,s,x,t)
v=C.i.G(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.cx:t.ch
n=y.p
o=F.C(B.a([new A.c5c(x,8*v,AN.ny),new F.au(1,C.R,B.d(p.toUpperCase(),AP.m7,m,m,m,m,m,m,m,m,s.w.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=j==null?m:j.a
p=d.c
p.toString
p=Q.bS(p)!==O.aa?C.ac:AG.iq
v=B.a([o,Q.fn(new A.lFT(x,d,j,s),m,C.dt,p,new H.aw(v,y.cb),m,new B.k1(t.ch,t.ay),y.d1)],n)
if(x)v.push(B.d(d.a.c.c4(j.d)+A.oCr(d)+new D.e(d.a.c.b.b).on(k.a),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))
else{if(r!=null){p=r.a
p=p[1]===G.lc&&p[3]==="maya"}else p=!1
if(p){p=d.a.c
v.push(B.d(new D.e(p.b.b).l3(r,p.cW(r.a[3])),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))}else if(u.length===0)v.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))}v=B.h(v,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.e.$0())
else{l=p.c.jw(C.eI)
l=P.lm(new A.lFU(w),d.a.c.a.e.$0(),l,y.k)}return new H.a5(new A.lFV(d,u,new A.lGr(x,d,q,u),x,E.pJ(m,m,B.h(B.a([v,l],n),C.k,m,C.cU,C.j,8,C.c),!0,AL.lb,m,I.b3,!0,m,m)),L.iL)},
oCi(d){var x=$.dl(),w=B.U(B.an(x),B.av(x),B.aF(x)+(1-B.b5(x)),0,0,0,0)
return new H.a5(new A.lIL(d,d.a.c.jb(w),d.a.c.hq(w)),null)},
oBB(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.z.a[4]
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
q=Bm.ep(n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,Bn.aS,n,new B.aH(B.dj(n,n,(q==null?$.cK():q).a.ch,n,C.ki,n,n,n,n,n,n,n,n,n,n,n,n,!0,n,n,n,n,n,n,n,n),y.aP))}else q=n
p=d.c
p.toString
p=E.cL(p)
if(p==null)p=$.cK()
p=E.fAo(t,new A.lEk(),K.aab,C.n,n,p)
o=w?M.fnJ:n
return new B.cU(B.J(n,n,t,E.wH(!0,!1,new B.a6(!0,new A.Mi(p,new H.aw("today-plan-lead-"+x,l)),n),1,n,new A.lEl(d,e),!1,m,!1,q,r,s,o,n,n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),new H.aw("plan-"+x,l))},
mXQ(d){var x=0,w=B.ar(y.l),v
var $async$mXQ=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o0O(),$async$mXQ)
case 3:v=new A.bQD(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mXQ,w)},
njd(d){return Az.zF(new A.mbp(d),C.ac,null,C.ac,y.H)},
bZV:function bZV(d,e,f){this.c=d
this.d=e
this.a=f},
c_c:function c_c(){var _=this
_.e=_.d=$
_.c=_.a=null},
iDv:function iDv(d){this.a=d},
iDw:function iDw(d){this.a=d},
iE6:function iE6(d){this.a=d},
iE7:function iE7(d){this.a=d},
iJu:function iJu(d){this.a=d},
iIQ:function iIQ(d,e){this.a=d
this.b=e},
iFe:function iFe(d){this.a=d},
iIz:function iIz(d,e){this.a=d
this.b=e},
iIA:function iIA(d,e){this.a=d
this.b=e},
iFd:function iFd(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iEH:function iEH(d,e){this.a=d
this.b=e},
iEI:function iEI(d,e){this.a=d
this.b=e},
iIB:function iIB(d,e){this.a=d
this.b=e},
iIC:function iIC(d,e){this.a=d
this.b=e},
iF8:function iF8(d,e){this.a=d
this.b=e},
iF9:function iF9(d,e){this.a=d
this.b=e},
iFa:function iFa(d,e){this.a=d
this.b=e},
iFb:function iFb(d,e){this.a=d
this.b=e},
iFc:function iFc(d){this.a=d},
bXc:function bXc(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
ihv:function ihv(d,e){this.a=d
this.b=e},
ihB:function ihB(d,e){this.a=d
this.b=e},
iho:function iho(d,e){this.a=d
this.b=e},
ihk:function ihk(d,e){this.a=d
this.b=e},
ihg:function ihg(d,e){this.a=d
this.b=e},
ih7:function ih7(d,e){this.a=d
this.b=e},
ih0:function ih0(d,e){this.a=d
this.b=e},
ih8:function ih8(d,e,f){this.a=d
this.b=e
this.c=f},
igZ:function igZ(d){this.a=d},
ih_:function ih_(d,e){this.a=d
this.b=e},
keM:function keM(d){this.a=d},
lkF:function lkF(d){this.a=d},
lkE:function lkE(d){this.a=d},
lkv:function lkv(d){this.a=d},
lkg:function lkg(d){this.a=d},
lk1:function lk1(d){this.a=d},
lj9:function lj9(d){this.a=d},
lj8:function lj8(d,e){this.a=d
this.b=e},
lj6:function lj6(){},
lj4:function lj4(d,e){this.a=d
this.b=e},
liC:function liC(d,e){this.a=d
this.b=e},
lj7:function lj7(d){this.a=d},
ldX:function ldX(d){this.a=d},
lfq:function lfq(){},
lhu:function lhu(d){this.a=d},
lg5:function lg5(d){this.a=d},
lhv:function lhv(d,e){this.a=d
this.b=e},
lg4:function lg4(d){this.a=d},
lhw:function lhw(d){this.a=d},
lg3:function lg3(){},
lhx:function lhx(d,e){this.a=d
this.b=e},
lg2:function lg2(d){this.a=d},
lhy:function lhy(d,e){this.a=d
this.b=e},
lg0:function lg0(d){this.a=d},
lhz:function lhz(d){this.a=d},
lhA:function lhA(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lg_:function lg_(d,e){this.a=d
this.b=e},
l7N:function l7N(d,e){this.a=d
this.b=e},
l7J:function l7J(d){this.a=d},
l8f:function l8f(){},
l8g:function l8g(d,e){this.a=d
this.b=e},
l8h:function l8h(d,e,f){this.a=d
this.b=e
this.c=f},
l8_:function l8_(d,e,f){this.a=d
this.b=e
this.c=f},
l8j:function l8j(d,e){this.a=d
this.b=e},
l7E:function l7E(d){this.a=d},
l74:function l74(){},
l75:function l75(d,e,f){this.a=d
this.b=e
this.c=f},
l6W:function l6W(d,e,f){this.a=d
this.b=e
this.c=f},
l76:function l76(d,e){this.a=d
this.b=e},
l77:function l77(d,e){this.a=d
this.b=e},
l9_:function l9_(d){this.a=d},
lfb:function lfb(d,e){this.a=d
this.b=e},
lf_:function lf_(d,e){this.a=d
this.b=e},
leT:function leT(d){this.a=d},
leq:function leq(d,e){this.a=d
this.b=e},
leA:function leA(d,e,f){this.a=d
this.b=e
this.c=f},
ldD:function ldD(d){this.a=d},
lc0:function lc0(d,e){this.a=d
this.b=e},
lby:function lby(d,e){this.a=d
this.b=e},
lb8:function lb8(d,e,f){this.a=d
this.b=e
this.c=f},
lao:function lao(d,e){this.a=d
this.b=e},
l9F:function l9F(d,e){this.a=d
this.b=e},
lap:function lap(d,e){this.a=d
this.b=e},
la6:function la6(d,e){this.a=d
this.b=e},
laq:function laq(d,e){this.a=d
this.b=e},
la5:function la5(d,e){this.a=d
this.b=e},
lar:function lar(d,e){this.a=d
this.b=e},
la4:function la4(d,e){this.a=d
this.b=e},
lci:function lci(d,e){this.a=d
this.b=e},
lbz:function lbz(d,e){this.a=d
this.b=e},
lbA:function lbA(d,e,f){this.a=d
this.b=e
this.c=f},
lb9:function lb9(d){this.a=d},
m3_:function m3_(d){this.a=d},
bqM:function bqM(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
maD:function maD(d){this.a=d},
maC:function maC(d,e){this.a=d
this.b=e},
maE:function maE(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
ma8:function ma8(d,e){this.a=d
this.b=e},
ma9:function ma9(d){this.a=d},
lwT:function lwT(d,e,f){this.a=d
this.b=e
this.c=f},
lwA:function lwA(d,e,f){this.a=d
this.b=e
this.c=f},
lqS:function lqS(d){this.a=d},
lqT:function lqT(d,e){this.a=d
this.b=e},
lqq:function lqq(d){this.a=d},
lpL:function lpL(d,e){this.a=d
this.b=e},
lpK:function lpK(d){this.a=d},
lx_:function lx_(d){this.a=d},
ls_:function ls_(d){this.a=d},
lro:function lro(d,e){this.a=d
this.b=e},
lrn:function lrn(d,e){this.a=d
this.b=e},
lre:function lre(d,e){this.a=d
this.b=e},
ls9:function ls9(d){this.a=d},
lwf:function lwf(d){this.a=d},
lw9:function lw9(d){this.a=d},
lvS:function lvS(d){this.a=d},
lpC:function lpC(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lpv:function lpv(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lpi:function lpi(d,e){this.a=d
this.b=e},
lpu:function lpu(d,e,f){this.a=d
this.b=e
this.c=f},
lp4:function lp4(d,e){this.a=d
this.b=e},
luK:function luK(d){this.a=d},
lsH:function lsH(d,e){this.a=d
this.b=e},
luL:function luL(d){this.a=d},
luM:function luM(d){this.a=d},
lsG:function lsG(d,e){this.a=d
this.b=e},
luO:function luO(){},
luP:function luP(d){this.a=d},
lsE:function lsE(d,e){this.a=d
this.b=e},
luQ:function luQ(d){this.a=d},
luR:function luR(d){this.a=d},
lsD:function lsD(d,e){this.a=d
this.b=e},
luS:function luS(d){this.a=d},
lsC:function lsC(d,e){this.a=d
this.b=e},
luT:function luT(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aV_:function aV_(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c8d:function c8d(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jFl:function jFl(d){this.a=d},
jFc:function jFc(d,e){this.a=d
this.b=e},
aTG:function aTG(d,e){this.c=d
this.a=e},
c_r:function c_r(){this.d=$
this.c=this.a=null},
iMf:function iMf(d){this.a=d},
iLL:function iLL(d){this.a=d},
iLg:function iLg(d,e){this.a=d
this.b=e},
iLM:function iLM(d){this.a=d},
iLf:function iLf(d,e){this.a=d
this.b=e},
iLN:function iLN(d){this.a=d},
iLe:function iLe(d,e){this.a=d
this.b=e},
lMS:function lMS(d){this.a=d},
lLP:function lLP(d){this.a=d},
lKG:function lKG(){},
lKH:function lKH(d){this.a=d},
lKI:function lKI(d){this.a=d},
lKK:function lKK(d,e){this.a=d
this.b=e},
lKL:function lKL(d,e){this.a=d
this.b=e},
lMg:function lMg(){},
lE0:function lE0(){},
lFS:function lFS(d){this.a=d},
lGr:function lGr(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lH2:function lH2(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lGP:function lGP(d){this.a=d},
lGQ:function lGQ(d){this.a=d},
lFs:function lFs(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lFT:function lFT(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lFU:function lFU(d){this.a=d},
lFV:function lFV(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lIL:function lIL(d,e,f){this.a=d
this.b=e
this.c=f},
lIA:function lIA(d){this.a=d},
lIB:function lIB(d){this.a=d},
lEl:function lEl(d,e){this.a=d
this.b=e},
lEk:function lEk(){},
Mi:function Mi(d,e){this.c=d
this.a=e},
blX:function blX(d,e){this.c=d
this.a=e},
jM7:function jM7(d){this.a=d},
c5c:function c5c(d,e,f){this.c=d
this.d=e
this.a=f},
ciV:function ciV(d,e,f){this.b=d
this.c=e
this.a=f},
VG:function VG(d,e,f){this.c=d
this.d=e
this.a=f},
dFu:function dFu(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
jg8:function jg8(){},
dqX:function dqX(d,e,f){this.c=d
this.d=e
this.a=f},
iwr:function iwr(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
brk:function brk(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lZW:function lZW(){},
lZE:function lZE(d){this.a=d},
lYL:function lYL(d){this.a=d},
lYM:function lYM(d){this.a=d},
lYN:function lYN(d){this.a=d},
m_l:function m_l(d,e){this.a=d
this.b=e},
lYf:function lYf(d){this.a=d},
lXi:function lXi(d){this.a=d},
lXk:function lXk(d){this.a=d},
lXj:function lXj(d){this.a=d},
edh:function edh(d){this.a=d},
bQD:function bQD(d,e){this.c=d
this.a=e},
edd:function edd(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kNm:function kNm(d){this.a=d},
kNn:function kNn(d){this.a=d},
kNo:function kNo(d){this.a=d},
kNk:function kNk(d){this.a=d},
kNl:function kNl(d){this.a=d},
kNj:function kNj(d,e){this.a=d
this.b=e},
kNi:function kNi(d){this.a=d},
kNh:function kNh(d){this.a=d},
mbp:function mbp(d){this.a=d},
clf:function clf(d,e){this.c=d
this.a=e},
av6(d,e,f,g,h,i){return new E.SE(d,i,e,h,f,g,null)},
nb6(d,e,f,g,h,i){return new E.Z4(g,h,i,d,e,null,f,null)}},M,E,K,Az,D,P,AA,Aa,L,AB,AC,N,Z,AD,Ab,AE,S,G,AF,AG,AH,AI,R,AJ,Ac,AK,Ad,A_,AL,AM,AN,AO,AP,Ae,AQ,AR,Q,AS,X,T,AT,AU,AV,Af,A0,AW,AX,Ag,AY,AZ,O,F,I,B_,B0,B1,B2,B3,B4,B5,B6,B7,B8,B9,Ba,Bb,Bc,Ah,Bd,Be,A1,Ai,A2,Bf,Bg,Bh,Bi,Bj,Bk,Bl,Bm,Bn
J=c[1]
B=c[0]
C=c[2]
A3=c[1052]
A4=c[1053]
Aj=c[1054]
Ak=c[1055]
Al=c[1064]
Am=c[371]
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
Aw=c[1025]
A7=c[184]
W=c[419]
Ax=c[738]
A8=c[598]
A9=c[1120]
Ay=c[529]
A=a.updateHolder(c[43],A)
M=c[1118]
E=c[70]
K=c[809]
Az=c[354]
D=c[245]
P=c[240]
AA=c[185]
Aa=c[306]
L=c[989]
AB=c[731]
AC=c[326]
N=c[192]
Z=c[279]
AD=c[386]
Ab=c[452]
AE=c[221]
S=c[331]
G=c[986]
AF=c[562]
AG=c[651]
AH=c[352]
AI=c[456]
R=c[220]
AJ=c[992]
Ac=c[284]
AK=c[991]
Ad=c[178]
A_=c[210]
AL=c[1021]
AM=c[692]
AN=c[1018]
AO=c[355]
AP=c[1019]
Ae=c[1020]
AQ=c[749]
AR=c[997]
Q=c[347]
AS=c[171]
X=c[330]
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
B9=c[320]
Ba=c[162]
Bb=c[1030]
Bc=c[1022]
Ah=c[273]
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
A.cLx.prototype={
h(d){var x,w,v=null,u=E.cL(d)
if(u==null)u=$.cK()
x=B.S(d,C.jj)
x=x==null?v:x.as
w=E.JU(B.a([null,u.as],y.L))
return Q.bA(v,!1,new A.fym(this,u,x!==!0),v,v,!0,v,!0,v,v,!1,v,!0,C.r,!1,w,v,v,this.f,v,O.ad,!1,v,this.r,v,v,v,v)}}
A.cM0.prototype={
h(d){var x=this,w=null,v=x.w,u=x.r,t=E.cL(d)
t=(t==null?$.cK():t).bm
return new B.cU(B.J(w,w,w,new A.b5n(u,E.wH(!0,!1,w,1,w,new A.fzZ(x,v),!1,w,!1,t,w,x.d,new B.a6(!0,E.nzX(v,w,u),w),w,w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,C.o,w),w)}}
A.cLk.prototype={
h(d){var x,w=this,v=E.cL(d)
if(v==null)v=$.cK()
x=E.cL(d)
x=B.a([null,(x==null?$.cK():x).y1],y.L)
return E.nb1(E.ua(new Aa.w(x,C.n),E.nUO(!0,w.d,w.r,w.f,w.x,w.e)),v.y1)}}
A.b5n.prototype={
aS(d){return d.f!==this.f}}
A.cLp.prototype={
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
return new B.n(AF.ei,B.J(r,r,r,F.C(B.a([new B.u(r,u*t,B.Q(B.a9(E.mT(d,Ay.dw,s,16),r,!1,r,new A.dw1(s,r),C.r,!1),r,r),r),Ab.aD,F.R(E.mf(v,r,r,x.u(s),r),1)],y.p),C.v,r,C.b,C.j,0,r,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),r)}}
A.dw1.prototype={
J(d,e){var x,w,v=e.d9(C.L),u=e.gaF()
$.B()
x=B.F()
w=this.b
x.r=w.C(w.a*0.45).gt()
x.z=AB.lQ
return d.bV(v,u/2+1,x)},
X(d){return!d.b.i(0,this.b)}}
A.bZV.prototype={
p(){return new A.c_c()}}
A.c_c.prototype={
gec(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cC(new B.dD(w,C.cK,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cC(new B.dD(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.gec(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
cig(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return E.bGu(v,Ar.x9,v,K.TQ,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.cL(u)
if(x==null)x=$.cK()
u=w.a
return new P.qI(u.c.a.c,u.d,new A.iDv(x),new A.iDw(w),L.lt,v)},
cih(){return new AZ.t6(new A.iE6(this),new A.iE7(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cH(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iJu(this),null,this.a.c.a.c,null)}}
A.bXc.prototype={
h(d){var x=this,w=null
return E.wH(!0,!1,w,1,w,new A.ihv(x,d),!1,w,w,w,w,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w,B.d(x.c.fN(x.e),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))}}
A.bqM.prototype={
h(d){var x,w,v=null,u=this.c,t=u?0:-48
t=B.dG(this.d?0:-48,M.dH2,v,v,0,0,t,v)
x=y.p
w=B.a([],x)
if(!u)w.push(K.aa8)
w.push(this.e)
return B.e7(new B.ac(C.N,v,C.a0,C.C,B.a([t,B.h(w,C.k,v,C.b,C.f,0,C.c)],x),v),C.m,v)}}
A.aV_.prototype={
p(){return new A.c8d(this.$ti.l("c8d<1>"))}}
A.c8d.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nzP(t,w.e,new A.jFl(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aTG.prototype={
p(){return new A.c_r()}}
A.c_r.prototype={
gc_(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dl()
v=P.ui(x.i(0,B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc_()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bv(new A.iMf(this),null,this.gc_(),null)}}
A.Mi.prototype={
h(d){return B.b9(B.Q(this.c,null,null),24,null)}}
A.blX.prototype={
h(d){var x=E.cL(d),w=(x==null?$.cK():x).a,v=C.q.a5(C.d.eh(G.bh,new A.jM7(this)),3)
A:{if(0===v){x=w.as
break A}if(1===v){x=w.Q
break A}x=w.z
break A}return B.b9(new E.L_(E.fxB(x,w).l1(4),K.qd.na(16),!0,null,null),16,null)}}
A.c5c.prototype={
h(d){var x,w,v,u,t,s=null,r=E.cL(d),q=(r==null?$.cK():r).a
r=Q.bS(d)!==O.aa?C.ac:B8.ip
x=this.d
w=this.c
v=w?q.as.a:q.d
u=Ac.e3(w?q.as.b:q.id,-1,C.O,1)
t=B.a([],y.V)
if(w)t.push(new B.ce(0,C.aM,q.as.a.C(0.45),C.L,x))
return A7.ls(s,s,s,s,C.aJ,new B.ah(v,s,u,s,t,s,s,C.bD),r,s,x,s,s,s,s,s,x)}}
A.ciV.prototype={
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
A.VG.prototype={
bkO(){var x,w,v,u,t,s=null,r=y.p,q=B.a([],r)
for(x=H.a_(this.d,0,y.l),w=J.O(x.a),x=x.b,v=new H.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=B.a([],r)
if(u.a>0)t.push(K.aa8)
t.push(u.b)
C.d.D(q,t)}return E.pJ(s,s,B.h(q,C.k,s,C.b,C.f,0,C.c),!0,this.a,s,C.H,!0,s,s)},
h(d){var x=null
return E.Z1(this.d,B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))}}
A.dFu.prototype={
h(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=E.cL(a8)
if(a7==null)a7=$.cK()
x=a7.a
w=$.dl()
v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.q.cs(C.d.aM(u,480,new A.jg8())+479,480)*480
s=this.c
r=a7.b.w
q=B.d(s.aW(t),a6,a6,a6,a6,a6,a6,a6,a6,a6,r,a6,a6,a6,a6,a6)
p=y.p
o=B.a([],p)
for(u=H.a_(u,0,y.S),n=J.O(u.a),u=u.b,m=new H.a0(n,u),l=x.ch,k=y.O,j=this.e,i=x.ay,h=s.a===G.ao,g=w.a,f=w.b,w=w.c;m.B();){e=m.c
e=e>=0?new B.v(u+e,n.gF()):B.M(B.Z())
d=e.a
a0=e.b
e=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
e=s.gcr()[B.b5(e)-1]
a1=s.aW(a0)
a2=""+d
a3=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a3=a3.a===g&&a3.b===f&&a3.c===w
if(j){a4=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a4=(h?G.cd[B.b5(a4)-1]:s.gcr()[B.b5(a4)-1])[0]}else{a4=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a4=h?G.cd[B.b5(a4)-1]:s.gcr()[B.b5(a4)-1]}a5=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a2=B.h(B.a([new F.bn(1,C.a8,new A.dqX(a0/t,a3,new H.aw("today-day-slot-"+a2,k)),a6),new B.N(a4,a6,r.yz(a5.a===g&&a5.b===f&&a5.c===w?i:l,0),a6,a6,a6,a6,a6,a6,a6,1,a6,a6,a6,a6,a6,new H.aw("today-day-label-"+a2,k))],p),C.h,a6,C.b,C.j,8,C.c)
o.push(new F.bn(1,C.a8,new B.dh(new B.fZ(a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,e+", "+a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6,a6,a6,a6),!1,!1,a6,!0,!1,a2,a6),a6))}return E.pJ(a6,a6,B.h(B.a([q,F.R(F.C(o,C.k,A1.AG,C.b,C.j,0,a6,a6),1)],p),C.k,a6,C.b,C.j,4,C.c),!0,L.iM,a6,AM.f3,!1,a6,a6)}}
A.dqX.prototype={
h(d){var x,w=null,v=E.cL(d),u=(v==null?$.cK():v).a,t=this.d?u.as:u.Q
v=t.a
x=AS.rK(v,B.a([u.d],y.Z),3)
return B.Q(new B.u(14,w,new H.a5(new A.iwr(this,u,x,x.i(0,v)?t.c:B.dE(I.fP,x)),w),w),w,w)}}
A.brk.prototype={
gfi(){var x=this.d
return x===$?this.d=AA.zI(new A.lZW()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.S()},
cH(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cH=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghS())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.cr6(new A.lZE(r),p,y.y),$async$cH)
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
return B.aq($async$cH,w)},
bv(d){return this.bmk(d)},
bmk(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bv=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cH(),$async$bv)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fh(null)
x=6
return B.ae($.aE.gpl(),$async$bv)
case 6:case 5:if(u.c!=null)u.a.c.fd(d)
case 1:return B.ap(v,w)}})
return B.aq($async$bv,w)},
dt(d){return this.cGL(d)},
cGL(d){var x=0,w=B.ar(y.H),v=this,u,t
var $async$dt=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cH(),$async$dt)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fh(d)
return B.ap(null,w)}})
return B.aq($async$dt,w)},
hl(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===G.d7){v=v.as
v=(v==null?w:v.ghS())===!0&&x.a.c.jz()}else v=u
else v=u
else v=u
if(v){AE.wp()
v=x.gfi()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.n0T(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
eb(){var x=0,w=B.ar(y.H),v=this,u
var $async$eb=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(G.bj),$async$eb)
case 2:if(v.c!=null&&v.a.c.r===G.bj){u=v.a.c
u.fd(G.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$eb,w)},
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
v.push(new S.bV([s.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),s.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),s.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),s.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t.a],o,o,new A.m_l(p,t),o,C.ap,o,!0,o))}v.push(new S.bV(new D.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,A.lrO(p),o,C.ap,o,!0,o))
v.push(new S.bV(new D.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),o,o,p.gip(),o,C.ap,o,!0,o))
s=p.a.c
if(s.as!=null){s=new D.e(s.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
r=p.c
r.toString
q=N.et()
v.push(new S.bV(s,o,o,p.gi9(),o,C.ap,Z.id(r,new B.cG(C.cT,!N.et(),!1,!1,q,C.aO),!0),!0,o))}E.o3r(v,x,n,w)},
giB(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.ab,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Z5(E.AF(!1,B.b6(Y.h3,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=N.et()
v=r+"  "+Z.id(w,new B.cG(C.f8,!N.et(),!1,!1,v,C.aO),!0)
v=E.Z5(E.AF(!1,B.b6(AK.r6,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,v,t),v)
r=v}return r},
jR(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.y.a){case 1:r=d.$0()
break
case 2:x=B.b6(Al.FV,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=r.b.b
v=B.d(new D.e(w).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=B.d(new D.e(w).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
u=this.c
u.toString
v=E.bGu(E.jV(B.d(Q.T(u).ghP(),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),Bc.v7,!1,s,r.gdU()),x,w,K.aaa,v)
r=v
break
case 0:r=new D.e(r.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(t=0;t<4;++t)x.push(M.dGJ)
r=B.J(s,s,s,B.h(x,C.k,s,C.b,C.j,8,C.c),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bv(new A.lYf(this),null,this.a.c,null)}}
A.edh.prototype={
h(d){var x,w,v=null,u=E.cL(d)
if(u==null)u=$.cK()
x=u.a
w=E.fxB(x.as,x)
return B.J(v,v,v,F.C(B.a([B.b9(new E.L_(w,K.qd.na(40),!0,B.Q(B.b6(B7.r7,v,v,w.e,v,v,v,v,v,v,v,18,v,v),v,v),v),40,v),new F.au(1,C.R,B.d("Stint",v,v,v,v,v,v,v,v,v,u.b.c,v,v,v,v,v),v)],y.p),C.h,v,C.b,C.j,12,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,"Stint",v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)}}
A.bQD.prototype={
p(){return new A.edd(new B.al(null,y.t))}}
A.edd.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oF()
w=P.uy(x,v.a.c,$.o92())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bv(new A.kNm(this),null,this.gfw().b,null)}}
A.clf.prototype={
p(){var x=null,w=y.z
return new A.brk(new F.cC(I.bv,$.a4()),new B.al(x,y.f),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["~(k0)","a4L(c)","A(ha)","~()","bX<~>()","eH(c,D)","a5()","Z3<~>(b(c))","~(ew)","D9(c)","b8(c,cC,~()?)","a5(c,b?)","ka<l>(c,D)","bB(c,Y<V>,b?)","SE(c)","k9<a8?>(c,b?)","LX(c)","av9()","yo(c,D)","bqM(c,x)","b5l(c,W<x>)","b5h(c,ck)","av5(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j5))","b5A(c,ck)","b5k(c)","fg(c)","~(el)","ho(c,b?)","hu(c,D)","hu(c)","~(Y<en>)","aTG(c)","~(eS)","l(ef)","~(ef)","VG(c,iF<aX>)","~(bV)","b5x(c,~(~()))","a4S(b)","auZ(c,b?)","a4R(dB)","~(ek)"])
A.fym.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=this.b,j=new Aa.w(B.a([null,k.as],y.L),e),i=E.wI(j,E.uJ(k,K.iT,e,this.c,A8.ai,!1,l),k.d.a,A8.ai),h=j.gbg()
h=h==null?l:h.b
if(h==null)h=76
x=k.b
w=x.r
h=E.tR(d,h,w,l)
x=x.x
v=E.tR(d,0,x,l)
u=B.S(d,C.z)
u=u==null?l:u.gR()
if(u==null)u=C.w
t=w.r
t.toString
t=u.Z(t)
u=w.as
if(u==null)u=1
s=B.S(d,C.z)
s=s==null?l:s.gR()
if(s==null)s=C.w
r=j.gaq()
q=s.Z(r==null?18:r)
s=j.gdk()
v=E.Ac(j,1/0,1/0,h+v,0)
h=j.gic()
r=k.c
r=k.e.na(48+r.b*r.c)
k=j.V(d.q(y.I).w)
if(k==null)k=As.RU
p=y.p
o=B.a([],p)
n=i.e
m=this.a
C.d.D(o,B.a([new B.u(l,Math.max(q,t*u),B.Q(B.bs(m.e,new B.ba(q,l,l,l,l,n,l,l,l)),l,l),l),Ab.aD],p))
o.push(F.R(E.mf(m.c,2,C.X,w.I(j.gH()).u(n),l),1))
w=B.a([F.C(o,C.v,l,C.b,C.j,0,l,l)],p)
C.d.D(w,B.a([AD.ar,E.mf(m.d,1,l,x.u(B.z(n,i.a,0.25)),C.bV)],p))
return new Q.bB(s,O.a7,new B.t(v,new E.tF(i,r,!0,h,new B.n(k,B.h(w,C.k,l,C.cU,C.f,0,C.c),l),l),l),l)},
$S:z+13}
A.fzZ.prototype={
$0(){return this.b.$1(!this.a.r)},
$S:0}
A.iDv.prototype={
$2(d,e){var x=null
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,this.a.b.w,C.a1,x,x,x,x)},
$S:59}
A.iDw.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
v=v.cW(x)
w=t[0]
return E.cLD(!0,null,x==="maya",e.c,v,t[3],u,w)},
$S:z+22}
A.iE6.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iE7.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.R(E.a4Q(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.AF(!1,Aw.qc,x,f,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+10}
A.iJu.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iIQ(x,v),null,v,null)},
$S:11}
A.iIQ.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0="Task details",a1="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a2="Estimate (minutes)",a3="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a4="Sch\xe4tzung (Minuten)",a5="Priority",a6="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a7="Priorit\xe4t",a8=this.a,a9=this.b,b0=a8.a.c.a.c.jG(a9.b.a),b1=a8.a.c.a.c,b2=b1.x===G.h7,b3=a9.b,b4=a9.c?a9.jl(new D.e(b1.b.b)):C.dE
b1=a8.a
x=b1.c
w=E.b59(C.aC,a8.giv(),B.d(new D.e(x.a.c.b.b).j(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
if(b2){x=a8.cih()
v=x
x=b1
b1=v}else{b1=x.c
b1.toString
x=N.et()
x=Z.id(b1,new B.cG(C.cT,!N.et(),!1,!1,x,C.aO),!0)
b1=a9.ghS()?a8.a.c.gi9():d
u=a8.a
x=E.Z5(E.zw(!1,B.d(new D.e(u.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),Au.pk,!1,d,b1),x)
b1=x
x=u}x=x.c.a.c
u=x.b.b
t=new D.e(u).j(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
s=x.x
r=y.Q
q=y.p
s=B.a([E.nb7(x.gV3(),t,B.a([new E.rA(G.xY,B.d(new D.e(u).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r),new E.rA(G.h7,B.d(new D.e(u).pH(b0.length),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r)],y.x),s,y.m)],q)
if(b2)s.push(a8.cig())
else{x=E.nb8(B.d(b3.a,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.b6(A5.aBJ,d,d,d,d,d,d,d,d,d,d,d,d,d),d)
u=new D.e(a8.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.a4Q(d,!1,a8.gec(),!0,d,b4.v(0,"title"),d,d,d,d,d,d,d,u,d,1,d,!1,new A.iIz(a8,a9),d,d,d,d,d)
t=new D.e(a8.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.a4Q(d,!1,a8.giP(),!0,d,d,d,d,d,d,d,d,d,t,d,7,3,!1,new A.iIA(a8,a9),d,d,d,d,d)
r=new D.e(a8.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.U(2020,1,1,0,0,0,0)
o=B.U(2040,12,31,0,0,0,0)
o=E.nzD($.dl(),b4.v(0,"due"),p,r,o,a9.gqF(),b3.f)
r=B.d(new D.e(a8.a.c.a.c.b.b).j(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
p=C.q.G(b3.r,5,480)
p=B.a([new B.a6(!0,new E.a4N(r,!0,d),d),new B.a7(C.F,d,d,E.nzV(480,5,new A.iIB(a9,b3),new D.e(a8.a.c.a.c.b.b).j(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),5,p),d)],q)
n=b4.v(0,"estimate")
if(n!=null)p.push(A.nzG(n))
r=B.h(p,C.k,d,C.b,C.j,0,C.c)
p=a8.a.c.a.c.b.b
m=B.d(new D.e(p).j(a5,a6,"\u512a\u5148\u5ea6",a7),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
p=new D.e(p).j(a5,a6,"\u512a\u5148\u5ea6",a7)
l=y.W
k=B.cs([b3.w],l)
j=B.a([],y.u)
for(i=y.J,h=0;h<3;++h){g=L.j3[h]
f=new D.e(a8.a.c.a.c.b.b)
j.push(new E.rA(g,new B.N([f.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),f.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),f.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][g.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),i))}p=B.h(B.a([new B.a6(!0,new E.a4N(m,!0,d),d),E.nb4(!0,new A.iIC(a9,b3),j,k,p,l)],q),C.k,d,C.b,C.j,0,C.c)
m=B.d(new D.e(a8.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
l=B.a([],q)
for(k=b3.x.a,h=0;h<3;++h){e=G.hP[h]
j=new D.e(a8.a.c.a.c.b.b)
l.push(new E.av1(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][e.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k.k(0,e),new A.iF8(a9,e),d))}m=B.h(B.a([new B.a6(!0,new E.a4N(m,!0,d),d),Ag.i3(l,I.av,8,8)],q),C.v,d,C.b,C.j,0,C.c)
l=b3.y
k=a8.a.c.a.c.b.b
j=b3.z
k=B.a([new B.cU(B.J(d,d,l,E.wH(!0,!1,d,1,d,new A.iF9(a9,b3),!1,d,!1,d,d,B.d(new D.e(k).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.a6(!0,new B.fK(!0,E.cLi(!1,new A.iFa(a9,b3),d,!1,l),d),d),d,d),!1,d,d,d,d,d,!1,d,!1,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,C.o,d),d),new A.cM0(B.d(new D.e(k).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),j,new A.iFb(a9,b3),d)],q)
if(j){l=a8.a.c.a.c.b.b
k.push(new A.bXc(new D.e(l),new D.e(l).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b3.Q,new A.iFc(a9),d))}C.d.D(s,B.a([new B.a7(C.F,d,d,x,d),u,t,new H.a5(new A.iFd(a8,b3,b4,a9),d),o,r,p,m,E.Z1(k,d)],q))}return F.pL(!1,A.av6(B.h(s,C.k,d,C.b,C.j,24,C.c),b1,!1,640,!0,w),new A.iFe(a8),y.X)},
$S:z+15}
A.iFe.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iIz.prototype={
$1(d){return this.b.oS(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iIA.prototype={
$1(d){return this.b.oO(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iFd.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gR()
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
s=E.naX(x.a.c.a.c.gkX(),q.v(0,"project"),l,v,new A.iEH(p,u),s,!0,u.d,o)
v=x.a.c.a.c.b.b
n=new D.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new D.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=B.a([],t)
for(r=0;r<5;++r)t.push(G.bT[r].a)
return F.bc(I.K,B.a([new B.u(k,l,s,l),new B.u(k,l,E.naX(x.a.c.a.c.gkU(),q.v(0,"assignee"),v,n,new A.iEI(p,u),t,!0,u.e,o),l)],y.p),I.av,C.y,I.K,24,16,l)},
$S:z+5}
A.iEH.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iEI.prototype={
$1(d){var x=this.a
x.b=this.b.ox(d)
x.W()
return null},
$S:1}
A.iIB.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oy(C.i.a2(d))
x.W()}},
$S:92}
A.iIC.prototype={
$1(d){var x=this.a
x.b=this.b.oB(d.gai(d))
x.W()
return null},
$S:z+30}
A.iF8.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iF9.prototype={
$0(){var x=this.a,w=this.b
x.b=w.n_(!w.y)
x.W()
return null},
$S:0}
A.iFa.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d===!0)
x.W()
return null},
$S:22}
A.iFb.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iFc.prototype={
$1(d){var x=this.a
x.b=x.b.oD(d)
x.W()
return null},
$S:2}
A.ihv.prototype={
$0(){return this.bl9()},
bl9(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new Q.ew(C.q.cs(o,60),C.q.a5(o,60),0)
o=new A.ihB(q,p)
u=v.b
t=y.j
x=B.a2(u,C.ab,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.ae(E.nmm(o,u,B.a([new B.aI(new A.ih7(q,p),null)],y.p),s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.ae(E.cr6(new A.ih8(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.f.$1(r.a*60+r.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.ihB.prototype={
$1(d){return new Af.fg(new A.iho(this.a,this.b),null)},
$S:7}
A.iho.prototype={
$2(d,e){var x=this.a
return E.nA_(this.b.d,1,new A.ihk(x,e),null,x.a)},
$S:z+37}
A.ihk.prototype={
$1(d){return this.b.$1(new A.ihg(this.a,d))},
$S:z+8}
A.ihg.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ih7.prototype={
$1(d){var x=null
return E.zw(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ih0(this.a,d))},
$S:z+9}
A.ih0.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.ih8.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.bGa(B.a([E.av0(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.igZ(d)),E.zw(!1,B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ih_(this.a,d))],y.p),u,v)},
$S:z+1}
A.igZ.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.ih_.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.keM.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d))},
$S:4}
A.lkF.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iS()},
$S:96}
A.lkE.prototype={
$1(d){return A.njd(new A.lkv(this.a))},
$S:103}
A.lkv.prototype={
$1(d){var x=this.a
return new B.bv(new A.lkg(x),null,x.a.c,null)},
$S:136}
A.lkg.prototype={
$2(d,e){return new H.a5(new A.lk1(this.a),null)},
$S:z+11}
A.lk1.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return R.vX(new A.lj4(w,x),new A.lj6(),new A.lj7(w),new A.lj8(w,x),462,new A.lj9(w),v,null,y.N)},
$S:z+12}
A.lj9.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:63}
A.lj8.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.oyK(x),this.b)},
$S:7}
A.lj6.prototype={
$1(d){return E.nb2(d,null,y.H)},
$S:z+7}
A.lj4.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new H.a5(new A.liC(e,x),null),this.b)},
$S:88}
A.liC.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bZV(this.b,x,new H.aw(x,y.O))}return x},
$S:9}
A.lj7.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.b59(C.aC,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===L.ep&&t.gjo().length!==0
x=B.b6(B6.v2,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.av6(A.oEZ(B_.oY(E.nzF(v,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,!1,1040,!1,s)},
$S:z+14}
A.ldX.prototype={
$0(){return A.nOG(this.a)},
$S:0}
A.lfq.prototype={
$1(d){return d.lm()},
$S:z+0}
A.lhu.prototype={
$1(d){var x=this.a.a.c
new A.lg5(d).$1(x.c)
x.W()
return null},
$S:1}
A.lg5.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lhv.prototype={
$1(d){var x,w=null,v=this.a,u=A.oy8(v),t=this.b,s=t.gj_(),r=v.a
if(s===0)t=new D.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new D.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(s).dI(t.gj_())+")"}u=E.jV(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),U.G0,!1,w,u)
t=v.a.c
s=t.e
r=B.b6(s?Y.es:Ap.tw,w,w,w,w,w,w,w,w,w,w,w,w,w)
t=t.b.b
x=[u,E.jV(B.d(s?new D.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),r,!1,w,new A.lg4(v))]
return Ad.tq(C.d.gai(x),w,w,8,C.d.gb5(x),4)},
$S:z+16}
A.lg4.prototype={
$0(){return this.a.a.c.oV()},
$S:0}
A.lhw.prototype={
$1(d){var x=this.a.a.c
new A.lg3().$1(x.c)
x.W()
return null},
$S:3}
A.lg3.prototype={
$1(d){return d.a=L.fl},
$S:z+0}
A.lhx.prototype={
$1(d){var x=this.a.a.c
new A.lg2(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lg2.prototype={
$1(d){return d.d=d.d.dW(B.cs([this.a],y.X))},
$S:z+0}
A.lhy.prototype={
$1(d){var x=this.a.a.c
new A.lg0(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lg0.prototype={
$1(d){return d.e=d.e.dW(B.cs([this.a],y.X))},
$S:z+0}
A.lhz.prototype={
$0(){return this.a},
$S:z+17}
A.lhA.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=e.b,r=u.a
s=s-2*r>1040?s-r-1040:r
x=B.aL(u.c,y.l)
w=u.d
v=w.length
if(v===0)x.push(u.e)
else x.push(E.av7(B.d(new D.e(u.f.a.c.b.b).oi(v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t))
v=y.p
return B9.t7(0,t,C.m,t,C.u,t,I.h5,t,t,t,!1,t,C.x,!1,B.a([new F.Ch(new B.af(r,8,s,48+u.b.r.d),new Ba.LW(B.a([new Bg.ob(B.h(x,C.k,t,C.b,C.j,16,C.c),t),Bh.Je(new A.lg_(w,u.f),w.length,t)],v),t),t)],v))},
$S:z+18}
A.lg_.prototype={
$2(d,e){var x=this.a,w=x[e]
return new A.bqM(e===0,e===x.length-1,A.oxw(this.b,w),new H.aw("task-well-row-"+w.a,y.O))},
$S:z+19}
A.l7N.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.r)
for(x=J.O(e),w=this.b;x.B();)t.push(w[x.gF()])
return E.nb0(new A.l7J(v),t,u)},
$S:z+20}
A.l7J.prototype={
$2(d,e){return E.AF(!1,A6.nS,null,e.e,new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),null)},
$S:z+21}
A.l8f.prototype={
$2(d,e){var x=null
return B.a9(x,x,!1,x,new A.ciV(e,d,x),A9.xS,!1)},
$S:461}
A.l8g.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l8h.prototype={
$0(){var x=this.a,w=this.b
return A.bpz(x,w,new A.l8_(x,w,this.c))},
$S:0}
A.l8_.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.l8j.prototype={
$0(){return A.nOu(this.a,this.b)},
$S:0}
A.l7E.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.l74.prototype={
$1(d){return d.y},
$S:z+2}
A.l75.prototype={
$0(){var x=this.a,w=this.b
return A.bpz(x,w,new A.l6W(x,w,this.c))},
$S:0}
A.l6W.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l76.prototype={
$0(){return A.eiH(this.a,this.b)},
$S:0}
A.l77.prototype={
$0(){return A.nOu(this.a,this.b)},
$S:0}
A.l9_.prototype={
$2(d,e){var x=this.a
return E.Z5(E.AF(!1,A6.nS,null,e.e,x,null),x)},
$S:z+23}
A.lfb.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oG(this.b),u=w.gfi(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.n0T(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lf_(w,v))},
$S:0}
A.lf_.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oQ(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.leT.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bh[w]
t.push(new E.L2(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.Mi(new A.blX(v.a,u),u),u,u,u,new A.leq(d,v),!1,u,!1,!0,1,u,u,u))}return E.Z1(t,u)},
$S:z+24}
A.leq.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.leA.prototype={
$0(){return this.a.a.c.ov(this.b,this.c)},
$S:0}
A.ldD.prototype={
$0(){return A.l9w(this.a)},
$S:10}
A.lc0.prototype={
$1(d){return new Af.fg(new A.lby(this.a,this.b),null)},
$S:z+25}
A.lby.prototype={
$2(d,e){return B.h(B.a([new H.a5(new A.lb8(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:121}
A.lb8.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.ab,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gR()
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
s=E.fzF(r,u,new A.lao(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.F)
for(m=y.q,p=0;p<3;++p){o=L.iZ[p]
l=new D.e(x.a.c.b.b)
n.push(new E.yA(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.fzF(n,u,new A.lap(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(G.bh[p].a)
l=x.a.c
k=y.N
m=E.naW(j,j,l.gkX(),r,new A.laq(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(G.bT[p].a)
return F.bc(I.K,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.naW(j,j,x.a.c.gkU(),l,new A.lar(t,q),n,j,t.d,k),j)],y.p),I.av,C.y,I.K,16,24,j)},
$S:z+5}
A.lao.prototype={
$1(d){return this.b.$1(new A.l9F(this.a,d))},
$S:z+26}
A.l9F.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lap.prototype={
$1(d){return this.b.$1(new A.la6(this.a,d))},
$S:z+41}
A.la6.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.laq.prototype={
$1(d){return this.b.$1(new A.la5(this.a,d))},
$S:17}
A.la5.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lar.prototype={
$1(d){return this.b.$1(new A.la4(this.a,d))},
$S:17}
A.la4.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.lci.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.av0(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lbz(w,d)),E.zw(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lbA(this.a,w,d))],y.p)},
$S:187}
A.lbz.prototype={
$0(){A.nOG(this.a)
this.b.$0()},
$S:0}
A.lbA.prototype={
$0(){var x=this.b.a.c
new A.lb9(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lb9.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m3_.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+28}
A.maD.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+29}
A.maC.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.maE.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.ma8(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a3(u.c.$1(d),C.m,t,C.u,t,t,t,t,t,t,!1,C.x)
w=B.a([],y.p)
v=J.cv(r)
if(v.gaf(r)>1)C.d.D(w,v.qd(r,v.gaf(r)-1))
w.push(E.av0(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.ma9(d)))
if(v.gf6(r))w.push(v.gb5(r))
return E.bGa(w,x,s)},
$S:z+1}
A.ma8.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.ma9.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lwT.prototype={
$0(){return new H.a5(new A.lwA(this.a,this.b,this.c),null)},
$S:z+6}
A.lwA.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=e.b,m=n>=760,l=y.p,k=B.a([],l),j=this.a,i=this.b
if(m)k.push(F.C(B.a([F.R(j,1),new B.u(280,o,A.nP7(i),o)],l),C.h,o,C.b,C.j,32,o,o))
else C.d.D(k,B.a([j,A.nP7(i)],l))
switch(this.c.a){case 0:n=i.c
n.toString
n=E.cL(n)
x=(n==null?$.cK():n).b
n=i.a.c
w=n.jb(n.Q)
n=i.a.c
v=n.b.e
u=B3.vc(n)
n=i.c
n.toString
n=B.S(n,C.z)
n=n==null?o:n.gR()
t=(n==null?C.w:n).Z(1)
n=i.a.c.b.b
j=new D.e(n).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(n).gn4()
r=E.nzJ(o,j,o,u.b,o,new D.e(n).ps(w,v),160*C.i.G(t,1,1.6),u.a,s)
s=i.a.c.b.b
q=B.h(B.a([B.d(new D.e(s).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),o,o,o,o,o,o,o,o,o,x.w,o,o,o,o,o),B.d(new D.e(s).aW(v),o,o,o,o,o,o,o,o,o,x.d,o,o,o,o,o),B.d(new D.e(i.a.c.b.b).oU(w,v),o,o,o,o,o,o,o,o,o,x.f,o,o,o,o,o)],l),C.v,o,C.b,C.j,4,C.c)
s=B.a([],l)
if(t>1.4)C.d.D(s,B.a([B.Q(r,o,o),q],l))
else s.push(F.C(B.a([r,F.R(q,1)],l),C.h,o,C.b,C.j,24,o,o))
if(w>0)s.push(A.oA6(i,i.a.c.Q))
n=A.lrO(i)
s.push(E.zw(!1,B.d(new D.e(i.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),W.ek,!1,o,n))
s=B.h(s,C.k,o,C.b,C.j,12,C.c)
i=A.ozk(i,m)
n=m?F.C(B.a([F.R(s,2),F.R(i,3)],l),C.v,o,C.b,C.j,24,o,o):B.h(B.a([s,i],l),C.k,o,C.b,C.j,24,C.c)
break
case 1:n=m?(n-24)/2:o
p=A.ovq(i)
if(n==null){n=B.a([new A_.hI(A.nNl(i),150,8,o),A.nMZ(i)],l)
if(p!=null)n.push(p)
n.push(A.nMp(i,220))}else{j=B.aL(A.nNl(i),y.l)
if(p!=null)j.push(p)
n=B.a([new A_.hI(j,150,8,o),new A_.hI(B.a([A.nMZ(i),A.nMp(i,Math.max(220,n*7/12-42))],l),300,24,o)],l)}n=B.h(n,C.k,o,C.b,C.j,24,C.c)
break
default:n=o}k.push(n)
return B.h(k,C.k,o,C.b,C.j,24,C.c)},
$S:16}
A.lqS.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lqT.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.cL(p)
x=(p==null?$.cK():p).b.r
p=this.b
w=B.bd(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gR()
t=B5.ks(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).oY(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:97}
A.lqq.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lpL.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:116}
A.lpK.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:91}
A.lx_.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d*60))},
$S:4}
A.ls_.prototype={
$0(){return A.lr2(this.a)},
$S:10}
A.lro.prototype={
$1(d){return new A.aTG(this.a.a.c,this.b)},
$S:z+31}
A.lrn.prototype={
$1(d){var x=null
return B.a([E.zw(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),W.ek,!1,x,new A.lre(this.a,d))],y.p)},
$S:199}
A.lre.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ot(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.ls9.prototype={
$0(){return A.lvJ(this.a)},
$S:10}
A.lwf.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bGa(B.a([E.av0(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lw9(d)),E.zw(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lvS(d))],y.p),x,v)},
$S:z+1}
A.lw9.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lvS.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lpC.prototype={
$0(){return this.blo()},
blo(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.ma2(new A.lpu(p,u,r),new A.lpv(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lpv.prototype={
$1(d){var x=this,w=x.f
return new A.aV_(x.b,x.c,x.d,x.e,new A.lpi(x.a,w),null,w.l("aV_<0>"))},
$S(){return this.f.l("aV_<0>(c)")}}
A.lpi.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lpu.prototype={
$1(d){var x=null
return B.a([E.zw(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lp4(this.a,d))],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lp4.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.luK.prototype={
$1(d){var x=this.a
new A.lsH(x,d).$0()
x.W()
return null},
$S:z+32}
A.lsH.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.luL.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vw(d)},
$S:4}
A.luM.prototype={
$1(d){var x=this.a
new A.lsG(x,d).$0()
x.W()
return null},
$S:8}
A.lsG.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.luO.prototype={
$1(d){return d.c},
$S:z+33}
A.luP.prototype={
$1(d){var x=this.a
new A.lsE(x,d).$0()
x.W()
return null},
$S:z+34}
A.lsE.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.luQ.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:295}
A.luR.prototype={
$1(d){var x=this.a
new A.lsD(x,d).$0()
x.W()
return null},
$S:3}
A.lsD.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.luS.prototype={
$1(d){var x=this.a
new A.lsC(x,d).$0()
x.W()
return null},
$S:8}
A.lsC.prototype={
$0(){return this.a.e=C.i.a2(this.b*60)},
$S:0}
A.luT.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.C(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.ab,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:49}
A.jFl.prototype={
$1(d){var x=this.a
x.n(new A.jFc(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jFc.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iMf.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qK(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.nzE($.dl(),p.v(0,"start"),m,o,l,q.gpB(),n),E.Z1(B.a([new A.bXc(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iLL(t),u)],k),u)],k)
x=p.v(0,"end")
if(x!=null)k.push(A.nzG(x))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.C)
for(m=y.Y,w=0;w<3;++w){v=G.bh[w]
n.push(new E.yA(v.a,new B.N(D.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.fzF(n,o,new A.iLM(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.a4Q(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,u,s,u,5,2,!1,new A.iLN(t),u,u,u,u,u))
return B.h(k,C.k,u,C.b,C.f,16,C.c)},
$S:87}
A.iLL.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLg(x,d).$0()
w.W()
return null},
$S:2}
A.iLg.prototype={
$0(){return this.a.gc_().c=this.b},
$S:0}
A.iLM.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLf(x,d).$0()
w.W()
return null},
$S:1}
A.iLf.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iLN.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLe(x,d).$0()
w.W()
return null},
$S:1}
A.iLe.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.lMS.prototype={
$0(){return new H.a5(new A.lLP(this.a),null)},
$S:z+6}
A.lLP.prototype={
$2(b6,b7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2=null,b3="\u060c ",b4=" \xb7 ",b5=B.S(b6,C.z)
b5=b5==null?b2:b5.gR()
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
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.oBB(b5,t[o]))
p=b5.a.c.b.b
m=B.d(new D.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
p=n===0?b2:new D.e(p).nY(new B.aU(t,new A.lKG(),B.aM(t).l("aU<1>")).gaf(0),t.length)
p=p==null?b2:B.d(p,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
q.push(E.wH(!0,!1,M.fnv,1,b2,new A.lKH(b5),!1,b2,b2,b2,p,m,b2,b2,b2))
l=new A.VG(s,q,AU.ik)
k=b5.a.c.gnZ()
q=new D.e(b5.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
s=B.a([],r)
if(k.length===0)s.push(E.wH(!0,!1,b2,1,b2,b2,!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
for(p=H.a_(k,0,y._),n=J.O(p.a),p=p.b,m=new H.a0(n,p),j=y.w,i=y.O;m.B();){h=m.c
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
a1=a1==null?b2:a1.gR()
if((a1==null?C.w:a1).Z(1)>=1.5)a1="\n"
else a1=b5.a.c.b.b===G.ao?b3:b4
s.push(new E.L2(new B.N(a0,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.N(d+a1+b5.a.c.c4(f[4]),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.Mi(new A.blX(e,b2),new H.aw("today-blocks-lead-"+h.a,i)),b2,b2,b2,b2,!1,b2,!1,!0,2,b2,b2,b2))}s.push(E.wH(!0,!1,M.fnG,1,b2,new A.lKI(b5),!1,b2,b2,b2,b2,B.d(new D.e(b5.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,b2,b2))
a2=new A.VG(q,s,A2.nx)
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
h=h==null?b2:h.gR()
if((h==null?C.w:h).Z(1)>=1.5)h="\n"
else h=b5.a.c.b.b===G.ao?b3:b4
q.push(new E.L2(new B.N(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.N(n+h+b5.a.c.c4(a4.d),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.Mi(Aj.C8,new H.aw("today-later-lead-"+a4.a,i)),b2,b2,b2,new A.lKK(b5,a4),!1,b2,!1,!0,2,b2,b2,b2))}a5=new A.VG(s,q,A2.nz)
s=new D.e(b5.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
q=B.a([],r)
for(o=0;o<5;++o){a6=G.bT[o]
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
break A}q.push(new E.L2(new B.N(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2,new B.N(n,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.a6(!0,new E.YY(2,h,36,b2,new H.aw("today-team-lead-"+p,i)),b2),b2,b2,b2,b2,!1,b2,!1,!0,1,b2,b2,b2))}a8=new A.VG(s,q,A2.m8)
s=b5.a.c.jw(G.iQ)
a9=P.lm(new A.lKL(b5,u),b5.a.c.a.e.$0(),s,y.k)
s=new A.lMg()
b0=new H.co(A.oBX(b5),b5.w)
b1=new H.co(A.oCi(b5),b5.y)
q=b5.a.c.b.b
p=$.dl()
n=new D.e(q).gcr()[B.b5(p)-1]
m=q===G.ao?b3:b4
p=new D.e(q).hH(p)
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
if(v)C.d.D(q,B.a([X.lT(b2,B.a([new X.fu(b2,b2,B.a([b0,C.an,b1],r))],y.T),A1.nX,T.dC,T.fD),A.oBc(b5,l,a8,t.length!==0),F.C(B.a([F.R(s.$1(B.a([a2,a5],r)),1),F.R(a9,1)],r),C.v,b2,C.b,C.j,24,b2,b2)],r))
else C.d.D(q,B.a([b0,b1,B.iy(l,b5.x,b2,b2),a2,a8,a9,a5],r))
return s.$1(q)},
$S:9}
A.lKG.prototype={
$1(d){return d.y},
$S:z+2}
A.lKH.prototype={
$0(){return this.a.bv(G.d7)},
$S:0}
A.lKI.prototype={
$0(){return this.a.bv(G.f9)},
$S:0}
A.lKK.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lKL.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new D.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fh(j.a.c.z.a[0]))h.push(E.wH(!0,!1,k,1,k,k,!1,k,k,k,k,B.d(new D.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k,k))
for(x=H.a_(j.a.c.z.a[0],0,y.b0),w=J.O(x.a),x=x.b,v=new H.a0(w,x),u=this.b,t=e.b,s=y.O;v.B();){r=v.c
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
n=new D.e(n.b.b).l3(q,n.cW(p[3]))
m=j.a.c.b.b
l=D.aW(p[4],m)
p=p[0]
t.toString
p=new D.e(m).oR(p,t)
h.push(new E.L2(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,new B.N(l+u+B.jF(p," "," "),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new A.Mi(new B.c4(o,k,k,k,k,k,k,k,k,k,k,k,k,k),new H.aw("today-feed-lead-"+r.a,s)),k,k,k,k,!1,k,!1,!0,3,k,k,k))}return new A.VG(i,h,Bf.pL)},
$S:z+35}
A.lMg.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lE0.prototype={
$3$level(d,e,f){var x=f?T.fD:T.m5
return X.lT(null,B.a([new X.fu(null,null,B.a([d,C.an,e],y.p))],y.T),A1.nX,T.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:174}
A.lFS.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.lGr.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.cr6(new A.lH2(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lH2.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a,l=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),k=o.b,j=B.a([E.av0(B.d(new D.e(k.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,new A.lGP(d))],y.p),i=k.a.c.b.b,h=new D.e(i).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
i=B.d(new D.e(i).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
x=o.c
w=C.i.G(x,1,1.6)
x=x>1.4?3:5
v=B.a([],y.c)
for(u=o.d,t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.H)(u),++r){q=u[r]
p=k.a.c
v.push(new S.bV(D.aW(q.b,p.b.b),n,n,n,n,B.a([p.c4(q.d)],s),n,!0,q.a))}return E.bGa(j,B.J(n,n,n,new A.cLk(v,new A.lGQ(d),h,i,!0,52*w*x,n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),l)},
$S:z+1}
A.lGP.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lGQ.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+36}
A.lFs.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).oa(s)
u=new D.e(u.a.c.b.b).oJ(x)
t=w.e
t=w.d?t.cx:t.ch
return new B.hf(B.J(v,v,v,AH.cJ(C.F,B.d(x,L.jh,v,v,v,v,v,v,v,v,w.c.b.v6(t,Am.a5,44,1.1),v,C.U,v,v,v),AI.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.lFT.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=D.aW(x.c.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,L.jg,w,w,w,w,w,w,w,w,x.d.d.u(e),w,w,w,w,w)},
$S:362}
A.lFU.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.lFV.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.zw(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Ao.G1,!1,Ae.hG,s.gop())
s=u.b.length===0
x=s?t:u.c
w=E.jV(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.FY,!1,Ae.i_,x)
if(u.d)v=Ad.tq(q,t,t,8,w,4)
else{s=s?t:u.c
v=E.zw(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.FX,!1,t,s)}s=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lIL.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Open tasks",l="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",k="Offene Aufgaben",j="Hours this week",i="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",h="Stunden diese Woche",g=B.S(d,C.z)
g=g==null?n:g.gR()
x=(g==null?C.w:g).Z(1)
w=e.b/x
g=this.a
v=g.a.c
u=new D.e(v.b.b).dI(v.gj6().length)
t=new D.e(g.a.c.b.b).aW(this.b)
v=g.a.c.b.b
s=B.d(new D.e(v).j(m,l,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=B.d(u,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
q=A.nzL(A3.v6,Ai.w3,s,new A.lIA(g),new D.e(v).j(m,l,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",k)+", "+u,r)
r=B.d(new D.e(v).j(j,i,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",h),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
s=B.d(t,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
p=A.nzL(A4.rb,Ai.w4,r,new A.lIB(g),new D.e(v).j(j,i,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",h)+", "+t,s)
o=new A.dFu(new D.e(v),this.c,w<260,n)
v=y.p
s=B.a([],v)
if(x>=1.5&&w<300)s.push(B.h(B.a([q,p],v),C.k,n,C.b,C.j,4,C.c))
else s.push(new AC.e8(F.C(B.a([F.R(q,1),F.R(p,1)],v),C.k,n,C.b,C.j,4,n,n),n))
if(e.d<1/0)s.push(F.R(o,1))
else s.push(new B.u(n,136*C.i.G(x,1,1.5),o,n))
return B.h(s,C.k,n,C.b,C.j,12,C.c)},
$S:16}
A.lIA.prototype={
$0(){return this.a.bv(G.d7)},
$S:0}
A.lIB.prototype={
$0(){return this.a.bv(G.f9)},
$S:0}
A.lEl.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.lEk.prototype={
$2(d,e){var x=null
return B.a9(x,x,!1,x,new A.ciV(e,d,x),A9.xS,!1)},
$S:461}
A.jM7.prototype={
$1(d){return d.a===this.a.c},
$S:93}
A.jg8.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.iwr.prototype={
$2(d,e){var x,w=this,v=null,u=w.b,t=Ac.e3(u.go,-1,C.O,1),s=w.a.c
if(s<=0)s=Be.oe
else{x=e.d
x=new B.fV(C.nD,v,C.au,new B.u(14,C.i.G(x*s,14,x),B.h(B.a([F.R(new B.aA(w.c,!0,v,v),1),new B.u(v,3,new B.aA(w.d,!0,v,v),v)],y.p),C.k,v,C.b,C.j,0,C.c),v),v)
s=x}return new B.ad(new B.ah(u.d,v,t,C.nD,v,v,v,C.V),C.S,new B.a7(At.be,v,v,s,v),v)},
$S:250}
A.lZW.prototype={
$1(d){return new E.a4S(d,null)},
$S:z+38}
A.lZE.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bGa(B.a([E.av0(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lYL(d)),E.jV(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lYM(d)),E.zw(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lYN(d))],y.p),u,v)},
$S:z+1}
A.lYL.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lYM.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lYN.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m_l.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lYf.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Add entry",g="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",f="\u8a18\u9332\u3092\u8ffd\u52a0",e="Eintrag hinzuf\xfcgen",d="maya",a0="Fieldwork Studio",a1=this.a,a2=a1.a.c
if(!a2.f){x=B.b6(A5.aBc,i,i,i,i,i,i,i,i,i,i,i,i,i)
a2=a2.b.b
w=B.d(new D.e(a2).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return A.av6(E.bGu(E.zw(!1,B.d(new D.e(a2).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i,new A.lXi(a1)),x,i,K.dGR,w),i,!1,1040,!0,i)}a2=B.a([],y.D)
for(x=H.a_(B.a([new B.v(a1.w,O.aG),new B.v(a1.x,O.bp),new B.v(a1.y,O.bp),new B.v(a1.z,O.aG)],y.U),0,y.b),w=J.O(x.a),x=x.b,v=new H.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=u.a
s=u.b
u=a1.a.c.b.b
a2.push(new E.a4U(s.a,new D.e(u).gkh()[t].a,new B.N(new D.e(u).gkh()[t].b,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),s.b))}x=a1.a.c
w=x.CW
v=B.a([],y.e)
for(r=0;r<4;++r){u=G.bJ[r].a
q=An.rq[u]
p=new D.e(a1.a.c.b.b)
v.push(new E.Z_(new B.c4(q,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)))}u=a1.a.c
q=u.r
p=u.as
o=u.b.b
n=new D.e(o).j(h,g,f,e)
m=new D.e(o).j(h,g,f,e)
n=E.Z5(E.AF(!0,W.ek,i,A.lrO(a1),m,i),n)
m=A.lrO(a1)
m=E.zw(!1,B.d(new D.e(o).j(h,g,f,e),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),W.ek,!1,i,m)
u=u.cW(d)
o=B.d(a1.a.c.cW(d),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
l=a1.a.c
k=l.b.b
j=B.d(new D.e(k).j(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
o=E.Z1(B.a([E.wH(!0,!1,new B.a6(!0,new E.YY(2,u,36,i,i),i),1,i,new A.lXj(a1),!1,new D.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")+", "+l.cW(d),!1,i,j,o,i,i,i)],y.p),i)
switch(a1.a.c.r.a){case 0:u=A.oCz(a1)
break
case 1:u=A.oz_(a1)
break
case 2:u=A.ozX(a1)
break
case 3:u=A.ozJ(a1)
break
default:u=i}return E.nA0(new E.b5o(v,q.a,new A.lXk(a1),u,i,!1,M.fq5,n,m,o,p==null,i),x.gpE(),w,a2)},
$S:138}
A.lXi.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fd(G.bj)
return null},
$S:0}
A.lXk.prototype={
$1(d){return this.a.bv(G.bJ[d])},
$S:2}
A.lXj.prototype={
$0(){return this.a.bv(G.o4)},
$S:0}
A.kNm.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.kNn(w),t=new A.kNo(v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return E.nzy(q,new A.kNj(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kNk(u),new A.kNl(u),L.i8,s,"Stint")},
$S:z+39}
A.kNn.prototype={
$1(d){var x=this.a
return new A.clf(x.gfw(),x.e)},
$S:7}
A.kNo.prototype={
$1(d){var x=this.a,w=E.o3E(x.r,x.f,d)
if(x.c){x=w.b
return E.Ev(w.ax,w.fx,w.R8,w.w,w.p1,w.y2,w.as,w.p3,w.ba,w.p4,w.cf,w.bW,w.a,w.y1,w.x2,Bl.hY,w.go,w.ah,w.x1,w.cz,w.to,w.Q,w.r,w.y,w.ch,w.U,w.dx,w.f,w.k1,w.fr,w.c0,w.xr,w.cy,w.at,w.z,w.c3,w.fy,w.M,w.bf,w.aD,w.c6,w.e,w.k4,w.cI,w.bI,w.aI,w.cm,w.bk,w.cx,w.d,w.cv,w.rx,w.k3,w.RG,w.bd,w.ry,w.b6,w.b3,w.bm,w.cE,w.p2,w.k2,w.x,w.ay,w.CW,x,w.am,w.id,w.db,w.Y,w.ok,w.aB,w.dy,w.bP)}return w},
$S:z+40}
A.kNk.prototype={
$1(d){return B.a([A.njd(this.a)],y.R)},
$S:150}
A.kNl.prototype={
$1(d){return A.njd(this.a)},
$S:103}
A.kNj.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oE(!0,q)
r=this.a
x=B.az(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cG(C.cT,!u,!1,!1,u,C.aO),new A.kNh(r))}e.toString
return new P.ho(s,B.hy(Bk.Dn(new AO.hw(x,e,t),new A.kNi(r)),q),t)},
$S:z+27}
A.kNi.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.kNh.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.mbp.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:128};(function installTearOffs(){var x=a._instance_0u
x(A.c_c.prototype,"giv","cd",4)
var w
x(w=A.brk.prototype,"gi9","hl",3)
x(w,"gip","eb",4)
x(w,"gkT","i5",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.i,[A.cLx,A.cM0,A.cLk,A.cLp,A.bXc,A.bqM,A.Mi,A.blX,A.c5c,A.VG,A.dFu,A.dqX,A.edh])
x(B.d6,[A.fym,A.iE6,A.iE7,A.iIz,A.iIA,A.iEH,A.iEI,A.iIB,A.iIC,A.iF8,A.iFa,A.iFb,A.iFc,A.ihB,A.ihk,A.ih7,A.ih8,A.keM,A.lkF,A.lkE,A.lkv,A.lj9,A.lj8,A.lj6,A.lj7,A.lfq,A.lhu,A.lg5,A.lhv,A.lhw,A.lg3,A.lhx,A.lg2,A.lhy,A.lg0,A.l7E,A.l74,A.leT,A.lc0,A.lao,A.lap,A.laq,A.lar,A.lci,A.lb9,A.maD,A.maC,A.maE,A.ma8,A.lpL,A.lpK,A.lx_,A.lro,A.lrn,A.lwf,A.lpv,A.lpi,A.lpu,A.luK,A.luL,A.luM,A.luO,A.luP,A.luQ,A.luR,A.luS,A.jFl,A.iLL,A.iLM,A.iLN,A.lKG,A.lMg,A.lE0,A.lFS,A.lH2,A.lGQ,A.lFs,A.lFT,A.jM7,A.lZW,A.lZE,A.lXk,A.kNn,A.kNo,A.kNk,A.kNl,A.mbp])
x(B.dR,[A.fzZ,A.iF9,A.ihv,A.ihg,A.ih0,A.igZ,A.ih_,A.ldX,A.lg4,A.lhz,A.l8g,A.l8h,A.l8_,A.l8j,A.l75,A.l6W,A.l76,A.l77,A.lfb,A.lf_,A.leq,A.leA,A.ldD,A.l9F,A.la6,A.la5,A.la4,A.lbz,A.lbA,A.ma9,A.lwT,A.lqS,A.lqq,A.ls_,A.lre,A.ls9,A.lw9,A.lvS,A.lpC,A.lp4,A.lsH,A.lsG,A.lsE,A.lsD,A.lsC,A.jFc,A.iLg,A.iLf,A.iLe,A.lMS,A.lKH,A.lKI,A.lKK,A.lGr,A.lGP,A.lIA,A.lIB,A.lEl,A.lYL,A.lYM,A.lYN,A.m_l,A.lXi,A.lXj,A.kNi,A.kNh])
w(A.b5n,B.aG)
x(B.hK,[A.dw1,A.ciV])
x(B.k,[A.bZV,A.aV_,A.aTG,A.bQD,A.clf])
x(B.m,[A.c_c,A.c8d,A.c_r,A.brk,A.edd])
x(B.dV,[A.iDv,A.iDw,A.iJu,A.iIQ,A.iFe,A.iFd,A.iho,A.lkg,A.lk1,A.lj4,A.liC,A.lhA,A.lg_,A.l7N,A.l7J,A.l8f,A.l9_,A.lby,A.lb8,A.m3_,A.lwA,A.lqT,A.luT,A.iMf,A.lLP,A.lKL,A.lFU,A.lFV,A.lIL,A.lEk,A.jg8,A.iwr,A.lYf,A.kNm,A.kNj])})()
B.cy(b.typeUniverse,JSON.parse('{"cLx":{"i":[],"b":[]},"cM0":{"i":[],"b":[]},"cLk":{"i":[],"b":[]},"b5n":{"aG":[],"aN":[],"b":[]},"cLp":{"i":[],"b":[]},"dw1":{"X":[]},"bZV":{"k":[],"b":[]},"bqM":{"i":[],"b":[]},"aV_":{"k":[],"b":[]},"aTG":{"k":[],"b":[]},"c_r":{"m":["aTG"]},"VG":{"i":[],"b":[]},"brk":{"m":["clf"]},"bQD":{"k":[],"b":[]},"clf":{"k":[],"b":[]},"c_c":{"m":["bZV"]},"bXc":{"i":[],"b":[]},"c8d":{"m":["aV_<1>"]},"Mi":{"i":[],"b":[]},"blX":{"i":[],"b":[]},"c5c":{"i":[],"b":[]},"ciV":{"X":[]},"dFu":{"i":[],"b":[]},"dqX":{"i":[],"b":[]},"edh":{"i":[],"b":[]},"edd":{"m":["bQD"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eS"),k:x("aX"),I:x("e2"),V:x("o<ce>"),Z:x("o<f>"),i:x("o<L0>"),e:x("o<Z_>"),u:x("o<rA<en>>"),x:x("o<rA<uB>>"),o:x("o<rA<xb>>"),C:x("o<yA<l>>"),F:x("o<yA<ek>>"),G:x("o<yA<el>>"),g:x("o<Z4>"),D:x("o<a4U>"),v:x("o<eo>"),c:x("o<bV>"),r:x("o<cV>"),P:x("o<ej>"),U:x("o<+(dM<m<k>>,jv)>"),R:x("o<d4<@>>"),s:x("o<l>"),T:x("o<fu>"),p:x("o<b>"),n:x("o<r>"),L:x("o<be?>"),J:x("rA<en>"),Q:x("rA<uB>"),a:x("rA<xb>"),Y:x("yA<l>"),q:x("yA<ek>"),d:x("yA<el>"),f:x("al<fk>"),z:x("al<m<k>>"),K:x("al<c_r>"),t:x("al<brk>"),w:x("eT"),W:x("en"),E:x("cV"),j:x("ew"),b:x("+(dM<m<k>>,jv)"),b0:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),cl:x("h_"),aa:x("ef"),N:x("l"),B:x("ek"),A:x("el"),m:x("uB"),aG:x("xb"),aF:x("lE<l>"),O:x("aw<l>"),cb:x("aw<l?>"),l:x("b"),aP:x("aH<aD?>"),y:x("A"),bk:x("r"),S:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){M.dGJ=new E.b5s(null,56,12,null)
M.dH2=new E.L4(null,!0,null,null,null,null,C.H,null,!0,null)
M.fnv=new A.Mi(A3.v6,AV.oS)
M.fnG=new A.Mi(A4.rb,null)
M.fnJ=new A.c5c(!0,8,AR.kQ)
M.fq5=new A.edh(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pdl","o92",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.npi(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(P.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["12sYLnkLTT/55vDQVmPR43qrnjo="]=a.current})($__dart_deferred_initializers__);