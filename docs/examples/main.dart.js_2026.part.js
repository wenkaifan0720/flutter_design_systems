((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,As,At,Au,W,H,X,A_,Av,Aw,U,A8,Ax,Ay,Az,AA,A0,AB,AC,V,AD,AE,AF,AG,A9,A1,AH,AI,A2,Aa,AJ,AK,AL,D,A={
oeX(d){var x,w,v,u,t=P.wG(d.a.c).a,s=t[3],r=t[1],q=t[0],p=t[2]
t=d.a.c.b.b
x=new D.e(t).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
t=new D.e(t).aP(s)
w=new D.e(d.a.c.b.b).n4(s)
v=r===0
u=v?null:new D.e(d.a.c.b.b).aP(Math.abs(r))
v=v?null:new D.e(d.a.c.b.b).i("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche")
w=A.nFa(u,r>0,v,x,t,w)
t=d.a.c.b.b
x=new D.e(t).i("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
t=new D.e(t).aP(q)
v=new D.e(d.a.c.b.b).n4(q)
return B.a([w,A.nFa(null,!0,new D.e(d.a.c.b.b).qA(p),x,t,v)],y.d)},
oZd(d){var x,w,v,u=d.a.c.glz().length
A:{if(0===u){x=null
break A}x=d.a.c
w=x.b.b
v=new D.e(w).i("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pS(x.gq8(),u)
x=A.nFa(null,!0,new D.e(d.a.c.b.b).i("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,x,null)
break A}return x},
oeg(d,e,f){var x=null
return E.biB(B.h(B.a([B.J(x,x,x,new E.Kg(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,x),!1,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),f],y.p),C.k,x,C.b,C.j,12,C.c),T.b1)},
oeE(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=P.wE(d.a.c),t=d.a.c,s=t.b.b,r=new D.e(s).i(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),q=new D.e(s).i(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v)
s=new D.e(s).glt()
return A.oeg(d,r,E.o9t(u.b,60,0,u.a,q,P.wF(t),s,u.c))},
oei(d,e){var x,w,v,u,t=null,s="Estimate and actual time",r="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",q="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",p="Gesch\xe4tzte und tats\xe4chliche Zeit",o=d.a.c.b.b,n=new D.e(o).i(s,r,q,p)
o=new D.e(o).i("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.bC(x)
if(x==null)x=$.bz()
w=d.c
w.toString
w=E.bC(w)
if(w==null)w=$.bz()
w=B.d(o,t,t,t,t,t,t,t,t,t,x.c.d.u(w.a.x),t,t,t,t,t)
x=d.a.c
o=new D.e(x.b.b).i(s,r,q,p)
x=P.wC(x)
v=d.a.c
u=new D.e(v.b.b).glt()
v=P.wD(v)
return A.oeg(d,n,B.h(B.a([w,E.o9C(new D.e(d.a.c.b.b).i("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.krZ(d),e,o,v,x,u)],y.p),C.k,t,C.b,C.j,12,C.c))},
p_G(d){var x=null
return Bb.w5(B.J(x,x,x,B.ug(C.m,x,d.f,C.e7,B.va(),new A.lgN(d),x,x,C.jn,!1,x,C.jx),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lgO(d),y.H)},
ofT(d){return new A.lfK(d)},
ofW(d){var x
d.e.fP(T.dv)
x=d.a.c
new A.lfQ().$1(x.c)
x.V()},
lee(d){var x=0,w=B.ah(y.H)
var $async$lee=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=2
return B.a9(d.bO(),$async$lee)
case 2:if(f&&d.c!=null)d.a.c.po()
return B.af(null,w)}})
return B.ag($async$lee,w)},
p_q(d){return new A.lfD(d)},
p_x(d){return new A.lfN(d)},
lfY(d,e){var x=0,w=B.ah(y.H),v,u
var $async$lfY=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:x=e===F.dD&&d.a.c.ax!=null?3:4
break
case 3:x=5
return B.a9(d.bO(),$async$lfY)
case 5:if(!g||d.c==null){x=1
break}d.a.c.cY(null)
case 4:u=d.a.c
u.y=e
u.V()
case 1:return B.af(v,w)}})
return B.ag($async$lfY,w)},
p_D(d,e,f){var x=null,w=d.a.c.gj6(),v=V.fB(d.a.c.d,y.N),u=d.a.c.c.gnB()&&J.hq(d.a.c.as.a[6]),t=d.a.c,s=t.b.b,r=B.d(new D.e(s).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),q=y.p
r=E.d4G(B.a([E.wI(Bf.vs,x,t.ge0(),x,x,new D.e(s).i("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.giP()],q),!1,x,r)
q=B.a([A.d5s(d.lM(new A.lgf(d,f,v,w,u,e)),x,!1,!0,r)],q)
if(!d.a.c.e){t=d.c
t.toString
q.push(new B.dg(x,x,16,16+B.X(t,C.bc,y.w).w.r.d,x,x,E.o9r(A2.e4,B.d(new D.e(d.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),A.p_q(d)),x))}return new B.ac(C.M,x,C.a_,C.m,q,x)},
p_k(d){var x,w,v,u,t=y.N,s=A.ofP(d,V.fB(d.a.c.d,t)),r=V.fB(d.a.c.d,t).gag(0)===0
t=new D.e(d.a.c.b.b).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
x=B.a([],y.p)
for(w=0;w<3;++w){v=s[w]
u=r?null:v.b
x.push(new E.FO(v.a,u,v.c,v.e,!1,K.a25,null))}return E.o9O(x,new A.le6(d,s,r),t)},
ofP(d,e){var x,w,v,u=null,t=B.aT(e,y.N),s=t.a!==0&&J.mI(d.a.c.as.a[6],new A.le8(t)).cM(0,new A.le9()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
r.toString
w=w.b.b
return B.a([new E.Ki(x,new A.lea(d,t,s),A1.pu,!1),new E.Ki(B.d(new D.e(w).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.leb(d,t,s),A8.CA,!1),new E.Ki(B.d(new D.e(w).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.lec(d,t,s),AG.Cy,!0)],y.A)},
p_A(d,e,f){return E.nF5(!0,new A.lfV(f),A.ofP(d,e),f)},
bsL(d,e,f,g){var x=0,w=B.ah(y.H),v,u,t,s,r,q,p,o,n,m,l
var $async$bsL=B.ai(function(h,i){if(h===1)return B.ae(i,w)
for(;;)switch(x){case 0:m=d.a.c.ax
l=e.k(0,m==null?null:m.c.a)
if(l){x=3
break}else i=l
x=4
break
case 3:x=5
return B.a9(d.bO(),$async$bsL)
case 5:i=!i
case 4:if(i){x=1
break}m=d.c
if(m==null){x=1
break}case 6:switch(f.a){case 0:x=8
break
case 2:x=9
break
case 1:x=10
break
default:x=7
break}break
case 8:d.a.c.j_(e,!g)
x=7
break
case 9:u=d.a.c.pg(e)
m=d.gej()
t=d.c
t.toString
m=$.aF.CW$.x.v(0,m.b)
if(m==null)m=t
t=d.a.c.b.b
E.eC9(m,new D.e(t).i("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(t).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.lg0(d,u))
x=7
break
case 10:t=d.a.c.b.b
s=new D.e(t).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
t=new D.e(t).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen")
r=B.a([],y.aN)
for(q=y.a2,p=0;p<3;++p){o=F.bi[p]
r.push(new E.W2(new B.M(D.az(o.b,d.a.c.b.b),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),o.a,A8.CA,q))}x=11
return B.a9(E.oxj(r,t,m,s,y.N),$async$bsL)
case 11:n=i
if(d.c!=null&&n!=null)d.a.c.p5(e,n)
x=7
break
case 7:case 1:return B.af(v,w)}})
return B.ag($async$bsL,w)},
p_p(d,e){return E.o9z(new A.lff(e),new A.lfg(d),new D.e(d.a.c.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),520)},
p_w(d){return new A.lfG(d)},
ofQ(d,e,f,g){var x,w,v,u,t,s,r,q,p,o,n=null,m="Labels",l="Assignee",k="Zust\xe4ndig",j=new D.e(d.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt"),i=y.s,h=B.a([],i)
for(x=0;x<3;++x)h.push(F.bi[x].a)
w=d.a.c
v=y.N
u=E.hA8(n,n,w.gkT(),j,new A.leV(f),h,n,e.d,v)
w=new D.e(w.b.b).i("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
h=e.a
j=B.a([],y.cz)
for(t=y.bD,x=0;x<3;++x){s=F.h5[x]
r=new D.e(d.a.c.b.b)
j.push(new E.q7(s,[r.i("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),r.i("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),r.i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][s.a],t))}j=E.aPw(j,w,new A.leW(f),h,y.b3)
h=new D.e(d.a.c.b.b).i("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
w=e.b
t=B.a([],y.a)
for(r=y.g,x=0;x<3;++x){s=M.hm[x]
q=new D.e(d.a.c.b.b)
t.push(new E.q7(s,[q.i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),q.i("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),q.i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][s.a],r))}r=y.p
w=B.a([j,E.aPw(t,h,new A.leX(f),w,y.cL)],r)
j=d.a
if(g){j=j.c.b.b
j=B.h(B.a([u,E.hA8(n,n,new D.e(j).gkY(),new D.e(j).i(m,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",m),new A.leY(f),F.bO,n,e.f,y.n)],r),C.k,n,C.b,C.j,12,C.c)
h=new D.e(d.a.c.b.b).i(l,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",k)
i=B.a([],i)
for(x=0;x<5;++x)i.push(F.bb[x].a)
j=B.a([j,E.hA8(n,n,d.a.c.gj2(),h,new A.leZ(f),i,n,e.e,v)],r)}else{j=j.c.b.b
h=new D.e(j).i(l,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",k)
j=new D.e(j).i("Anyone","\u0623\u064a \u0634\u062e\u0635","\u5168\u54e1","Alle")
t=B.a([],i)
for(x=0;x<5;++x)t.push(F.bb[x].a)
q=d.a.c
i=B.a([],i)
for(x=0;x<5;++x){p=F.bb[x].a
if(e.e.k(0,p))i.push(p)}j=E.nFd(j,q.gj2(),h,new A.lf_(f),t,i,v)
i=d.a.c.b.b
h=new D.e(i).i(m,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",m)
v=new D.e(i).i("Any label","\u0623\u064a \u0648\u0633\u0645","\u3059\u3079\u3066\u306e\u30e9\u30d9\u30eb","Alle Labels")
t=B.a([],y.B)
for(x=0;x<3;++x){o=F.bO[x]
if(e.f.k(0,o))t.push(o)}j=B.a([u,B.h(B.a([j,E.nFd(v,new D.e(i).gkY(),h,new A.lf0(f),F.bO,t,y.n)],r),C.k,n,C.b,C.j,12,C.c)],r)}return B.h(B.a([new R.fY(w,180,12,n),new R.fY(j,180,12,n)],r),C.k,n,C.b,C.f,12,C.c)},
lf3(d){var x=0,w=B.ah(y.H),v
var $async$lf3=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:v=d.a.c.c.mS()
x=2
return B.a9(d.biD(new A.lfz(d,v),new A.lfA(d,v),new D.e(d.a.c.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lf3)
case 2:return B.af(null,w)}})
return B.ag($async$lf3,w)},
p_t(d){return new A.lfH(d)},
p8f(d){return new H.a4(new A.mrX(d),null)},
p01(d){var x,w,v,u,t=null,s=d.gj6(),r=d.c.a===F.qN?50:t,q=B.a([],y._)
for(x=0;x<5;++x){w=M.xF[x]
v=L.acC(d,w)
u=w==="title"?3:2
q.push(new A.emB(d,u,w,"",t,v,w==="estimate"))}s=B.aM(s,y.G)
s=new A.emM(d,"",t,q,t,!0,new A.ll4(),s,r,B6.ep,B.al(y.K),$.a6())
s.JZ()
return s},
p3O(d){var x,w=null,v=d.a.c,u=new D.e(v.b.b).qR(v.at)
v=d.a.c
x=new D.e(v.b.b).pD(v.at,!0)
v=d.a.c.b.b
return G.C(B.a([A.o9R(A0.Cx,new A.lSW(d),48,new D.e(v).i("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),G.R(B.J(w,w,w,new B.a5(!0,new H.a4(new A.lSX(d,u,x),w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),1),A.o9R(A0.LE,new A.lSY(d),48,new D.e(v).i("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,w,C.b,C.j,6,w,w)},
p3N(d){var x=d.a.c,w=x.w
return d.aKj(new D.e(x.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),d.lM(new A.lSV(w,d)))},
p3K(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.at,j=l.hx(k),i=J.l6(7,y.k)
for(x=0;x<7;++x)i[x]=B.V(B.ar(k),B.au(k),B.aG(k)+x,0,0,0,0)
w=d.a.c.jl(k)
l=d.a.c
v=l.b.e
u=A5.vz(l)
l=d.c
l.toString
l=B.S(l,C.z)
l=l==null?m:l.gS()
t=(l==null?C.y:l).Z(1)
l=d.c
l.toString
l=E.bC(l)
s=(l==null?$.bz():l).a
l=d.c
l.toString
l=E.bC(l)
r=(l==null?$.bz():l).c
l=d.a.c.b.b
q=new D.e(l).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
p=new D.e(l).gnu()
o=E.o9s(m,q,m,u.b,m,new D.e(l).q1(w,v),160*C.i.F(t,1,1.6),u.a,p)
p=r.x
l=s.x
q=y.p
n=B.h(B.a([B.d(new D.e(d.a.c.b.b).i("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),m,m,m,m,m,m,m,m,m,p.u(l),m,m,m,m,m),B.d(new D.e(d.a.c.b.b).aP(v),m,m,m,m,m,m,m,m,m,r.c.u(s.w),m,m,m,m,m),B.d(new D.e(d.a.c.b.b).pw(w,v),m,m,m,m,m,m,m,m,m,p.u(l),m,m,m,m,m)],q),C.v,m,C.b,C.j,4,C.c)
l=B.a([],q)
if(t>1.4)C.d.D(l,B.a([B.O(o,m,m),n],q))
else l.push(G.C(B.a([o,G.R(n,1)],q),C.h,m,C.b,C.j,18,m,m))
l.push(new H.a4(new A.lSy(d,i,j),m))
l.push(E.N8(B.d(new D.e(d.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),!1,A2.e4,m,A.ohY(d)))
return B.h(l,C.k,m,C.b,C.j,10,C.c)},
p3J(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1=a4.a.c,a2=a1.at,a3=a1.mM(a2)
a1=a4.c
a1.toString
a1=B.S(a1,C.z)
a1=a1==null?a0:a1.gS()
x=(a1==null?C.y:a1).Z(1)>=1.6
if(a3.length===0)return E.bWm(a0,Au.vp,a0,a0,B.d(new D.e(a4.a.c.b.b).i("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0))
a1=a4.a.c.q2(a2,a5)
w=y.p
v=B.a([],w)
for(u=a4.a.c.nH(a2),t=u.length,s=0;s<u.length;u.length===t||(0,B.F)(u),++s){r=u[s]
q=new D.e(a4.a.c.b.b).nG(r)
p=a4.a.c
o=p.b.b
n=o===F.ab?"\u060c ":" \xb7 "
p=new D.e(o).aP(p.hx(a2)[B.b9(r)-1])
o=B.a([],w)
for(m=C.d.gaM(a3),l=new B.mm(m,new A.lSw(r));l.B();){k=m.gG()
j=a4.a.c.b.b
i=k.a
h=D.az(i[3],j)
j=new D.e(j).fQ(i[5])
g=new D.e(a4.a.c.b.b).fQ(i[1])
f=a4.a.c
e=f.b.b===F.ab?"\u060c ":" \xb7 "
f=f.bR(i[4])
d=x?"\n"+new D.e(a4.a.c.b.b).aP(i[1]-i[5]):""
i=x?a0:new B.M(new D.e(a4.a.c.b.b).aP(i[1]-i[5]),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
o.push(new E.Kh(new B.M(h,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),new B.M(j+"\u2013"+g+e+f+d,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),a0,a0,i,a0,!1,!1,a0,a0,!1,a0,K.OH,a0))}v.push(new E.a9O(r,new B.M(q+n+p,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),B.h(o,C.k,a0,C.b,C.j,0,C.c),!1,a0,a0))}return E.o9c(v,a1,Bm.dI,!0,new A.lSx(a4,a2),y.k)},
lSz(d){var x=0,w=B.ah(y.H),v,u,t
var $async$lSz=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:v=new B.aq(null,y.cd)
x=2
return B.a9(d.biD(new A.lSB(d,v),new A.lSC(d,v),new D.e(d.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lSz)
case 2:u=f
t=d.c
if(t!=null&&u===!0)E.eC9(t,new D.e(d.a.c.b.b).i("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)
return B.af(null,w)}})
return B.ag($async$lSz,w)},
ohY(d){return new A.lSD(d)},
p3L(d){return new A.lSE(d)},
lSP(d){var x=0,w=B.ah(y.H),v,u
var $async$lSP=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=d.c
u.toString
x=2
return B.a9(E.bvJ(new A.lSS(d),u,!0,y.y),$async$lSP)
case 2:v=f
if(d.c!=null&&v===!0){u=d.a.c
u.f=!1
u.fh(F.bl)}return B.af(null,w)}})
return B.ag($async$lSP,w)},
p3M(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="System",f="Standard",e="Fieldwork Studio",d="Weekly target",a0="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a1="Wochenziel",a2=a5.a.c.b,a3=a2.b,a4=new D.e(a3).i("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a3=new D.e(a3).i("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a2.a
w=B.a([],y.P)
for(v=y.D,u=0;u<3;++u){t=M.iT[u]
s=new D.e(a5.a.c.b.b)
w.push(new E.q7(t,[s.i(g,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",g),s.i("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),s.i("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][t.a],v))}a3=E.aPw(w,a3,new A.lSJ(a2),x,y.h)
x=a5.a.c.b.b
w=new D.e(x).i("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
v=a2.d
if(v==null)v=0
s=y.db
x=B.a([new E.q7(0,new D.e(x).i(g,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",g),s)],y.b9)
for(r=[1,1.5,2],u=0;u<3;++u){q=r[u]
p=new D.e(a5.a.c.b.b)
o=p.cR(C.i.a3(q*100))
n=o+"%"
x.push(new E.q7(q,p.i(n,o+"\u066a",n,o+"\xa0%"),s))}x=E.aPw(x,w,new A.lSK(a2),v,y.i)
w=new D.e(a5.a.c.b.b).i("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
v=a2.b
s=B.a([],y.Y)
for(r=y.aq,u=0;u<4;++u){m=F.ic[u]
s.push(new E.q7(m,m.c,r))}w=E.aPw(s,w,new A.lSL(a2),v,y.X)
v=new D.e(a5.a.c.b.b).i("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte")
s=a5.c
s.toString
s=E.bC(s)
if(s==null)s=$.bz()
r=a5.a.c.b.b
p=y.aB
n=y.p
l=B.h(B.a([new A.a2i(a4,h),a3,x,w,E.aPw(B.a([new E.q7(W.xX,new D.e(r).i(f,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",f),p),new E.q7(A6.oj,new D.e(r).i("Comfortable","\u0645\u0631\u064a\u062d\u0629","\u3086\u3063\u305f\u308a","Komfortabel"),p),new E.q7(W.ik,new D.e(r).i("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),p)],y.Q),v,a5.a.d,s.e,y.by)],n),C.k,h,C.b,C.j,12,C.c)
s=a5.a.c
v=new D.e(s.b.b).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
s=B.d(s.bS("maya"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
p=a5.a.c
r=B.d(new D.e(p.b.b).i(e,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",e),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
s=E.CV(!1,h,E.o9e(h,p.bS("maya"),36),h,h,h,h,r,s,h,h)
r=B.d(new D.e(a5.a.c.b.b).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
r=B.a([s,E.CV(!0,h,Bc.Gs,A.p3L(a5),h,!1,h,h,r,h,h)],n)
s=a5.a.c.b.b
p=new D.e(s).i(d,a0,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a1)
w=new D.e(s).i(d,a0,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a1)
x=a2.e
w=E.o9u(55,new A.lSM(a2),new A.lSN(a5),w,(x/60-5)/55)
x=E.hBX(new D.e(s).aP(x),0)
s=new D.e(a5.a.c.b.b).aP(300)
a3=new D.e(a5.a.c.b.b).aP(3600)
a4=a5.c
a4.toString
a4=E.bC(a4)
if(a4==null)a4=$.bz()
k=a5.c
k.toString
k=E.bC(k)
if(k==null)k=$.bz()
j=B.h(B.a([new A.a2i(p,h),E.biB(G.C(B.a([w,G.R(new B.a5(!0,B.h(B.a([x,B.d(s+" \u2013 "+a3,h,h,h,h,h,h,h,h,h,a4.c.x.u(k.a.x),h,h,h,h,h)],n),C.v,h,C.b,C.j,6,C.c),h),1)],n),C.h,h,C.b,C.j,20,h,h),T.b1)],n),C.k,h,C.b,C.j,0,C.c)
k=a5.a.c.b.b
a4=new D.e(k).i("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
k=new D.e(k).i("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio.")
a3=a5.c
a3.toString
a3=E.bC(a3)
if(a3==null)a3=$.bz()
x=a5.c
x.toString
x=E.bC(x)
if(x==null)x=$.bz()
i=B.h(B.a([new A.a2i(a4,h),E.Na(B.d(k,h,h,h,h,h,h,h,h,h,a3.c.d.u(x.a.at),h,h,h,h,h),h,h,!1)],n),C.k,h,C.b,C.j,0,C.c)
return a5.aKj(new D.e(a5.a.c.b.b).i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),new H.a4(new A.lSO(l,new A.Kx(v,r,16,h,h),j,i),h))},
oip(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.y:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===F.ab?"\u060c ":" \xb7 "
return x},
p64(d){return d.aKk(new D.e(d.a.c.b.b).i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),d.lM(new A.m7Q(d)),B.a([E.wI(Aq.Cw,null,d.giy(),null,null,new D.e(d.a.c.b.b).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new H.cm(d.giP(),d.Q)],y.p))},
p4P(d,e,f,g){var x=null,w=new A.lZc(d),v=new A.lZb(w),u=new A.lZd(),t=y.p,s=B.a([u.$2(new A.a2i(e.c,x),new A.a2i(f.c,x))],t),r=d.y
if(g)s.push(new R.fY(B.a([B.fJ(new H.cm(v.$1(e),r),x,x,x),w.$1(f)],t),0,20,x))
else s.push(u.$3$level(B.fJ(new H.cm(v.$1(e),r),x,x,x),w.$1(f),!1))
return B.h(s,C.k,x,C.b,C.j,0,C.c)},
p5d(d,e){var x,w,v=null,u=d.c
u.toString
x=E.bC(u)
if(x==null)x=$.bz()
u=d.c
u.toString
w=B.ay(u,!0)
if(E.bC(u)==null)$.bz()
u=d.c
u.toString
if(E.bC(u)==null)$.bz()
return w.dQ(N.tO(v,v,x.a.grT(),v,v,new A.m_g(x,e),v,v,!0,v,1,!1,new N.co(1,650),v,v,v,1400,y.N))},
p5I(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.as.a[7],i=k.jx("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gjg()
v=B.aN(w).l("aX<1>")
u=B.aM(new B.aX(w,new A.m3c(j),v),v.l("ba.E"))
w=d.c
w.toString
w=E.bC(w)
t=(w==null?$.bz():w).a
w=d.c
w.toString
w=E.bC(w)
s=(w==null?$.bz():w).c
r=B.hX(d.a.c.as.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gS()
q=(w==null?C.y:w).Z(1)
w=new A.m3b(d,j,s,x,t)
v=C.i.F(q,1,1.5)
p=d.a
p=B.d(x?new D.e(p.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).i("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
if(x)o=t.ch.cS()>0.4?t.jj(K.eL):t.ji(K.eG)
else o=t.at
n=y.p
o=G.C(B.a([new E.ur(x,l,8*v,AW.nO),new G.at(1,C.R,new E.Kg(p,o,1,AX.mv),l)],n),C.h,l,C.b,C.j,8,l,l)
v=d.a
if(k)k=w.$1(v.c.a.f.$0())
else{k=v.c.hZ(C.eW)
k=L.i_(new A.m3d(w),d.a.c.a.f.$0(),k,y.k)}w=i==null?l:i.a
v=t.gyb()
if(x)p=t.ch.cS()>0.4?t.jj(K.eL):t.ji(K.eG)
else p=t.at
m=d.c
m.toString
m=N.bW(m)!==O.ac?C.ae:C.hj
p=B.a([N.fu(new A.m3e(x,d,i,s),l,C.dt,m,new H.aB(w,y.cb),l,new B.ki(v,p),y.d1)],n)
if(x)p.push(B.d(d.a.c.bR(i.d)+A.oip(d)+new D.e(d.a.c.b.b).oR(j.a),l,l,l,l,l,l,l,l,l,s.f.u(t.gyb()),l,l,l,l,l))
else{if(r!=null){w=r.a
w=w[1]===F.lw&&w[3]==="maya"}else w=!1
if(w){w=d.a.c
p.push(B.d(new D.e(w.b.b).ln(r,w.bS(r.a[3])),l,l,l,l,l,l,l,l,l,s.f.u(t.ax),l,l,l,l,l))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).i("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.f.u(t.gyb()),l,l,l,l,l))}if(x){w=d.a.c.hZ(F.ec)
p.push(L.i_(new A.m3f(d,s,t),d.a.c.a.f.$0(),w,y.k))}return new H.cm(E.biB(new H.a4(new A.m3g(x,d,q,u,new A.m3h(x,d,q,u),E.Na(B.h(B.a([o,k,B.h(p,C.k,l,C.b,C.j,2,C.c)],n),C.k,l,C.cF,C.j,8,C.c),AV.lv,AI.SE,x)),l),A3.aX),M.ja)},
p4I(d){var x,w,v,u=d.c
u.toString
u=E.bC(u)
if(u==null)u=$.bz()
x=d.c
x.toString
x=E.bC(x)
if(x==null)x=$.bz()
w=$.ds()
v=B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0)
return E.biB(new H.a4(new A.lZ8(d,d.a.c.jl(v),d.a.c.hx(v),new A.lZ9(x.c,u.a,d)),null),A3.aX)},
p4U(d,e){var x,w,v,u,t=null,s=d.c
s.toString
s=E.bC(s)
if(s==null)s=$.bz()
x=d.a.c
w=x.as.a[7]
w=w==null?t:w.b
v=e.a
u=w===v
x=B.a([D.az(e.b,x.b.b),x.bR(e.d)],y.s)
if(u)x.push(new D.e(d.a.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"))
return N.bF(t,!1,new A.lZt(e,s.a,d,u),e.y,t,!0,t,!0,t,t,!1,new H.aB("plan-"+v,y.O),!0,C.r,!1,t,t,t,new A.lZu(d,e),t,O.eo,!1,t,C.d.aD(x,", "),t,t,t,t)},
nmL(d){var x=0,w=B.ah(y.l),v
var $async$nmL=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9($.oDu(),$async$nmL)
case 3:v=new A.bUV(d,null)
x=1
break
case 1:return B.af(v,w)}})
return B.ag($async$nmL,w)},
nJL(d){return AK.Ab(new A.mAU(d),C.ae,null,C.ae,y.H)},
cmU:function cmU(d,e,f){this.c=d
this.d=e
this.a=f},
cmZ:function cmZ(){var _=this
_.e=_.d=$
_.c=_.a=null},
lh2:function lh2(d){this.a=d},
lh3:function lh3(d){this.a=d},
lhk:function lhk(d){this.a=d},
lhl:function lhl(d){this.a=d},
lh8:function lh8(d,e){this.a=d
this.b=e},
lh9:function lh9(d,e,f){this.a=d
this.b=e
this.c=f},
lgW:function lgW(d,e){this.a=d
this.b=e},
lgX:function lgX(d,e,f){this.a=d
this.b=e
this.c=f},
lgT:function lgT(d,e){this.a=d
this.b=e},
lhh:function lhh(d,e,f){this.a=d
this.b=e
this.c=f},
lhe:function lhe(d,e){this.a=d
this.b=e},
li7:function li7(d,e){this.a=d
this.b=e},
li4:function li4(d,e,f){this.a=d
this.b=e
this.c=f},
lhu:function lhu(d){this.a=d},
lhq:function lhq(d,e){this.a=d
this.b=e},
lhr:function lhr(d){this.a=d},
lhs:function lhs(d,e){this.a=d
this.b=e},
lhD:function lhD(d,e){this.a=d
this.b=e},
lhO:function lhO(d,e){this.a=d
this.b=e},
lhZ:function lhZ(d,e){this.a=d
this.b=e},
li_:function li_(d,e){this.a=d
this.b=e},
li0:function li0(d,e){this.a=d
this.b=e},
li1:function li1(d,e){this.a=d
this.b=e},
li2:function li2(d,e){this.a=d
this.b=e},
li3:function li3(d,e){this.a=d
this.b=e},
lht:function lht(d){this.a=d},
c0I:function c0I(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
ipG:function ipG(d,e){this.a=d
this.b=e},
ipF:function ipF(d,e){this.a=d
this.b=e},
ipE:function ipE(d,e,f){this.a=d
this.b=e
this.c=f},
ipB:function ipB(d,e){this.a=d
this.b=e},
ipA:function ipA(d,e){this.a=d
this.b=e},
ipC:function ipC(d){this.a=d},
ipD:function ipD(d,e){this.a=d
this.b=e},
dVo:function dVo(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
aZM:function aZM(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
esf:function esf(){this.d=$
this.c=this.a=null},
mfA:function mfA(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
mfC:function mfC(d,e,f){this.a=d
this.b=e
this.c=f},
mfX:function mfX(d){this.a=d},
mf_:function mf_(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
me6:function me6(d,e){this.a=d
this.b=e},
meh:function meh(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
mem:function mem(d,e){this.a=d
this.b=e},
krZ:function krZ(d){this.a=d},
cmQ:function cmQ(d,e){this.a=d
this.b=e},
lgO:function lgO(d){this.a=d},
lgN:function lgN(d){this.a=d},
lgK:function lgK(d){this.a=d},
lgH:function lgH(d){this.a=d},
lgE:function lgE(d){this.a=d},
lgx:function lgx(d){this.a=d},
lgw:function lgw(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lgq:function lgq(){},
lgp:function lgp(d,e){this.a=d
this.b=e},
lgm:function lgm(d,e){this.a=d
this.b=e},
lgr:function lgr(d){this.a=d},
lfK:function lfK(d){this.a=d},
lfQ:function lfQ(){},
lfD:function lfD(d){this.a=d},
lfN:function lfN(d){this.a=d},
lgf:function lgf(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lg6:function lg6(d){this.a=d},
lg2:function lg2(d){this.a=d},
lg7:function lg7(d){this.a=d},
lg8:function lg8(d,e){this.a=d
this.b=e},
lg1:function lg1(d,e){this.a=d
this.b=e},
le6:function le6(d,e,f){this.a=d
this.b=e
this.c=f},
le5:function le5(d,e){this.a=d
this.b=e},
le8:function le8(d){this.a=d},
le9:function le9(){},
lea:function lea(d,e,f){this.a=d
this.b=e
this.c=f},
leb:function leb(d,e,f){this.a=d
this.b=e
this.c=f},
lec:function lec(d,e,f){this.a=d
this.b=e
this.c=f},
lfV:function lfV(d){this.a=d},
lg0:function lg0(d,e){this.a=d
this.b=e},
lfG:function lfG(d){this.a=d},
lff:function lff(d){this.a=d},
lfg:function lfg(d){this.a=d},
lfe:function lfe(d){this.a=d},
leV:function leV(d){this.a=d},
leQ:function leQ(d){this.a=d},
leW:function leW(d){this.a=d},
leP:function leP(d){this.a=d},
leX:function leX(d){this.a=d},
leO:function leO(d){this.a=d},
leY:function leY(d){this.a=d},
leL:function leL(d){this.a=d},
leZ:function leZ(d){this.a=d},
leA:function leA(d){this.a=d},
lf_:function lf_(d){this.a=d},
lez:function lez(d){this.a=d},
lf0:function lf0(d){this.a=d},
ley:function ley(d){this.a=d},
lfH:function lfH(d){this.a=d},
lfA:function lfA(d,e){this.a=d
this.b=e},
lfu:function lfu(d,e){this.a=d
this.b=e},
lfm:function lfm(d,e){this.a=d
this.b=e},
lfh:function lfh(d,e){this.a=d
this.b=e},
lfz:function lfz(d,e){this.a=d
this.b=e},
lfv:function lfv(d,e){this.a=d
this.b=e},
lfw:function lfw(d,e,f){this.a=d
this.b=e
this.c=f},
lfn:function lfn(d){this.a=d},
c8u:function c8u(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
js4:function js4(d){this.a=d},
js2:function js2(d,e,f){this.a=d
this.b=e
this.c=f},
js5:function js5(d){this.a=d},
js3:function js3(d,e){this.a=d
this.b=e},
mrX:function mrX(d){this.a=d},
emM:function emM(d,e,f,g,h,i,j,k,l,m,n,o){var _=this
_.RG=d
_.E9$=e
_.GI$=f
_.a=g
_.b=h
_.c=i
_.d=j
_.e=k
_.f=l
_.r=0
_.w=""
_.x=null
_.y=m
_.z=n
_.as=_.Q=null
_.id$=0
_.k1$=o
_.k3$=_.k2$=0},
ll4:function ll4(){},
emB:function emB(d,e,f,g,h,i,j){var _=this
_.Q=d
_.f=e
_.a=f
_.b=g
_.c=h
_.d=i
_.e=j},
lSW:function lSW(d){this.a=d},
lSX:function lSX(d,e,f){this.a=d
this.b=e
this.c=f},
lSY:function lSY(d){this.a=d},
lSV:function lSV(d,e){this.a=d
this.b=e},
lSU:function lSU(d,e){this.a=d
this.b=e},
lST:function lST(d){this.a=d},
lSy:function lSy(d,e,f){this.a=d
this.b=e
this.c=f},
lSx:function lSx(d,e){this.a=d
this.b=e},
lSw:function lSw(d){this.a=d},
lSD:function lSD(d){this.a=d},
lSC:function lSC(d,e){this.a=d
this.b=e},
lSB:function lSB(d,e){this.a=d
this.b=e},
lSA:function lSA(d,e){this.a=d
this.b=e},
lSE:function lSE(d){this.a=d},
lSS:function lSS(d){this.a=d},
lSQ:function lSQ(d){this.a=d},
lSR:function lSR(d){this.a=d},
lSJ:function lSJ(d){this.a=d},
lSI:function lSI(d,e){this.a=d
this.b=e},
lSK:function lSK(d){this.a=d},
lSH:function lSH(d,e){this.a=d
this.b=e},
lSL:function lSL(d){this.a=d},
lSG:function lSG(d,e){this.a=d
this.b=e},
lSN:function lSN(d){this.a=d},
lSM:function lSM(d){this.a=d},
lSF:function lSF(d,e){this.a=d
this.b=e},
lSO:function lSO(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aZs:function aZs(d,e){this.c=d
this.a=e},
cnM:function cnM(){this.d=$
this.c=this.a=null},
lTw:function lTw(d){this.a=d},
lTl:function lTl(d){this.a=d},
lTe:function lTe(d,e){this.a=d
this.b=e},
lTm:function lTm(d){this.a=d},
lTd:function lTd(d,e){this.a=d
this.b=e},
lTn:function lTn(d){this.a=d},
lTc:function lTc(d,e){this.a=d
this.b=e},
dtO:function dtO(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
iCz:function iCz(){},
iCA:function iCA(){},
iCy:function iCy(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iCv:function iCv(d,e){this.a=d
this.b=e},
iCw:function iCw(d,e){this.a=d
this.b=e},
iCx:function iCx(d,e){this.a=d
this.b=e},
m7Q:function m7Q(d){this.a=d},
m7_:function m7_(d){this.a=d},
m5d:function m5d(d){this.a=d},
m5c:function m5c(d){this.a=d},
m5e:function m5e(){},
m5B:function m5B(d){this.a=d},
m5M:function m5M(d){this.a=d},
m5X:function m5X(d,e){this.a=d
this.b=e},
m67:function m67(d){this.a=d},
m7t:function m7t(){},
lZc:function lZc(d){this.a=d},
lZb:function lZb(d){this.a=d},
lZd:function lZd(){},
m_g:function m_g(d,e){this.a=d
this.b=e},
m3c:function m3c(d){this.a=d},
m3h:function m3h(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m3o:function m3o(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m3i:function m3i(d){this.a=d},
m3n:function m3n(d){this.a=d},
m3k:function m3k(d){this.a=d},
m3j:function m3j(d){this.a=d},
m3l:function m3l(d){this.a=d},
m3m:function m3m(){},
m3b:function m3b(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m3d:function m3d(d){this.a=d},
m3e:function m3e(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m3f:function m3f(d,e,f){this.a=d
this.b=e
this.c=f},
m3g:function m3g(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lZ9:function lZ9(d,e,f){this.a=d
this.b=e
this.c=f},
lZ8:function lZ8(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lZu:function lZu(d,e){this.a=d
this.b=e},
lZt:function lZt(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
et7:function et7(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
mi8:function mi8(){},
bui:function bui(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=$
_.w=!1
_.x=f
_.y=g
_.z=h
_.Q=i
_.c=_.a=null},
mnW:function mnW(){},
mmI:function mmI(d,e,f){this.a=d
this.b=e
this.c=f},
mmH:function mmH(d,e){this.a=d
this.b=e},
mmJ:function mmJ(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mmF:function mmF(d,e){this.a=d
this.b=e},
mmG:function mmG(d){this.a=d},
mnB:function mnB(d){this.a=d},
mmK:function mmK(d){this.a=d},
mmL:function mmL(d){this.a=d},
mmM:function mmM(d){this.a=d},
moy:function moy(d){this.a=d},
mod:function mod(d,e){this.a=d
this.b=e},
moe:function moe(d){this.a=d},
mmc:function mmc(d){this.a=d},
mkX:function mkX(d){this.a=d},
ml9:function ml9(d){this.a=d},
mkY:function mkY(d){this.a=d},
mkZ:function mkZ(d){this.a=d},
mlk:function mlk(d){this.a=d},
a2i:function a2i(d,e){this.c=d
this.a=e},
iwG:function iwG(d){this.a=d},
Kx:function Kx(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
bUV:function bUV(d,e){this.c=d
this.a=e},
ehx:function ehx(d){var _=this
_.d=$
_.e=!1
_.f=d
_.c=_.a=null},
l0F:function l0F(d){this.a=d},
l0G:function l0G(d,e){this.a=d
this.b=e},
l0E:function l0E(d,e){this.a=d
this.b=e},
l0D:function l0D(d,e,f){this.a=d
this.b=e
this.c=f},
l0H:function l0H(d,e){this.a=d
this.b=e},
l0B:function l0B(d){this.a=d},
l0C:function l0C(d){this.a=d},
l0A:function l0A(d,e){this.a=d
this.b=e},
l0z:function l0z(d){this.a=d},
l0y:function l0y(d){this.a=d},
mAU:function mAU(d){this.a=d},
cq_:function cq_(d,e,f){this.c=d
this.d=e
this.a=f},
eip:function eip(){},
l3q:function l3q(d){this.a=d},
ehy:function ehy(d){this.a=d},
cun:function cun(){},
d5s(d,e,f,g,h){return new E.W1(d,h,e,g,f,null)},
d4V:function d4V(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h},
o9R(d,e,f,g){return new A.d5J(d,g,e,f,null)},
d5J:function d5J(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.f=f
_.x=g
_.a=h},
hD3:function hD3(d,e,f){this.a=d
this.b=e
this.c=f},
nFa(d,e,f,g,h,i){return new E.a1M(g,h,i,d,e,null,f,null)}},I,E,K,AM,Ab,AN,AO,AP,L,M,AQ,AR,Ac,AS,AT,Ad,F,A3,AU,Ae,A4,P,Af,R,AV,AW,AX,Ag,Ah,AY,AZ,N,S,Q,B_,Ai,B0,B1,Aj,Ak,B2,Al,O,B3,B4,B5,B6,B7,Am,An,Ao,B8,B9,A5,Ba,Bb,Y,Bc,Z,Bd,Be,G,T,Ap,Bf,Aq,Ar,Bg,Bh,Bi,Bj,Bk,A6,Bl,A7,Bm,Bn,Bo
J=c[1]
B=c[0]
C=c[2]
As=c[969]
At=c[722]
Au=c[973]
W=c[915]
H=c[354]
X=c[301]
A_=c[371]
Av=c[137]
Aw=c[887]
U=c[753]
A8=c[859]
Ax=c[987]
Ay=c[389]
Az=c[979]
AA=c[364]
A0=c[995]
AB=c[902]
AC=c[565]
V=c[353]
AD=c[191]
AE=c[1003]
AF=c[133]
AG=c[1002]
A9=c[725]
A1=c[985]
AH=c[941]
AI=c[1033]
A2=c[400]
Aa=c[1043]
AJ=c[1022]
AK=c[341]
AL=c[1087]
D=c[237]
A=a.updateHolder(c[55],A)
I=c[1088]
E=c[84]
K=c[886]
AM=c[415]
Ab=c[1020]
AN=c[186]
AO=c[334]
AP=c[387]
L=c[233]
M=c[899]
AQ=c[275]
AR=c[248]
Ac=c[377]
AS=c[372]
AT=c[218]
Ad=c[315]
F=c[896]
A3=c[490]
AU=c[304]
Ae=c[337]
A4=c[437]
P=c[217]
Af=c[906]
R=c[209]
AV=c[937]
AW=c[934]
AX=c[935]
Ag=c[936]
Ah=c[918]
AY=c[949]
AZ=c[621]
N=c[330]
S=c[314]
Q=c[365]
B_=c[909]
Ai=c[967]
B0=c[961]
B1=c[422]
Aj=c[305]
Ak=c[254]
B2=c[917]
Al=c[522]
O=c[357]
B3=c[439]
B4=c[342]
B5=c[224]
B6=c[484]
B7=c[318]
Am=c[900]
An=c[901]
Ao=c[313]
B8=c[643]
B9=c[219]
A5=c[223]
Ba=c[269]
Bb=c[230]
Y=c[560]
Bc=c[932]
Z=c[202]
Bd=c[321]
Be=c[919]
G=c[351]
T=c[369]
Ap=c[946]
Bf=c[938]
Aq=c[939]
Ar=c[474]
Bg=c[574]
Bh=c[948]
Bi=c[155]
Bj=c[732]
Bk=c[944]
A6=c[952]
Bl=c[132]
A7=c[959]
Bm=c[586]
Bn=c[976]
Bo=c[176]
A.cmU.prototype={
p(){return new A.cmZ()}}
A.cmZ.prototype={
geo(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.az(x.ax.c.b,w)
v=this.d=new G.cA(new B.dH(w,C.cM,C.bH),$.a6())}return v},
gj1(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.az(x.ax.c.c,w)
v=this.e=new G.cA(new B.dH(w,C.cM,C.bH),$.a6())}return v},
m(){var x=this.geo(),w=$.a6()
x.k1$=w
x.id$=0
x=this.gj1()
x.k1$=w
x.id$=0
this.R()},
coR(){var x=this,w=null,v=x.a
if(v.c.a.c.oM(v.d).length===0)return E.bWm(w,Az.xx,w,w,B.d(new D.e(x.a.c.a.c.b.b).i("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new L.rd(v.c.a.c,v.d,new A.lh2(x),new A.lh3(x),M.lO,w)},
b8E(){return new B5.rk(new A.lhk(this),new A.lhl(this),null)},
ci(){var x=0,w=B.ah(y.H),v=this
var $async$ci=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.a.c.bO(),$async$ci)
case 2:if(e&&v.c!=null)v.a.c.a.c.cY(null)
return B.af(null,w)}})
return B.ag($async$ci,w)},
di(d){return this.cS0(d)},
kC(){return this.di(null)},
cS0(d){var x=0,w=B.ah(y.H),v,u=this,t
var $async$di=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9(u.a.c.bO(),$async$di)
case 3:if(!f||u.c==null){x=1
break}t=u.a
if(d==null)t.c.a.c.cY(null)
else{t=t.c.a.c
t.c.d=B.bZ([d],y.N)
t.cY(null)}case 1:return B.af(v,w)}})
return B.ag($async$di,w)},
coS(d,e){var x,w,v,u,t,s=this,r=null,q=B.a([],y.p),p=d.r
if(p==null){p=s.c
p.toString
p=E.bC(p)
p=E.AC((p==null?$.bz():p).a)
x=s.c
x.toString
x=E.bC(x)
p=p.l6((x==null?$.bz():x).as.a.e)
x=s.c
x.toString
x=E.bC(x)
x=B.b0((x==null?$.bz():x).as.a.e-4+1)
w=s.c
w.toString
w=E.bC(w)
if(w==null)w=$.bz()
v=d.c
u=D.m3(v.a[0])===F.dX?Am.eO:An.f8
t=s.c
t.toString
t=E.bC(t)
q.push(new B7.kK(1.3333333333333333,E.kU(new B.n(B3.eC,new B.fm(x,r,C.ar,new B.aC(w.a.ch,!0,B.O(B.aS(u,r,r,(t==null?$.bz():t).a.x,r,r,r,r,r,r,r,20,r,r),r,r),r),r),r),p),r))
p=v}else{x=d.c
q.push(E.o9v(1.3333333333333333,p,D.az(x,s.a.c.a.c.b.b)))
p=x}x=d.w
w=x<1
if(w)q.push(K.b3N)
v=s.a.c.a.c.b.b
p=B.d(D.az(p,v),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
if(w)x=new D.e(v).pC(x)
else{x=new D.e(v).jS(d.d)
v=s.a.c.a.c
u=v.b.b===F.ab?"\u060c ":" \xb7 "
v=x+u+v.bS(d.e)
x=v}x=B.d(x,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
v=w?E.wI(AB.nb,r,new A.lh8(s,d),r,r,new D.e(s.a.c.a.c.b.b).i("Cancel upload","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0641\u0639","\u30a2\u30c3\u30d7\u30ed\u30fc\u30c9\u3092\u4e2d\u6b62","Hochladen abbrechen")):r
w=w?r:new A.lh9(s,e,d)
return E.CV(!1,r,new B.a5(!0,new B.u(48,r,new B.ac(C.H,r,C.a_,C.m,q,r),r),r),w,r,r,r,x,p,v,r)},
coQ(d,e){var x,w,v,u,t,s=this,r=s.a.c.a.c.p_(d.a),q=B.a([],y.J)
for(x=r.length,w=0;w<r.length;r.length===x||(0,B.F)(r),++w){v=r[w]
if(!(v.w<1))q.push(v)}x=y.p
u=B.a([new L.qw(new A.lgW(s,d),new A.lgX(s,e,d),null)],x)
if(r.length!==0){x=B.a([],x)
for(t=r.length,w=0;w<r.length;r.length===t||(0,B.F)(r),++w)x.push(s.coS(r[w],q))
u.push(E.hBj(x,16,null))}return B.h(u,C.k,null,C.b,C.j,16,C.c)},
coV(d,e){var x=this.c
x.toString
return E.bvJ(new A.lhh(this,d,e),x,!1,y.H)},
coU(d){var x,w,v=this,u=v.a.c.a.c.jW(d.a)
if(u==null||v.c==null)return
x=v.a.c.gej()
w=v.c
w.toString
x=$.aF.CW$.x.v(0,x.c)
if(x==null)x=w
w=v.a.c.a.c.b.b
E.eC9(x,new D.e(w).pl(D.az(d.c,w)),new D.e(v.a.c.a.c.b.b).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.lhe(v,u))},
h(d){return new B.bf(new A.li7(this,d),null,this.a.c.a.c,null)}}
A.c0I.prototype={
h(d){var x=this,w=null,v=x.d,u=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),t=x.c,s=x.e,r=B.d(t.fQ(s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return E.CV(!1,w,w,new A.ipG(x,d),v+", "+t.fQ(s),w,w,w,u,w,r)}}
A.dVo.prototype={
h(d){var x,w,v,u=null,t=this.c,s=t.i("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),r=B.a([],y.j)
for(x=y.cy,w=0;w<3;++w){v=F.iV[w]
r.push(new E.Kj(v,new B.M([t.i("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),t.i("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),t.i("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][v.a],u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x))}return E.nF9(!0,this.e,r,s,this.d,y.aw)}}
A.aZM.prototype={
p(){return new A.esf()},
k0(d){return this.f.$1(d)}}
A.esf.prototype={
gdZ(){var x=this.d
return x===$?this.d=Ao.mP(this.a.e):x},
m(){var x=this.gdZ(),w=x.c
w.k1$=$.a6()
w.id$=0
x.cL()
this.R()},
b8D(d){var x,w,v,u,t,s=null,r=this.c
r.toString
x=E.bC(r)
if(x==null)x=$.bz()
r=this.a.c.b.b
w=d.c
v=D.az(w,r)
w=D.m3(w.a[0])===F.dX?Am.eO:An.f8
u=this.c
u.toString
u=E.bC(u)
w=B.aS(w,s,s,(u==null?$.bz():u).a.x,s,s,s,s,s,s,s,40,s,s)
u=L.v8(d)
t=r===F.ab?"\u060c ":" \xb7 "
return B.J(s,s,s,new B9.rO(d,B.O(B.h(B.a([w,B.d(u+t+new D.e(r).i("No preview","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0639\u0627\u064a\u0646\u0629","\u30d7\u30ec\u30d3\u30e5\u30fc\u306a\u3057","Keine Vorschau"),s,s,s,s,s,s,s,s,s,x.c.x.u(x.a.x),s,s,s,s,s)],y.p),C.h,s,C.b,C.f,8,C.c),s,s),A4.i4,s),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,d.r!=null,s,s,s,s,s,v,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)},
h(d){var x,w,v,u=this,t=u.a,s=t.c,r=s.b.b,q=t.d
t=y.w
x=B.X(d,C.a2,t).w.a.a<600
w=x?A5.n8(d,360,96,720):Math.max(A5.n8(d,360,96,720),Math.min(480,B.X(d,C.a2,t).w.a.a-96))
v=E.bC(d)
if(v==null)v=$.bz()
t=u.gdZ()
return new P.tU(t,u.a.d.length,new B.bf(new A.mfA(u,q,x,new D.e(r),w,v,s,d),null,t,null),null)}}
A.cmQ.prototype={
a9(){return"_TaskAction."+this.b}}
A.c8u.prototype={
h(d){return new H.a4(new A.js4(this),null)}}
A.emM.prototype={
gmg(){return this.RG}}
A.emB.prototype={
gda(){return L.acB(new D.e(this.Q.b.b),this.a)}}
A.aZs.prototype={
p(){return new A.cnM()}}
A.cnM.prototype={
gc9(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.at
w=$.ds()
v=L.uH(x.j(0,B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0))?w:u.a.c.at)
u.d!==$&&B.aL()
u.d=v
t=v}return t},
m(){var x=this.gc9()
x.k1$=$.a6()
x.id$=0
this.R()},
h(d){return new B.bf(new A.lTw(this),null,this.gc9(),null)}}
A.dtO.prototype={
h(d){var x,w=E.bC(d)
if(w==null)w=$.bz()
x=w.a
x=x.ch.cS()>0.4?x.jj(K.eL):x.ji(K.eG)
return AU.im(E.Na(new H.a4(new A.iCy(this,w.c.x.u(x),C.q.cu(C.d.aO(this.e,480,new A.iCz())+479,480)*480,new A.iCA()),null),null,Bg.FG,!0),1.3,0)}}
A.et7.prototype={
h(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=E.bC(a5)
if(a4==null)a4=$.bz()
x=$.ds()
w=B.V(B.ar(x),B.au(x),B.aG(x)+(1-B.b9(x)),0,0,0,0)
x=this.d
v=C.q.cu(C.d.aO(x,480,new A.mi8())+479,480)*480
u=this.c
t=u.aP(v)
s=a4.c.x
r=a4.a
q=r.ch
p=y.p
t=G.C(B.a([B.d(t,a3,a3,a3,a3,a3,a3,a3,a3,a3,s.u(q.cS()>0.4?r.jj(K.eL):r.ji(K.eG)),a3,a3,a3,a3,a3),G.R(new B.aC(r.gyb().C(0.3),!0,Al.mr,a3),1)],p),C.cw,a3,C.b,C.j,6,a3,a3)
o=B.a([],p)
for(x=H.a0(x,0,y.q),n=J.Q(x.a),x=x.b,m=new H.a1(n,x),l=y.O,k=this.e,j=r.p4,i=u.a===F.ab,h=j==null;m.B();){g=m.c
g=g>=0?new B.v(x+g,n.gG()):B.N(B.a_())
f=g.a
e=g.b
g=B.V(B.ar(w),B.au(w),B.aG(w)+f,0,0,0,0)
g=u.gcv()[B.b9(g)-1]
d=u.aP(e)
a0=""+f
a1="today-day-slot-"+a0
if(e===0){if(h)a2=q.cS()>0.4?r.jj(K.oC):r.ji(Aw.nX)
else a2=j
a1=new B.u(16,2,new B.aC(a2.C(0.7),!0,a3,a3),new H.aB(a1,l))}else a1=new E.bWa(e/v,12,1,C.w,16,a3,new H.aB(a1,l))
if(k){a2=B.V(B.ar(w),B.au(w),B.aG(w)+f,0,0,0,0)
a2=(i?F.ch[B.b9(a2)-1]:u.gcv()[B.b9(a2)-1])[0]}else{a2=B.V(B.ar(w),B.au(w),B.aG(w)+f,0,0,0,0)
a2=i?F.ch[B.b9(a2)-1]:u.gcv()[B.b9(a2)-1]}a0=B.h(B.a([new G.bt(1,C.aa,new B.a7(Ay.bf,a3,a3,a1,a3),a3),new B.M(a2,a3,s.u(q.cS()>0.4?r.jj(K.eL):r.ji(K.eG)),a3,a3,a3,a3,a3,a3,a3,1,a3,a3,a3,a3,a3,new H.aB("today-day-label-"+a0,l))],p),C.h,a3,C.b,C.j,4,C.c)
o.push(new G.bt(1,C.aa,new B.dl(new B.fP(a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,g+", "+d,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.o,a3,a3,a3,a3),!1,!1,a3,!0,!1,a0,a3),a3))}return E.Na(B.h(B.a([t,G.R(G.C(o,C.k,a3,C.b,C.j,0,a3,a3),1)],p),C.k,a3,C.b,C.j,0,C.c),M.jb,AL.ayn,!0)}}
A.bui.prototype={
gej(){var x=this.d
return x===$?this.d=AN.Ae(new A.mnW()):x},
grK(){var x,w=this,v=w.r
if(v===$){x=A.p01(w.a.c)
w.r!==$&&B.aL()
w.r=x
v=x}return v},
m(){var x=this.e
x.k1$=$.a6()
x.id$=0
this.grK().m()
this.R()},
biD(d,e,f,g){var x,w=this.c
w.toString
w=B.X(w,C.a2,y.w).w
x=this.c
if(w.a.a<600){x.toString
w=E.nN3(new A.mmI(e,d,g),x,f,g)}else{x.toString
w=E.bvJ(new A.mmJ(this,d,f,e,g),x,!1,g)}return w},
PR(d){var x=B.b1()===C.bZ||B.b1()===C.b3,w=this.c
w.toString
return AQ.iI(w,new B.cI(d,!x,!1,!1,x,C.aP),!1)},
bO(){var x=0,w=B.ah(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$bO=B.ai(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.ax
if((p==null?null:p.ghW())!==!0){v=!0
x=1
break}if(r.w){v=!1
x=1
break}r.w=!0
u=3
p=r.c
p.toString
x=6
return B.a9(E.bvJ(new A.mnB(r),p,!0,y.y),$async$bO)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jE()
v=p
s=[1]
x=4
break
s.push(5)
x=4
break
case 3:s=[2]
case 4:u=2
r.w=!1
x=s.pop()
break
case 5:case 1:return B.af(v,w)
case 2:return B.ae(t.at(-1),w)}})
return B.ag($async$bO,w)},
bq(d){return this.bpg(d)},
bpg(d){var x=0,w=B.ah(y.H),v,u=this,t
var $async$bq=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9(u.bO(),$async$bq)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.ax!=null?4:5
break
case 4:t.cY(null)
x=6
return B.a9($.aF.gpW(),$async$bq)
case 6:case 5:if(u.c!=null)u.a.c.fh(d)
case 1:return B.af(v,w)}})
return B.ag($async$bq,w)},
d3(d){return this.cNz(d)},
cNz(d){var x=0,w=B.ah(y.H),v=this,u,t
var $async$d3=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=v.a.c.ax
u=u==null?null:u.c.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.a9(v.bO(),$async$d3)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.cY(d)
return B.af(null,w)}})
return B.ag($async$d3,w)},
ht(){var x,w=this,v=w.a.c
if(v.f){v=v.ax
v=(v==null?null:v.ghW())===!0&&w.a.c.jE()}else v=!1
if(v){AT.wV()
v=w.gej()
x=w.c
x.toString
v=$.aF.CW$.x.v(0,v.c)
if(v==null)v=x
E.eC9(v,new D.e(w.a.c.b.b).i("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
ek(){var x=0,w=B.ah(y.H),v=this,u
var $async$ek=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.bq(F.bl),$async$ek)
case 2:if(v.c!=null&&v.a.c.r===F.bl){u=v.a.c
u.fh(F.bl)
u.cy=0
u.V()}return B.af(null,w)}})
return B.ag($async$ek,w)},
ii(){var x=0,w=B.ah(y.H),v,u=this,t,s
var $async$ii=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:s=u.a.c
if(!s.f||u.w||s.cy!=null){x=1
break}s=u.c
s.toString
x=3
return B.a9(E.bvJ(new A.moy(u),s,!1,y.ch),$async$ii)
case 3:t=e
if(u.c!=null)if(t!=null)t.b.$0()
case 1:return B.af(v,w)}})
return B.ag($async$ii,w)},
giP(){var x=this.a.c.b.b,w=new D.e(x).i("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
x=x===F.ab?"\u060c ":" \xb7 "
return E.wI(Ar.km,null,this.glf(),null,null,w+x+this.PR(C.fl))},
lM(d){var x,w,v=null,u=this.a.c
switch(u.Q.a){case 1:u=d.$0()
break
case 2:u=u.b.b
x=B.d(new D.e(u).i("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=B.d(new D.e(u).i("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=this.c
w.toString
w=B.d(N.T(w).gi2(),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=new A.d4V(x,u,this.a.c.ge0(),w,v)
u=w
break
case 0:u=B.J(v,v,v,I.f3B,!0,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,new D.e(u.b.b).i("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen"),v,v,!0,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)
break
default:u=v}return u},
h(d){return new B.bf(new A.mmc(this),null,this.a.c,null)},
aKk(d,e,f){var x,w=null,v=B.d(d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
v=E.d4G(f==null?B.a([this.giP()],y.p):f,!1,w,v)
x=this.c
x.toString
x=B.X(x,C.a2,y.w).w.a.a
if(x>=1024)x=32
else x=x>=600?24:12
return A.d5s(new B.a7(C.M,w,1,new B.r(new B.B(0,1200,0,1/0),new B.n(new B.K(x,24,x,24),e,w),w),w),w,!0,!0,v)},
aKj(d,e){return this.aKk(d,e,null)}}
A.a2i.prototype={
h(d){return new H.a4(new A.iwG(this),null)}}
A.Kx.prototype={
h(d){var x=this,w=y.p,v=B.a([new A.a2i(x.c,null)],w),u=x.f
if(u!=null)C.d.D(v,B.a([u,AS.aq],w))
v.push(E.hBj(x.d,x.e,null))
return B.h(v,C.k,null,C.b,C.j,0,C.c)}}
A.bUV.prototype={
p(){return new A.ehx(new B.aq(null,y.t))}}
A.ehx.prototype={
gfC(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pf()
w=L.v_(x,v.a.c,$.oCH())
w.dt()
v.d!==$&&B.aL()
v.d=w
u=w}return u},
m(){this.gfC().m()
this.R()},
h(d){return new B.bf(new A.l0F(this),null,this.gfC().b,null)}}
A.cq_.prototype={
p(){var x=null,w=y.cl
return new A.bui(new G.cA(T.bx,$.a6()),new B.aq(x,y.bs),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w))}}
A.eip.prototype={
mw(d){return C.d.cg(M.hU,new A.l3q(d))},
i7(d){return this.cKW(d)},
cKW(d){var x=0,w=B.ah(y.cr),v
var $async$i7=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:v=d.gff()==="en"?K.aky:new A.ehy(new D.e(Bl.bUI(d.gff())))
x=1
break
case 1:return B.af(v,w)}})
return B.ag($async$i7,w)},
mn(d){return!1}}
A.ehy.prototype={
a4f(d){return this.a.mm(d)},
gEq(){return this.a.i("Pages","\u0627\u0644\u0635\u0641\u062d\u0627\u062a","\u30da\u30fc\u30b8","Seiten")},
gaGO(){return this.a.i("Previous file","\u0627\u0644\u0645\u0644\u0641 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u30d5\u30a1\u30a4\u30eb","Vorherige Datei")},
gaFJ(){return this.a.i("Next file","\u0627\u0644\u0645\u0644\u0641 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u30d5\u30a1\u30a4\u30eb","N\xe4chste Datei")}}
A.cun.prototype={
m(){this.RG.a4(this.gFG())
this.cL()}}
A.d4V.prototype={
h(d){var x,w=this,v=null,u=E.bC(d)
if(u==null)u=$.bz()
x=B.a([E.o9F(w.r,w.e,w.f,w.d)],y.p)
return E.nn(d,B.O(new B.r(AM.jD,new B.n(Ac.d2,B.h(x,C.k,v,C.b,C.f,0,C.c),v),v),v,v),u.at.bN,v)}}
A.d5J.prototype={
h(d){var x=E.bC(d)
if(x==null)x=$.bz()
return E.nn(d,this.bGW(d),x.at.U,null)},
bGW(d){var x=null,w=E.bC(d)
if(w==null)w=$.bz()
return N.bF(x,!1,new A.hD3(this,w.a,w),x,x,!0,x,!1,x,x,!1,x,!0,C.r,!1,x,x,x,this.f,x,O.ad,!1,x,this.e,x,x,x,x)}}
var z=a.updateTypes(["~(f5)","AD(c)","y(by)","b4<~>()","fj(c)","ew(c)","~()","b(Kx)","a4()","l(by)","biw(c,~(),y)","~(W6)","AD(c,b?)","c3(c,b,hs)","a4(c,b?)","kq<l>(c,B)","a1K<~>(b(c))","W1(c)","~(fN)","b4<~>(ep)","biy(c,U<x>)","AD(c,~(~()))","aPu(c,+comment,opensDay,position(+at,id,person,status,task,text(aZ,l,l,e7?,l,+(l,l,l,l)),y,jg))","ew(c,b?)","~(e0)","~(e2)","~(W<dA>)","~(U<dA>)","~(~(f5))","ew(c,B)","b4<~>([l?])","~(er)","aZs(c)","bb(c,cA,~()?)","~(eY)","~(ef)","bm(c,W<Z>,b?)","Kx(c,ib<aZ>)","ko<a8?>(c,b?)","CW(c,jN)","~(c0)","R_(c,ei)","Et(c,c0,W<Z>)","Kh(c,W<Z>,b?)","b4<~>(by)","aZM(c)","a9V(b)","biv(c,y)","~(I2)","Iw(c,dZ,hY)","biA(c,hT)","aPq(c,b?)","~(rz)","wJ(dF)","hE(c,b?)","b(c,by)"])
A.lh2.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c.c
v.toString
v=E.bC(v)
if(v==null)v=$.bz()
w=w.a.c.c
w.toString
w=E.bC(w)
if(w==null)w=$.bz()
return B.d(e,x,x,x,x,x,x,x,x,x,v.c.x.u(w.a.x),C.a1,x,x,x,x)},
$S:62}
A.lh3.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.az(t[5],u)
x=t[2]
v=v.bS(x)
w=t[0]
return E.d5e(null,x==="maya",e.c,v,t[3],u,w)},
$S:z+22}
A.lhk.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mh(x.d,d)},
$S:1}
A.lhl.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return G.C(B.a([G.R(E.R0(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).i(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,x,x,new D.e(t).i(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,U.pP,x),1),E.wI(AH.qq,x,f,x,x,new D.e(t).i("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cw,x,C.b,C.j,10,x,x)},
$S:z+33}
A.lh8.prototype={
$0(){return this.a.a.c.a.c.jW(this.b.a)},
$S:0}
A.lh9.prototype={
$0(){var x=this.b
return this.a.coV(x,C.d.dU(x,this.c))},
$S:0}
A.lgW.prototype={
$1(d){return this.a.a.c.a.c.mf(this.b.a,d)},
$S:97}
A.lgX.prototype={
$2(d,e){var x=this.a,w=x.a.c.a.c.b.b,v=new D.e(w).i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),u=!this.b?new D.e(w).i("Drop files here, or add them from your device.","\u0623\u0641\u0644\u062a \u0627\u0644\u0645\u0644\u0641\u0627\u062a \u0647\u0646\u0627 \u0623\u0648 \u0623\u0636\u0641\u0647\u0627 \u0645\u0646 \u062c\u0647\u0627\u0632\u0643.","\u3053\u3053\u306b\u30d5\u30a1\u30a4\u30eb\u3092\u30c9\u30ed\u30c3\u30d7\u3059\u308b\u304b\u3001\u30c7\u30d0\u30a4\u30b9\u304b\u3089\u8ffd\u52a0\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Dateien hier ablegen oder vom Ger\xe4t hinzuf\xfcgen."):new D.e(w).i("Proofs and photos from the site.","\u0646\u0645\u0627\u0630\u062c \u0648\u0635\u0648\u0631 \u0645\u0646 \u0627\u0644\u0645\u0648\u0642\u0639.","\u6821\u6b63\u5237\u308a\u3084\u73fe\u5730\u306e\u5199\u771f\u306a\u3069\u3002","Korrekturen und Fotos vom Ort.")
return E.o9q(new D.e(w).i("Add files","\u0625\u0636\u0627\u0641\u0629 \u0645\u0644\u0641\u0627\u062a","\u30d5\u30a1\u30a4\u30eb\u3092\u8ffd\u52a0","Dateien hinzuf\xfcgen"),e,K.dYH,u,v,new A.lgT(x,this.c),null)},
$S:z+47}
A.lgT.prototype={
$0(){return this.a.a.c.a.c.nC(this.b.a)},
$S:0}
A.lhh.prototype={
$1(d){var x=this.a
return new A.aZM(x.a.c.a.c,this.b,this.c,x.gcoT(),null)},
$S:z+45}
A.lhe.prototype={
$0(){var x=this.a.a.c.a.c,w=x.a
w.ps(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.li7.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.ax
if(v==null||v.c.a!==w.d)return C.ai
return new B.bf(new A.li4(x,v,this.b),null,v,null)},
$S:11}
A.li4.prototype={
$2(b6,b7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null,d="Comments",a0="\u0627\u0644\u062a\u0639\u0644\u064a\u0642\u0627\u062a",a1="Kommentare",a2="Estimate (minutes)",a3="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a4="\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a5="Sch\xe4tzung (Minuten)",a6=this.a,a7=this.b,a8=a6.a.c.a.c.pB(a7.c.a),a9=a7.b,b0=!a9,b1=b0&&a6.a.c.a.c.x===F.h0,b2=B.X(this.c,C.a2,y.w).w.a.a>=600,b3=a7.c,b4=a7.d?a7.ju(new D.e(a6.a.c.a.c.b.b)):C.dH,b5=a6.a
if(a9){a9=b5.c
x=new D.e(a9.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe")
w=x
x=a9
a9=w}else{a9=b5.c
x=new D.e(a9.a.c.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
w=x
x=a9
a9=w}a9=B.d(a9,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
b5.toString
a9=E.d4G(C.ay,!1,E.wI(A0.Cx,e,a6.giC(),e,e,new D.e(x.a.c.b.b).i("Back","\u0631\u062c\u0648\u0639","\u623b\u308b","Zur\xfcck")),a9)
if(b1)b5=b2?e:a6.b8E()
else{b5=x.PR(C.cV)
x=B.d(new D.e(a6.a.c.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
b5=E.o9P(E.N8(x,!1,A1.pu,e,a7.ghW()?a6.a.c.gir():e),b5)}x=y.p
v=B.a([],x)
if(b0&&b2){u=a6.a.c.a.c
t=a7.a
v.push(new E.bVN(B.a([new E.VX(B.d(new D.e(u.b.b).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),a6.gkB()),new E.VX(B.d(u.bR(t.d),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),new A.lhq(a6,a7)),new E.VX(B.d(D.az(t.b,a6.a.c.a.c.b.b),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),e)],y.z),e))}if(b0){u=a6.a.c.a.c
t=u.x
u=u.b.b
s=B.d(new D.e(u).i("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
if(a8===0)u=B.d(new D.e(u).i(d,a0,"\u30b3\u30e1\u30f3\u30c8",a1),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
else{r=B.b6(e,e,e,e,e,e,e,e,e,e,new D.e(u).i(d,a0,"\u30b3\u30e1\u30f3\u30c8",a1))
u=new D.e(u)
q=u.i(", ","\u060c ","\u3001",", ")
u=u.q7(a8)
u=B.h3(B.b6(B.a([r,Bi.Sj(new B.n(Bj.qg,E.o9f(e,a8,e),e),q+u)],y.R),e,e,e,e,e,e,e,e,e,e),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)}v.push(E.nFc(new A.lhr(a6),t.a,B.a([s,u],x)))}if(b1){a7=B.a([a6.coR()],x)
if(b2)a7.push(a6.b8E())
C.d.D(v,a7)}else{u=E.hBX(b3.a,0)
t=new D.e(a6.a.c.a.c.b.b).i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
t=E.R0(e,!1,a6.geo(),!0,e,b4.v(0,"title"),e,e,e,e,e,e,e,t,1,e,!1,new A.lhs(a6,a7),e,e,e,e,e,e,U.pP,e)
s=new D.e(a6.a.c.a.c.b.b).i("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
s=E.R0(e,!1,a6.gj1(),!0,e,e,e,e,e,e,e,e,e,s,5,3,!1,new A.lhD(a6,a7),e,e,e,e,e,e,U.pP,e)
r=new D.e(a6.a.c.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=y.s
p=B.a([],q)
for(o=0;o<3;++o)p.push(F.bi[o].a)
n=a6.a.c.a.c
m=y.N
p=E.nF2(e,b4.v(0,"project"),e,n.gkT(),r,new A.lhO(a7,b3),p,!0,b3.d,m)
r=a6.a.c.a.c.b.b
n=new D.e(r).i("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
l=new D.e(r).i("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
r=new D.e(r).i("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder")
q=B.a([],q)
for(o=0;o<5;++o)q.push(F.bb[o].a)
k=a6.a.c.a.c
m=E.nF2(r,b4.v(0,"assignee"),l,k.gj2(),n,new A.lhZ(a7,b3),q,!0,b3.e,m)
q=new D.e(a6.a.c.a.c.b.b).i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
n=B.V(2020,1,1,0,0,0,0)
k=B.V(2040,12,31,0,0,0,0)
k=E.o9m($.ds(),b4.v(0,"due"),n,q,k,a7.grm(),b3.f)
q=new D.e(a6.a.c.a.c.b.b).i(a2,a3,a4,a5)
n=b4.v(0,"estimate")
l=C.q.F(b3.r,5,480)
r=a6.a.c.a.c.b.b
j=new D.e(r).i(a2,a3,a4,a5)
r=new D.e(r).J1(new D.e(r).i(a2,a3,a4,a5),!1)
i=a6.a.c.a.c.b.b
q=E.bW_(new B.a7(C.C,e,e,E.o9G(r,new D.e(i).J1(new D.e(i).i(a2,a3,a4,a5),!0),480,5,new A.li_(a7,b3),j,5,l),e),!0,n,e,!1,q,!1)
n=a6.a.c.a.c.b.b
l=E.bW_(new A.dVo(new D.e(n),b3.w,new A.li0(a7,b3),e),!0,e,e,!1,new D.e(n).i("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),!1)
n=new D.e(n).i("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
j=B.a([],x)
for(r=b3.x,o=0;o<3;++o){h=F.bO[o]
i=new D.e(a6.a.c.a.c.b.b)
j.push(new E.bit(new B.M([i.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),i.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),i.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][h.a],e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),r.k(0,h),new A.li1(a7,h),e,e,e))}r=E.bW_(Aj.hJ(j,T.at,C.x,8,8),!0,e,e,!1,n,!1)
n=a6.a.c.a.c.b.b
j=b3.z
n=B.a([new E.Kh(B.d(new D.e(n).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),e,e,e,e,e,!1,!1,e,e,b3.y,new A.li2(a7,b3),K.b7o,e),new E.Kh(B.d(new D.e(n).i("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),e,e,e,e,e,!1,!1,e,e,j,new A.li3(a7,b3),I.fvf,e)],x)
if(j){j=a6.a.c.a.c.b.b
n.push(new A.c0I(new D.e(j),new D.e(j).i("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b3.Q,new A.lht(a7),e))}u=B.a([new B.a7(C.C,e,e,u,e),t,s,p,m,k,q,l,r,E.hBj(n,16,e)],x)
if(b0){a7=a7.a
b0=a6.coQ(a7,!b2)
g=a6.a.c.a.c.a.f.$0()
f=a6.a.c.a.c.pA(a7.a,g)
t=a6.a.c.a.c
s=B.d(new D.e(t.b.b).i("Created by","\u0623\u0646\u0634\u0623\u0647\u0627","\u4f5c\u6210\u8005","Erstellt von"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
t=B.d(t.bS(a7.as),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
r=a6.a.c.a.c.b.b
q=B.d(new D.e(r).i("Created","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0625\u0646\u0634\u0627\u0621","\u4f5c\u6210\u65e5\u6642","Erstellt"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
r=B.d(new D.e(r).hU(a7.at,g),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
p=a6.a.c.a.c.b.b
n=B.d(new D.e(p).i("Last edited","\u0622\u062e\u0631 \u062a\u0639\u062f\u064a\u0644","\u6700\u7d42\u66f4\u65b0","Zuletzt bearbeitet"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
a7=B.d(new D.e(p).hU(a7.ax,g),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
p=a6.a.c.a.c.b.b
m=B.d(new D.e(p).i("Time tracked","\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Zeit"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
C.d.D(u,B.a([b0,new E.bVU(B.a([new E.QY(s,t),new E.QY(q,r),new E.QY(n,a7),new E.QY(m,B.d(f===0?new D.e(p).i("None yet","\u0644\u0627 \u0634\u064a\u0621 \u0628\u0639\u062f","\u307e\u3060\u3042\u308a\u307e\u305b\u3093","Noch keine"):new D.e(p).aP(f),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e))],y.W),e)],x))}C.d.D(v,u)}return G.q1(!1,A.d5s(B.h(v,C.k,e,C.b,C.j,14,C.c),b5,!1,!0,a9),new A.lhu(a6),y.cM)},
$S:z+38}
A.lhu.prototype={
$2(d,e){if(!d)this.a.ci()},
$S:90}
A.lhq.prototype={
$0(){return this.a.di(this.b.a.d)},
$S:0}
A.lhr.prototype={
$1(d){return this.a.a.c.a.c.qX(Bk.lI[d])},
$S:2}
A.lhs.prototype={
$1(d){return this.b.pu(d,this.a.a.c.a.c.b.b)},
$S:1}
A.lhD.prototype={
$1(d){return this.b.pp(d,this.a.a.c.a.c.b.b)},
$S:1}
A.lhO.prototype={
$1(d){var x=this.a
x.c=this.b.pc(d)
x.V()
return null},
$S:1}
A.lhZ.prototype={
$1(d){var x=this.a
x.c=this.b.p8(d)
x.V()
return null},
$S:1}
A.li_.prototype={
$1(d){var x=this.a
x.c=this.b.p9(d)
x.V()
return null},
$S:2}
A.li0.prototype={
$1(d){var x=this.a
x.c=this.b.pb(d)
x.V()
return null},
$S:z+31}
A.li1.prototype={
$1(d){return this.a.nw(this.b)},
$S:3}
A.li2.prototype={
$1(d){var x=this.a
x.c=this.b.nq(d)
x.V()
return null},
$S:3}
A.li3.prototype={
$1(d){var x=this.a
x.c=this.b.nE(d)
x.V()
return null},
$S:3}
A.lht.prototype={
$1(d){var x=this.a
x.c=x.c.pd(d)
x.V()
return null},
$S:2}
A.ipG.prototype={
$0(){return this.bor()},
bor(){var x=0,w=B.ah(y.H),v=this,u,t,s,r
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.e
t.a=new E.W6(C.q.cu(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.a9(E.bvJ(new A.ipF(t,s),r,!1,y.q),$async$$0)
case 2:u=e
if(r.e!=null&&u!=null)s.f.$1(u)
return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.ipF.prototype={
$1(d){return new Ak.fj(new A.ipE(this.a,this.b,d),null)},
$S:z+4}
A.ipE.prototype={
$2(d,e){var x,w=null,v=this.b,u=v.d,t=this.a
v=v.c
x=this.c
return new E.AD(B.d(u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),B.O(E.o9N(1,new A.ipB(t,e),u,t.a),w,w),B.a([E.biq(B.d(v.i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,new A.ipC(x)),E.N8(B.d(v.i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),!1,w,w,new A.ipD(t,x))],y.p),w,w)},
$S:z+21}
A.ipB.prototype={
$1(d){return this.b.$1(new A.ipA(this.a,d))},
$S:z+11}
A.ipA.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ipC.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.ipD.prototype={
$0(){var x=this.a.a
B.ay(this.b,!1).aI(x.a*60+x.b)
return null},
$S:0}
A.mfA.prototype={
$2(d,e){var x,w,v=this,u=null,t=v.b,s=v.a,r=t[C.q.F(s.gdZ().b,0,t.length-1)],q=v.c,p=v.d,o=v.e,n=v.f,m=p.jS(r.d),l=p.a,k=l===F.ab,j=k?"\u060c ":" \xb7 ",i=v.r,h=i.bS(r.e)
i=i.a.f.$0()
k=k?"\u060c ":" \xb7 "
x=y.p
w=B.h(B.a([new H.a4(new A.mf_(s,q,t,p,o,n),u),B.d(m+j+(h+k+p.hU(r.f,i)),u,u,u,u,u,u,u,u,u,n.c.x.u(n.a.x),u,u,u,u,u)],x),C.k,u,C.b,C.f,10,C.c)
t=q?u:X.dV(u,u,u,u,u,u,u,u,u,u,u,new B.aE(new B.D(o+48,1/0),y.as),u,u,u,u,u,u,u,u,u,A_.aJ,u,u)
l=B.d(D.az(r.c,l),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=v.w
o=B.X(q,C.a2,y.w).w
q=B.S(q,C.z)
q=q==null?u:q.gS()
return new E.AD(l,new B.r(new B.B(0,1/0,0,Math.max(160,o.a.b-80-(q==null?C.y:q).Z(184))),G.a3(w,C.m,u,C.t,u,u,u,u,u,u,!1,C.w),u),B.a([E.kg(B.d(p.i("Remove file","\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0644\u0641","\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664","Datei entfernen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!0,u,new A.mfC(s,d,r)),E.N8(B.d(p.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b","Schlie\xdfen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,u,u,new A.mfX(d))],x),t,u)},
$S:z+12}
A.mfC.prototype={
$0(){B.ay(this.b,!1).aI(null)
this.a.a.k0(this.c)},
$S:0}
A.mfX.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.mf_.prototype={
$2(d,e){var x=this,w=null,v="Attachments",u="\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a",t=x.a,s=x.c,r=x.d,q=x.e
return x.b?Ao.nj(!1,w,C.m,t.gdZ(),w,0,new A.me6(t,s),s.length,w,new A.meh(e,q,r,x.f),!1,B8.h9,w,r.i(v,u,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),w,C.G,1):B.O(new B.r(new B.B(0,Math.min(e.b,q)*3/4*4/3,0,1/0),E.o9g(1.3333333333333333,t.gdZ(),new A.mem(t,s),s.length,r.i(v,u,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge")),w),w,w)},
$S:9}
A.me6.prototype={
$2(d,e){return this.a.b8D(this.b[e])},
$S:53}
A.meh.prototype={
$3(d,e,f){var x=this,w=null,v=x.a.b,u=B.a([new B.u(w,Math.min(v,x.b)*3/4,e,w)],y.p),t=f.b,s=f.a
if(t*48<=v)u.push(E.nF6(t,s,f.f))
else{v=x.d
u.push(B.d(x.c.qt(s+1,t),w,w,w,w,w,w,w,w,w,v.c.x.u(v.a.x),C.a1,w,w,w,w))}return B.h(u,C.h,w,C.b,C.f,8,C.c)},
$S:z+13}
A.mem.prototype={
$2(d,e){return this.a.b8D(this.b[e])},
$S:53}
A.krZ.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aP(C.i.a3(d))},
$S:4}
A.lgO.prototype={
$1(d){var x=this.a.f.gbe()
return x==null?null:x.j0()},
$S:100}
A.lgN.prototype={
$1(d){return A.nJL(new A.lgK(this.a))},
$S:108}
A.lgK.prototype={
$1(d){var x=this.a
return new B.bf(new A.lgH(x),null,x.a.c,null)},
$S:130}
A.lgH.prototype={
$2(d,e){return new H.a4(new A.lgE(this.a),null)},
$S:z+14}
A.lgE.prototype={
$2(d,e){var x=e.b>=840,w=x&&this.a.a.c.y===F.dD,v=x&&!w,u=this.a,t=u.a.c.ax
t=t==null?null:t.c.a
return P.wn(new A.lgp(u,v),new A.lgq(),new A.lgr(u),new A.lgw(u,v,x,w),454,new A.lgx(u),t,v,y.N)},
$S:z+15}
A.lgx.prototype={
$1(d){if(d==null)this.a.a.c.cY(null)},
$S:65}
A.lgw.prototype={
$1(d){var x=this,w=x.a
return w.gej().tl(A.p_D(w,x.d,x.c),x.b)},
$S:7}
A.lgq.prototype={
$1(d){return E.nF7(d,null,y.H)},
$S:z+16}
A.lgp.prototype={
$2(d,e){var x=this.a
return x.gej().t9(new H.a4(new A.lgm(e,x),null),this.b)},
$S:91}
A.lgm.prototype={
$2(d,e){var x
if(e.b<96)x=C.ai
else{x=this.a
x=new A.cmU(this.b,x,new H.aB(x,y.O))}return x},
$S:9}
A.lgr.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.d4G(C.ay,!1,w,B.d(new D.e(u.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.Q===M.eb&&u.gj6().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.d5s(A.p8f(Ba.pf(E.bWm(w,As.LC,B.d(new D.e(v).i("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,x),!1,!1,!1,u)),w,!1,!1,t)},
$S:z+17}
A.lfK.prototype={
$0(){return A.ofW(this.a)},
$S:0}
A.lfQ.prototype={
$1(d){return d.lv()},
$S:z+0}
A.lfD.prototype={
$0(){return A.lee(this.a)},
$S:8}
A.lfN.prototype={
$1(d){return A.lfY(this.a,d)},
$S:z+19}
A.lgf.prototype={
$0(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a,m=n.a.c,l=m.b.b,k=new D.e(l).i("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
l=E.o9D(new D.e(l).i("Clear","\u0645\u0633\u062d","\u30af\u30ea\u30a2","Leeren"),n.e,k,new A.lg6(n),new D.e(l).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"))
k=p.b
m=k&&!m.e?A.p_w(n):o
x=B.a([],y.r)
w=n.a.c
if(!w.e){v=w.b.b
u=new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
w=new D.e(v).cR(w.c.giJ())
x.push(new B.a2Z(A.p_t(n),u+" ("+w+")"))}w=n.a.c
v=w.e
w=w.b.b
w=v?new D.e(w).i("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(w).i("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen")
x.push(new B.a2Z(new A.lg7(n),w))
w=n.a.c
if(w.e)x.push(new B.a2Z(w.goP(),new D.e(w.b.b).i("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen")))
w=y.p
m=B.a([l,new A.c8u(x,!1,m,o)],w)
if(k){l=new D.e(n.a.c.b.b).i("View","\u0637\u0631\u064a\u0642\u0629 \u0627\u0644\u0639\u0631\u0636","\u8868\u793a","Ansicht")
k=B.a([],y.L)
for(x=y.Z,t=0;t<2;++t){s=M.jk[t]
v=new D.e(n.a.c.b.b)
k.push(new E.Kj(s,new B.M([v.i("List","\u0642\u0627\u0626\u0645\u0629","\u30ea\u30b9\u30c8","Liste"),v.i("Table","\u062c\u062f\u0648\u0644","\u8868","Tabelle")][s.a],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),x))}x=n.a.c.y
m.push(new B.a7(C.C,o,o,E.nF9(!1,A.p_x(n),k,l,x,y.cC),o))}if(n.a.c.c.giJ()>0){l=B.a([],w)
for(k=AF.bUs(n.a.c),x=k.length,t=0;t<k.length;k.length===x||(0,B.F)(k),++t){r=k[t]
v=r.b
l.push(new E.bit(new B.M(v,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,o,r.a,new D.e(n.a.c.b.b).i("Remove "+v,"\u0625\u0632\u0627\u0644\u0629 "+v,v+" \u3092\u524a\u9664",v+" entfernen"),o))}m.push(Aj.hJ(l,T.at,C.x,8,8))}l=n.a.c
k=l.e
l=l.b.b
l=k?new D.e(l).oQ(p.c.a.a):new D.e(l).mm(p.d.length)
x=n.c
x.toString
x=E.bC(x)
if(x==null)x=$.bz()
v=n.c
v.toString
v=E.bC(v)
if(v==null)v=$.bz()
m.push(B.J(o,o,o,B.d(l,o,o,o,o,o,o,o,o,o,x.c.e.u(v.a.w),o,o,o,o,o),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,k,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o))
if(n.a.c.e)m.push(new B.a7(C.C,o,1,A.p_k(n),o))
l=p.d
if(l.length===0){l=p.e
k=n.a
if(l){x=k.c
w=new D.e(x.b.b).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
q=w
w=x
x=q}else{x=k.c
w=new D.e(x.b.b).i("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
q=w
w=x
x=q}x=B.d(x,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
w=w.b
if(l){k.toString
v=new D.e(w.b).i("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck.")}else{k.toString
v=new D.e(w.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an.")}v=B.d(v,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
if(l){k.toString
k=new D.e(w.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen")}else k=o
k=k==null?o:B.d(k,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
m.push(E.bWm(k,o,v,l?A.ofT(n):o,x))}else if(p.f){l=n.grK()
m.push(E.o9l(l.gVm(),l,n.gkb(),n.a.c.e,y.G))}else{k=n.c
k.toString
k=E.bC(k)
k=B.b0((k==null?$.bz():k).as.a.e)
x=B.a([],w)
for(v=l.length,t=0;t<l.length;l.length===v||(0,B.F)(l),++t)C.d.D(x,B.a([K.E9,new B.aK(new A.lg8(n,l[t]),o)],w))
m.push(E.Na(new B.fm(k,o,C.ar,B.h(x,C.k,o,C.b,C.j,0,C.c),o),o,C.G,!1))}if(!n.a.c.e)m.push(I.eZ1)
return B.h(m,C.k,o,C.b,C.j,10,C.c)},
$S:317}
A.lg6.prototype={
$1(d){var x=this.a.a.c
new A.lg2(d).$1(x.c)
x.V()
return null},
$S:1}
A.lg2.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lg7.prototype={
$0(){return this.a.a.c.px()},
$S:0}
A.lg8.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=y.N,m=this.b,l=m.a
if(!V.fB(o.a.c.d,n).a.k(0,l)){x=o.a.c.ax
w=(x==null?p:x.c.a)===l}else w=!0
x=o.c
x.toString
x=E.bC(x)
v=(x==null?$.bz():x).a
x=w?B.dK(v.fy.C(0.12),v.Q):p
u=w?v.id:C.F
t=o.a.c
s=B.d(D.az(m.b,t.b.b),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
t=t.bR(m.d)
r=o.a.c.b.b
q=r===F.ab?"\u060c ":" \xb7 "
r=new D.e(r).fO(m.f)
t=B.d(t+q+B.lI(r," ","\xa0"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
r=o.a.c
if(r.e){q=B.aS(V.fB(r.d,n).a.k(0,l)?Ax.tP:Ah.pt,p,p,p,p,p,p,p,p,p,p,18,p,p)
r=q}else r=new E.ur(w,p,8,p)
s=G.R(new B.cT(B.J(p,p,p,E.CV(!1,p,r,new A.lg1(o,m),p,!1,p,t,s,p,p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,w,p,p,p,p,p,p,p,p,C.o,p),p),1)
n=B.bZ([l],n)
t=o.a.c.b.b
m=new D.e(t).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return B.J(p,p,p,new B.aj(new B.am(x,p,new B.iW(C.p,new B.aw(u,3,C.N,-1),C.p,C.p),p,p,p,p,C.V),C.S,new B.n(I.cof,G.C(B.a([s,A.p_A(o,n,m+(t===F.ab?"\u060c ":" \xb7 ")+l)],y.p),C.h,p,C.b,C.j,0,p,p),p),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,w,p,p,p,p,p,p,p,p,C.o,p)},
$S:398}
A.lg1.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.ml(v.a):x.d3(v)},
$S:0}
A.le6.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).i("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.A)
for(x=J.Q(e),w=this.b;x.B();)t.push(w[x.gG()])
return E.nF5(!0,new A.le5(v,this.c),t,u)},
$S:z+20}
A.le5.prototype={
$3(d,e,f){var x=new D.e(this.a.a.c.b.b).i("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr")
return E.wI(A9.o9,null,this.b?null:e,f,null,x)},
$S:z+10}
A.le8.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.le9.prototype={
$1(d){return d.y},
$S:z+2}
A.lea.prototype={
$0(){return A.bsL(this.a,this.b,I.fwc,this.c)},
$S:0}
A.leb.prototype={
$0(){return A.bsL(this.a,this.b,I.fwf,this.c)},
$S:0}
A.lec.prototype={
$0(){return A.bsL(this.a,this.b,I.fwi,this.c)},
$S:0}
A.lfV.prototype={
$3(d,e,f){return E.wI(A9.o9,null,e,f,null,this.a)},
$S:z+10}
A.lg0.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pt(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.lfG.prototype={
$1(d){return A.p_p(this.a,d)},
$S:1595}
A.lff.prototype={
$3(d,e,f){return this.a.$1(e)},
$S:214}
A.lfg.prototype={
$2(d,e){var x=this.a
return new B.r(new B.B(0,1/0,0,C.i.F(B.X(d,C.a2,y.w).w.a.b-240,240,1/0)),new B.bf(new A.lfe(x),null,x.a.c,null),null)},
$S:175}
A.lfe.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c
return G.a3(B.h(B.a([A.ofQ(w,v.c,v.ghP(),!0),new B.a7(C.C,x,x,E.kg(B.d(new D.e(w.a.c.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,A.ofT(w)),x)],y.p),C.k,x,C.b,C.f,12,C.c),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+23}
A.leV.prototype={
$1(d){return this.a.$1(new A.leQ(d))},
$S:17}
A.leQ.prototype={
$1(d){return d.d=this.a},
$S:z+0}
A.leW.prototype={
$1(d){return this.a.$1(new A.leP(d))},
$S:z+24}
A.leP.prototype={
$1(d){return d.a=this.a},
$S:z+0}
A.leX.prototype={
$1(d){return this.a.$1(new A.leO(d))},
$S:z+25}
A.leO.prototype={
$1(d){return d.b=this.a},
$S:z+0}
A.leY.prototype={
$1(d){return this.a.$1(new A.leL(d))},
$S:z+26}
A.leL.prototype={
$1(d){return d.f=this.a},
$S:z+0}
A.leZ.prototype={
$1(d){return this.a.$1(new A.leA(d))},
$S:17}
A.leA.prototype={
$1(d){return d.e=this.a},
$S:z+0}
A.lf_.prototype={
$1(d){return this.a.$1(new A.lez(d))},
$S:59}
A.lez.prototype={
$1(d){return d.e=J.n9(this.a)},
$S:z+0}
A.lf0.prototype={
$1(d){return this.a.$1(new A.ley(d))},
$S:z+27}
A.ley.prototype={
$1(d){return d.f=J.n9(this.a)},
$S:z+0}
A.lfH.prototype={
$0(){return A.lf3(this.a)},
$S:8}
A.lfA.prototype={
$1(d){return new Ak.fj(new A.lfu(this.a,this.b),null)},
$S:z+4}
A.lfu.prototype={
$2(d,e){var x=this.b
return A.ofQ(this.a,x,new A.lfm(e,x),!1)},
$S:162}
A.lfm.prototype={
$1(d){return this.a.$1(new A.lfh(d,this.b))},
$S:z+28}
A.lfh.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.lfz.prototype={
$1(d){var x=this.a,w=x.a.c.b.b
return B.a([new B.a2Z(new A.lfv(x,d),new D.e(w).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen")),new B.a2Z(new A.lfw(x,this.b,d),new D.e(w).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"))],y.r)},
$S:1596}
A.lfv.prototype={
$0(){A.ofW(this.a)
this.b.$0()},
$S:0}
A.lfw.prototype={
$0(){var x=this.a.a.c
new A.lfn(this.b).$1(x.c)
x.V()
this.c.$0()},
$S:0}
A.lfn.prototype={
$1(d){return d.kc(0,this.a)},
$S:z+0}
A.js4.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null,i=E.bC(d)
if(i==null)i=$.bz()
x=this.a
w=x.c
v=J.cz(w)
u=v.cg(w,new A.js2(i,d,(e.b-6*(v.gag(w)-1))/v.gag(w)))
t=new A.js5(x)
s=x.e
x=y.p
v=B.a([],x)
for(w=H.a0(w,0,y.F),r=J.Q(w.a),w=w.b,q=new H.a1(r,w),p=s!=null;q.B();){o={}
n=q.c
n=n>=0?new B.v(w+n,r.gG()):B.N(B.a_())
o.a=o.b=null
m=o.b=n.a
l=o.a=n.b
if(m===0&&p)v.push(s.$1(new A.js3(o,t)))
else v.push(t.$3(m,l.b,l.a))}if(u)x=B.h(v,C.k,j,C.b,C.j,6,C.c)
else{x=B.a([],x)
for(w=v.length,k=0;k<v.length;v.length===w||(0,B.F)(v),++k)x.push(new G.bt(1,C.aa,v[k],j))
x=G.C(x,C.h,j,C.b,C.j,6,j,j)}return x},
$S:48}
A.js2.prototype={
$1(d){var x=null,w=B.b6(x,x,x,x,x,x,x,x,x,this.a.c.e,d.b),v=this.b,u=v.q(y.I).w
v=B.S(v,C.z)
v=v==null?x:v.gS()
return Z.kG(x,w,u,v==null?C.y:v)+48>this.c},
$S:1597}
A.js5.prototype={
$3(d,e,f){var x=null,w=this.a
return w.d&&d===J.eR(w.c)-1?E.N8(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,x,f):E.kg(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,f)},
$S:1598}
A.js3.prototype={
$1(d){var x=this.a
return this.b.$3(x.b,x.a.b,d)},
$S:45}
A.mrX.prototype={
$2(d,e){var x=null
return G.a3(new B.r(new B.B(0,1/0,e.d,1/0),B.O(this.a,x,x),x),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+29}
A.ll4.prototype={
$1(d){return d.a},
$S:z+9}
A.lSW.prototype={
$0(){return this.a.a.c.k7(-1)},
$S:0}
A.lSX.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.c
s.toString
s=E.bC(s)
if(s==null)s=$.bz()
t=t.c
t.toString
t=E.bC(t)
if(t==null)t=$.bz()
x=s.c.c.u(t.a.at)
t=this.b
s=B.b6(u,u,u,u,u,u,u,u,u,x,t)
w=d.q(y.I).w
v=B.S(d,C.z)
v=v==null?u:v.gS()
return B.d(Z.kG(u,s,w,v==null?C.y:v)<=e.b?t:C.A.kj(this.c," \u2013 "," \u2013\n"),u,u,u,u,u,u,u,u,u,x,C.a1,u,u,u,u)},
$S:102}
A.lSY.prototype={
$0(){return this.a.a.c.k7(1)},
$S:0}
A.lSV.prototype={
$0(){return new H.a4(new A.lSU(this.a,this.b),null)},
$S:z+8}
A.lSU.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=e.b,p=q>=740,o=this.a.a,n=this.b,m=y.p,l=B.a([],m)
for(x=0;x<2;++x){w=Af.eY[x]
v=new D.e(n.a.c.b.b)
l.push(new B.M([v.i("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.i("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}u=E.nFc(new A.lST(n),o,l)
t=E.Na(A.p3O(n),r,r,!1)
l=B.a([],m)
if(p)l.push(G.C(B.a([G.R(u,1),new B.u(360,r,t,r)],m),C.h,r,C.b,C.j,24,r,r))
else C.d.D(l,B.a([u,t],m))
switch(o){case 0:q=A.p3K(n)
n=A.p3J(n,p)
q=p?G.C(B.a([G.R(q,5),G.R(n,6)],m),C.v,r,C.b,C.j,24,r,r):B.h(B.a([q,n],m),C.k,r,C.b,C.j,18,C.c)
break
case 1:q=p?(q-24)/2:r
s=A.oZd(n)
if(q==null){q=B.a([new R.fY(A.oeX(n),150,12,r),A.oeE(n)],m)
if(s!=null)q.push(s)
q.push(A.oei(n,220))}else{o=B.aM(A.oeX(n),y.l)
if(s!=null)o.push(s)
q=B.a([new R.fY(o,150,12,r),new R.fY(B.a([A.oeE(n),A.oei(n,Math.max(220,q*7/12-48))],m),300,24,r)],m)}q=B.h(q,C.k,r,C.b,C.j,16,C.c)
break
default:q=r}l.push(q)
return B.h(l,C.k,r,C.b,C.j,16,C.c)},
$S:16}
A.lST.prototype={
$1(d){var x=this.a.a.c
x.w=Af.eY[d]
x.V()
return null},
$S:2}
A.lSy.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gS()
o=(o==null?C.y:o).Z(1)
x=this.a
w=B.a([new D.e(x.a.c.b.b).i("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")],y.s)
for(v=this.b,u=this.c,t=0;t<7;++t){s=x.a.c.b.b
r=v[t]
w.push(new D.e(s).gcv()[B.b9(r)-1]+" "+new D.e(s).aP(u[t]))}q=C.d.aD(w,", ")
return B.J(p,p,p,new B.a5(!0,new A.dtO(new D.e(x.a.c.b.b),v,u,e.b/o<290,p),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,q,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)},
$S:117}
A.lSx.prototype={
$1(d){var x=this.a.a.c
x.dy.a1(0,this.b,d)
x.V()
return null},
$S:121}
A.lSw.prototype={
$1(d){return d.a[0].j(0,this.a)},
$S:95}
A.lSD.prototype={
$0(){return A.lSz(this.a)},
$S:8}
A.lSC.prototype={
$1(d){return new A.aZs(this.a.a.c,this.b)},
$S:z+32}
A.lSB.prototype={
$1(d){return B.a([new B.a2Z(new A.lSA(this.b,d),new D.e(this.a.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"))],y.r)},
$S:1599}
A.lSA.prototype={
$0(){var x=this.a.gbe()
x=x==null?null:x.a.c.oZ(x.gc9())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lSE.prototype={
$0(){return A.lSP(this.a)},
$S:8}
A.lSS.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.AD(B.d(new D.e(w).i("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,B.a([E.biq(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lSQ(d)),E.kg(B.d(new D.e(w).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lSR(d))],y.p),x,x)},
$S:z+1}
A.lSQ.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.lSR.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.lSJ.prototype={
$1(d){var x=this.a
new A.lSI(x,d).$0()
x.V()
return null},
$S:z+34}
A.lSI.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lSK.prototype={
$1(d){var x=this.a
new A.lSH(x,d).$0()
x.V()
return null},
$S:10}
A.lSH.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lSL.prototype={
$1(d){var x=this.a
new A.lSG(x,d).$0()
x.V()
return null},
$S:z+35}
A.lSG.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lSN.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aP(C.i.a3(5+d*55)*60)},
$S:4}
A.lSM.prototype={
$1(d){var x=this.a
new A.lSF(x,d).$0()
x.V()
return null},
$S:10}
A.lSF.prototype={
$0(){return this.a.e=C.i.a3(5+this.b*55)*60},
$S:0}
A.lSO.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=x.d,r=y.p
return e.b>=720?G.C(B.a([G.R(v,6),G.R(B.h(B.a([u,t,s],r),C.k,w,C.b,C.j,20,C.c),5)],r),C.v,w,C.b,C.j,24,w,w):B.h(B.a([u,v,t,s],r),C.k,w,C.b,C.j,16,C.c)},
$S:48}
A.lTw.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc9(),p=q.f?q.ju(r):C.dH,o=r.i("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qe(q.a,q.b),m=B.V(2020,1,1,0,0,0,0),l=B.V(2040,12,31,0,0,0,0)
n=E.o9n($.ds(),p.v(0,"start"),m,o,l,q.gqb(),n)
l=p.v(0,"end")
l=E.Na(E.bW_(new A.c0I(r,r.i("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.lTl(t),u),!0,l,u,!1,u,!1),u,C.G,!1)
o=r.i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.o)
for(x=y.c9,w=0;w<3;++w){v=F.bi[w]
m.push(new E.q7(v.a,D.az(v.b,s),x))}s=E.aPw(m,o,new A.lTm(t),q,y.N)
q=r.i("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
o=r.i("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,l,s,E.R0(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,o,u,u,q,4,2,!1,new A.lTn(t),u,u,u,u,u,u,U.pP,u)],y.p),C.k,u,C.b,C.f,10,C.c)},
$S:58}
A.lTl.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.lTe(x,d).$0()
w.V()
return null},
$S:2}
A.lTe.prototype={
$0(){return this.a.gc9().c=this.b},
$S:0}
A.lTm.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.lTd(x,d).$0()
w.V()
return null},
$S:1}
A.lTd.prototype={
$0(){return this.a.gc9().d=this.b},
$S:0}
A.lTn.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.lTc(x,d).$0()
w.V()
return null},
$S:1}
A.lTc.prototype={
$0(){return this.a.gc9().e=this.b},
$S:0}
A.iCz.prototype={
$2(d,e){return e>d?e:d},
$S:41}
A.iCA.prototype={
$2$align(d,e){var x,w=null,v=e==null?C.h:e,u=B.a([],y.p)
for(x=0;x<7;++x)u.push(new G.bt(1,C.aa,d.$1(x),w))
return G.C(u,v,w,C.b,C.j,0,w,w)},
$1(d){return this.$2$align(d,null)},
$S:1600}
A.iCy.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=v.c,t=x.b,s=Av.aap(d,v.e,e.b/7-2,t,u),r=u.i("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden"),q=u.a===F.ab?"\u060c ":" \xb7 ",p=x.c,o=x.d
return B.h(B.a([B.d(r+q+u.aP(0)+"\u2013"+u.aP(p),w,w,w,w,w,w,w,w,w,t,w,w,w,w,w),o.$2$align(new A.iCv(s,t),C.cw),o.$1(new A.iCw(v,p)),o.$2$align(new A.iCx(v,t),C.v)],y.p),C.k,w,C.b,C.j,6,C.c)},
$S:16}
A.iCv.prototype={
$1(d){var x=null
return B.d(this.a.a[d],x,x,1,x,x,x,x,!1,x,this.b,C.a1,x,x,x,x)},
$S:369}
A.iCw.prototype={
$1(d){var x=null
return B.O(new B.u(x,102,E.o9x(C.w,1,x,this.a.e[d]/this.b,20,x,20),x),x,x)},
$S:669}
A.iCx.prototype={
$1(d){var x=null,w=this.a,v=w.c,u=w.d
w=w.f?C.A.d1(v.KP(u[d]),0,1):v.KP(u[d])
return B.d(w,x,x,x,x,x,x,x,x,x,this.b,C.a1,x,x,x,x)},
$S:369}
A.m7Q.prototype={
$0(){return new H.a4(new A.m7_(this.a),null)},
$S:z+8}
A.m7_.prototype={
$2(b6,b7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4=null,b5=B.S(b6,C.z)
b5=b5==null?b4:b5.gS()
b5=(b5==null?C.y:b5).Z(1)
x=B.S(b6,C.z)
x=x==null?b4:x.gS()
w=32*C.i.F((x==null?C.y:x).Z(1),1,1.25)
x=this.a
v=x.a.c.gnQ()
u=v.length===0?b4:B.fJ(E.o9B(new A.m5c(x),v,new A.m5d(x),x.a.c.gqy(),y.G),M.hD,b4,b4)
t=new D.e(x.a.c.b.b).i("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
s=y.p
r=B.a([],s)
if(v.length===0)r.push(new H.cm(E.CV(!1,b4,b4,b4,b4,b4,b4,b4,B.d(new D.e(x.a.c.b.b).i("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),b4,b4),M.hD))
q=x.a.c.b.b
p=B.d(new D.e(q).i("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4)
q=v.length===0?b4:new D.e(q).oK(new B.aX(v,new A.m5e(),B.aN(v).l("aX<1>")).gag(0),v.length)
q=q==null?b4:B.d(q,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4)
r.push(E.CV(!1,AE.ahZ,I.dE6,new A.m5B(x),b4,b4,b4,q,p,b4,b4))
o=new A.Kx(t,r,48,u,B_.kG)
n=x.a.c.gop()
u=new D.e(x.a.c.b.b).i("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
r=B.a([],s)
if(n.length===0)r.push(E.CV(!1,b4,b4,b4,b4,b4,b4,b4,B.d(new D.e(x.a.c.b.b).i("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),b4,b4))
for(t=H.a0(n,0,y.a5),q=J.Q(t.a),t=t.b,p=new H.a1(q,t),m=y.O,l=y.v;p.B();){k=p.c
k=k>=0?new B.v(t+k,q.gG()):B.N(B.a_())
j=k.a
i=k.b
k=j===0
h=j===n.length-1
g=new D.e(x.a.c.b.b).oc(i)
f=x.a.c
e=f.b.b
d=i.a
e=D.az(d[3],e)
d=f.bR(d[4])
f=x.c.q(l)
f=f==null?b4:f.w.c
a0=(f==null?$.bz():f).a
f=x.c.q(l)
f=f==null?b4:f.w.c
a1=(f==null?$.bz():f).c
f=k?20:0
a2=h?b4:0
if(h)k=k?0:20
else k=b4
k=B.a([new B.dg(23,f,b4,a2,2,k,new B.aC(a0.ay,!0,b4,b4),b4),new B.n(At.nz,new G.bb(C.x,C.b,C.j,C.v,b4,C.c,b4,12,B.a([new B.u(24,20,new B.de(C.H,b4,b4,new E.ur(!1,b4,9,new H.aB("today-blocks-lead-"+j,m)),b4),b4),new G.bt(1,C.aa,B.h(B.a([new B.M(g,b4,a1.x.de(AA.a7),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.M(e,b4,a1.e.u(a0.at),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.M(d,b4,a1.f,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4)],s),C.k,b4,C.b,C.j,2,C.c),b4)],s),b4),b4)],s)
r.push(new B.dl(new B.fP(b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,g+", "+e+", "+d,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,C.o,b4,b4,b4,b4),!0,!1,b4,!0,!1,new B.ac(C.M,b4,C.a_,C.m,k,b4),b4))}r.push(E.CV(!1,b4,I.dFs,new A.m5M(x),b4,b4,b4,b4,B.d(new D.e(x.a.c.b.b).i("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),b4,b4))
a3=new A.Kx(u,r,48,b4,A7.nN)
a4=x.a.c.gn8()
u=new D.e(x.a.c.b.b).i("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
t=B.a([],s)
if(a4.length===0)t.push(E.CV(!1,b4,b4,b4,b4,b4,b4,b4,B.d(new D.e(x.a.c.b.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),b4,b4))
for(r=a4.length,q=y.w,a5=0;a5<a4.length;a4.length===r||(0,B.F)(a4),++a5){a6=a4[a5]
p=x.a.c.b.b
l=D.az(a6.b,p)
p=new D.e(p).gcv()[B.b9(a6.f)-1]
k=x.c
k.toString
k=B.X(k,C.z,q)
k=k==null?b4:k.w
k=k==null?b4:k.gS()
if((k==null?C.y:k).Z(1)>=1.5)k="\n"
else k=x.a.c.b.b===F.ab?"\u060c ":" \xb7 "
t.push(new E.Kh(new B.M(l,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.M(p+k+x.a.c.bR(a6.d),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.c4(I.dlo,24,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,new H.aB("today-later-lead-"+a6.a,m)),b4,b4,new A.m5X(x,a6),b4,!1,b4,b4,!1,b4,K.OH,b4))}a7=new A.Kx(u,t,48,b4,A7.nP)
u=new D.e(x.a.c.b.b).i("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
t=B.a([],s)
for(a5=0;a5<5;++a5){a8=F.bb[a5]
r=a8.a
q=x.a.c
p=q.b.b
l=a8.b
k=D.az(l,p)
p=D.az(l,p)
a9=q.jx(r)
A:{if(a9!=null){q=x.a.c.b.b
q=D.az(a9.b,q)
break A}q=new D.e(x.a.c.b.b).i("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}t.push(new E.Kh(new B.M(p,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.M(q,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.a5(!0,new B.u(24,24,new AO.Hs(C.H,w,w,w,w,AP.eJ,new E.bip(k,w,new H.aB("today-team-lead-"+r,m)),b4),b4),b4),b4,b4,b4,b4,!1,b4,b4,!1,b4,K.OH,b4))}b0=new A.Kx(u,t,48,b4,A7.l8)
u=x.a.c.hZ(F.ec)
b1=L.i_(new A.m67(x),x.a.c.a.f.$0(),u,y.k)
u=new A.m7t()
b2=new H.cm(A.p5I(x),x.x)
b3=new H.cm(A.p4I(x),x.z)
t=x.a.c.b.b
r=$.ds()
q=new D.e(t).gcv()[B.b9(r)-1]
p=t===F.ab?"\u060c ":" \xb7 "
r=B.d(q+p+new D.e(t).fO(r),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4)
t=x.c
t.toString
t=E.bC(t)
if(t==null)t=$.bz()
q=new D.e(x.a.c.b.b).i("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
p=x.c
p.toString
p=E.bC(p)
if(p==null)p=$.bz()
m=x.c
m.toString
m=E.bC(m)
if(m==null)m=$.bz()
m=B.a([B.h(B.a([new E.Kg(r,t.a.x,1,b4),B.J(b4,b4,b4,B.d(q,b4,b4,b4,b4,b4,b4,b4,b4,b4,p.c.b.u(m.a.w),b4,b4,b4,b4,b4),!1,b4,b4,b4,b4,b4,!1,b4,!1,b4,b4,!0,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,C.o,b4)],s),C.v,b4,C.b,C.j,4,C.c)],s)
if(b7.b>=580*b5)C.d.D(m,B.a([S.ms(b4,B.a([new S.fM(b4,b4,B.a([b2,C.ai,b3],s))],y.S),Ab.add,Q.dO,Q.he),A.p4P(x,o,b0,v.length!==0),G.C(B.a([G.R(u.$1(B.a([a3,a7],s)),1),G.R(b1,1)],s),C.v,b4,C.b,C.j,20,b4,b4)],s))
else C.d.D(m,B.a([b2,b3,B.fJ(new H.cm(o,x.y),b4,b4,b4),a3,b0,b1,a7],s))
return u.$1(m)},
$S:9}
A.m5d.prototype={
$1(d){return D.az(d.b,this.a.a.c.b.b)},
$S:z+9}
A.m5c.prototype={
$2(d,e){return A.p4U(this.a,e)},
$S:z+55}
A.m5e.prototype={
$1(d){return d.y},
$S:z+2}
A.m5B.prototype={
$0(){return this.a.bq(F.d_)},
$S:0}
A.m5M.prototype={
$0(){return this.a.bq(F.fq)},
$S:0}
A.m5X.prototype={
$0(){return this.a.d3(this.b)},
$S:0}
A.m67.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=new D.e(o.a.c.b.b).i("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),m=B.a([],y.p)
if(J.fi(o.a.c.as.a[0]))m.push(E.CV(!1,p,p,p,p,p,p,p,B.d(new D.e(o.a.c.b.b).i("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p))
else{x=B.a([],y.aj)
for(w=J.Q(o.a.c.as.a[0]),v=e.b;w.B();){u=w.gG()
t=o.a.c
s=t.b.b
r=u.a
t=new D.e(s).ln(u,t.bS(r[3]))
s=o.a.c.b.b
q=r[0]
v.toString
q=new D.e(s).mQ(q,v)
s=o.a.c.b.b
x.push(new E.a9U(new B.M(t,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new B.M(q,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new B.M(D.az(r[4],s),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!1))}m.push(new B.n(Y.b2,new E.bWt(x,Bh.l6),p))}return new A.Kx(n,m,48,p,I.flU)},
$S:z+37}
A.m7t.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,16,C.c)},
$S:63}
A.lZc.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=null,n=y.p,m=B.a([],n)
for(x=H.a0(d.d,0,y.l),w=J.Q(x.a),x=x.b,v=new H.a1(w,x),u=d.e,t=this.a,s=y.v;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gG()):B.N(B.a_())
q=B.a([],n)
if(r.a>0){p=t.c.q(s)
p=p==null?o:p.w.c
if(p==null)p=$.bz()
q.push(new B.n(new B.ak(u,0,8,0),new B.aC(p.a.ay,!0,Al.mr,o),o))}q.push(r.b)
C.d.D(m,q)}return E.Na(B.h(m,C.k,o,C.cF,C.f,0,C.c),d.a,Y.b2,!1)},
$S:z+7}
A.lZb.prototype={
$1(d){var x,w=d.f
A:{if(w==null){x=this.a.$1(d)
break A}x=B.h(B.a([w,this.a.$1(d)],y.p),C.k,null,C.cF,C.j,8,C.c)
break A}return x},
$S:z+7}
A.lZd.prototype={
$3$level(d,e,f){var x=f?Q.he:Q.nq
return S.ms(null,B.a([new S.fM(null,null,B.a([d,C.ai,e],y.p))],y.S),Ab.add,Q.dO,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:187}
A.m_g.prototype={
$2(d,e){var x=null,w=y.be
return new E.CW(this.a,new B.n(new B.K(0,0,0,B.X(d,C.hL,y.w).w.f.d),AR.Fm(H.es(!0,B.O(new B.n(Ac.d2,AD.FK(C.H,new B.aK(this.b,x),x,new B.bl(y.m.a(e.a),new B.br(0.96,1,w),w.l("bl<bN.T>"))),x),x,x),!0,!1,C.G,!0,!0),d,!0,!1,!1,!1),x),x)},
$S:z+39}
A.m3c.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.m3h.prototype={
$0(){var x=0,w=B.ah(y.H),v=this,u,t,s,r
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=v.c
x=2
return B.a9(A.p5d(t,new A.m3o(r,t,44*C.i.F(s,1,1.6),s,v.d)),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oq(u)
t.as=s.gfv()
t.V()}return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.m3o.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([E.kg(B.d(new D.e(n.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,!1,q,new A.m3i(d))],y.p),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.c)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.F)(x),++u){t=x[u]
s=n.a.c
j.push(new Ad.c0(D.az(t.b,s.b.b),q,q,q,q,B.a([s.bR(t.d)],v),q,!0,t.a))}return new E.AD(o,Ad.r5(!0,j,q,new A.m3j(n),new A.m3k(n),q,q,new A.m3l(l),new A.m3m(),l*k,q,new A.m3n(d),q,p),m,q,q)},
$S:z+1}
A.m3i.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.m3n.prototype={
$1(d){var x=B.fQ(d.x)
B.ay(this.a,!1).aI(x)
return null},
$S:z+40}
A.m3k.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return E.R0(x,!1,e.a,!0,x,x,e.b,x,x,x,new D.e(t).i(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,1,x,!1,x,e.c,x,Ar.km,new D.e(t).i(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,U.pP,x)},
$S:z+41}
A.m3j.prototype={
$1(d){var x=null
return new B.n(A3.aX,B.d(new D.e(this.a.a.c.b.b).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:27}
A.m3l.prototype={
$3(d,e,f){var x=null,w=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.a1J(f.k(0,C.u),this.a,x,x,!1,w,!0,f,x)},
$S:z+42}
A.m3m.prototype={
$3(d,e,f){return B.h(B.a([e,new G.at(1,C.R,E.Na(f,null,Y.b2,!1),null)],y.p),C.k,null,C.b,C.f,8,C.c)},
$S:128}
A.m3b.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ae:d.dJ(s.a)
x=new D.e(t).oC(s)
u=new D.e(u.a.c.b.b).pj(x)
t=w.e
t=w.d?t.gkw():t.ax
return new B.ht(B.J(v,v,v,Ae.cL(C.C,B.d(x,M.jz,v,v,v,v,v,v,v,v,w.c.w.lD(t,46,1.1),v,C.U,v,v,v),A4.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:98}
A.m3d.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:89}
A.m3e.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=D.az(x.c.b,v)}else v=new D.e(v.c.b.b).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,M.jy,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:337}
A.m3f.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.a.c,s=e.b
s.toString
x=t.qq(s)
A:{if(x!=null){t=x.b
s=x.a
w=C.i.F(t/s,0,1)
u=u.a.c.b.b
s=new B.n(AZ.dE,B.h(B.a([E.o9A(new D.e(u).i("Time against estimate","\u0627\u0644\u0648\u0642\u062a \u0645\u0642\u0627\u0628\u0644 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u306b\u5bfe\u3059\u308b\u6642\u9593","Zeit gegen\xfcber Sch\xe4tzung"),w),B.d(new D.e(u).pG(t,s),v,v,v,v,v,v,v,v,v,this.b.f.u(this.c.gyb()),v,v,v,v,v)],y.p),C.k,v,C.b,C.j,6,C.c),v)
u=s
break A}u=C.ai
break A}return u},
$S:118}
A.m3g.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=r.b,n=o.a
n=B.d(p?new D.e(n.c.b.b).i("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"):new D.e(n.c.b.b).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=p?Ah.pt:AY.tO
w=r.c
x=B.aS(x,q,q,q,q,q,q,q,q,q,q,14*C.i.F(w,1,1.4),q,q)
if(p)v=o.a.c.goV()
else v=r.d.length===0?q:r.e
u=E.kg(n,x,!1,Ag.i1,v)
o=B.d(new D.e(o.a.c.b.b).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
t=E.kg(o,q,!1,Ag.im,p&&r.d.length!==0?r.e:q)
p=y.p
s=e.b<242*w?B.h(B.a([u,t],p),C.k,q,C.b,C.j,6,C.c):G.C(B.a([G.R(u,1),G.R(t,1)],p),C.h,q,C.b,C.j,8,q,q)
o=e.d<1/0?C.aa:C.R
return B.h(B.a([new G.at(1,o,r.f,q),s],p),C.k,q,C.b,C.f,10,C.c)},
$S:16}
A.lZ9.prototype={
$4(d,e,f,g){var x=null,w=e.toUpperCase()!==e.toLowerCase()?e.toUpperCase():e,v=this.a,u=this.b,t=this.c.a.c.b.b===F.ab?0:0.9
return E.Na(B.J(x,x,x,B.h(B.a([B.d(w,x,x,x,x,x,x,x,x,x,v.r.ze(u.ax,t),x,x,x,x,x),Ae.cL(C.C,B.d(f,x,x,x,x,x,x,x,x,x,v.w.u(u.at),x,x,x,x,x),A4.aB)],y.p),C.k,x,C.cF,C.j,3,C.c),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e+", "+g,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new H.aB("today-stat-"+d,y.O),Bn.qk,!1)},
$S:391}
A.lZ8.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this,p=null,o=B.S(d,C.z)
o=o==null?p:o.gS()
x=(o==null?C.y:o).Z(1)
o=q.a
w=o.a.c
v=new D.e(w.b.b).cR(w.gjg().length)
u=new D.e(o.a.c.b.b).aP(q.b)
w=o.a.c.b.b
t=new A.et7(new D.e(w),q.c,e.b/x<230,p)
s=q.d
r=y.p
r=B.a([S.ms(p,B.a([new S.fM(p,p,B.a([s.$4("tasks",new D.e(w).i("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,v),C.ai,s.$4("hours",new D.e(o.a.c.b.b).i("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,u)],r))],y.S),AJ.Zj,Q.dO,Q.he)],r)
if(e.d<1/0)r.push(G.R(t,1))
else r.push(new B.u(p,106*C.i.F(x,1,1.5),t,p))
return B.h(r,C.k,p,C.b,C.j,10,C.c)},
$S:16}
A.lZu.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.lZt.prototype={
$3(d,e,f){var x,w,v,u,t=this,s=null,r=t.a,q=r.y,p=q||e.k(0,C.B),o=t.b,n=E.CU(o),m=t.c,l=m.c
l.toString
l=E.bC(l)
if(l==null)l=$.bz()
x=p?1:0
w=E.a9K(n.cBN(l.as.a.c,x),o,q,!1)
v=e.k(0,C.u)
x=m.a.c
l=B.d(D.az(r.b,x.b.b),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
n=t.d
u=r.d
m=B.d(n?x.bR(u)+A.oip(m)+new D.e(m.a.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):x.bR(u),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
if(q)n=X.dV(s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,A_.aJ,s,new B.aE(B.di(s,s,o.ax,s,C.ky,s,s,s,s,s,s,s,s,s,s,s,s,!0,s,s,s,s,s,s,s,s),y.e))
else n=n?X.dV(s,s,s,s,s,s,s,s,new B.aE(o.id,y.x),s,s,s,s,s,s,s,s,s,s,s,s,A_.aJ,s,Aa.b5S):s
if(v){x=o.ok
x=w.cBj(x.C(0),x)}else x=w
return E.CV(!1,s,B.b8(E.oh(q?B.aS(AC.de,s,s,o.id,s,s,s,s,s,s,s,17,s,s):s,x,s,s,!1,C.n,s),24,new H.aB("today-plan-lead-"+r.a,y.O)),s,s,s,n,m,l,s,s)},
$S:z+43}
A.mi8.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.mnW.prototype={
$1(d){return new E.a9V(d,null)},
$S:z+46}
A.mmI.prototype={
$1(d){var x=null,w=B.a([this.a.$1(d)],y.p),v=this.b.$1(new A.mmH(d,this.c))
w.push(new A.c8u(v,!0,x,x))
return G.a3(B.h(w,C.k,x,C.b,C.f,12,C.c),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+5}
A.mmH.prototype={
$1(d){B.ay(this.a,!1).aI(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mmJ.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.b.$1(new A.mmF(d,q.e))
if(o==null)o=I.dYG
x=B.d(q.c,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=q.d.$1(d)
v=B.a([],y.p)
for(u=J.iO(o),t=u.gCG(o),t=B.ft(t,1,p,t.$ti.l("cw.E")),s=t.$ti,t=new B.dk(t,t.gag(0),s.l("dk<cw.E>")),s=s.l("cw.E");t.B();){r=t.d
if(r==null)r=s.a(r)
v.push(new E.FO(new B.M(r.b,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),r.a,p,!1,!1,K.a25,p))}v.push(E.kg(B.d(new D.e(q.a.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,new A.mmG(d)))
if(u.gfd(o))v.push(E.N8(B.d(u.gb4(o).b,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!1,p,p,u.gb4(o).a))
return G.a3(new E.AD(x,w,v,p,p),C.m,p,C.t,p,p,p,p,p,p,!1,C.w)},
$S:z+5}
A.mmF.prototype={
$1(d){B.ay(this.a,!1).aI(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mmG.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.mnB.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.AD(B.d(new D.e(w).i("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(w).i("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.a([E.biq(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.mmK(d)),E.kg(B.d(new D.e(w).i("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.mmL(d)),E.N8(B.d(new D.e(w).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,x,new A.mmM(d))],y.p),x,x)},
$S:z+1}
A.mmK.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.mmL.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.mmM.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.moy.prototype={
$1(d){var x,w,v,u,t,s=null,r=this.a,q=r.a.c.b.b,p=B.d(new D.e(q).i("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),o=new D.e(q).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
q=new D.e(q).i("No matching commands","\u0644\u0627 \u062a\u0648\u062c\u062f \u0623\u0648\u0627\u0645\u0631 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30b3\u30de\u30f3\u30c9\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Befehle")
x=B.a([],y.u)
for(w=0;w<4;++w){v=F.bJ[w]
u=new D.e(r.a.c.b.b)
t=v.a
x.push(new E.I2([u.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),u.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),u.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),u.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],new A.mod(r,v),new B.c4(I.abr[t],s,s,s,s,s,s,s,s,s,s,s,s,s),s))}x.push(new E.I2(new D.e(r.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.ohY(r),A2.e4,s))
x.push(new E.I2(new D.e(r.a.c.b.b).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),r.giy(),Aq.Cw,s))
u=r.a.c
if(u.ax!=null)x.push(new E.I2(new D.e(u.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),r.gir(),A1.pu,r.PR(C.cV)))
return new E.AD(p,E.o9j(!0,x,q,o,new A.moe(d),s),C.ay,s,s)},
$S:z+1}
A.mod.prototype={
$0(){return this.a.bq(this.b)},
$S:0}
A.moe.prototype={
$1(d){B.ay(this.a,!1).aI(d)
return null},
$S:z+48}
A.mmc.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Aufgaben",j="Zeiterfassung",i="Settings",h="\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a",g="Einstellungen",f=this.a,e=f.a.c
if(!e.f){e=e.b.b
x=B.d(new D.e(e).i("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
return A.d5s(E.bWm(B.d(new D.e(e).i("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,l,new A.mkX(f),x),l,!1,!0,l)}switch(e.r.a){case 0:e=A.p64(f)
break
case 1:e=A.p_G(f)
break
case 2:e=A.p3N(f)
break
case 3:e=A.p3M(f)
break
default:e=l}w=new L.jG(e,l)
if(B.X(d,C.a2,y.w).w.a.a<600){e=B.S(d,C.z)
e=e==null?l:e.gS()
v=(e==null?C.y:e).Z(1)>1.5}else v=!1
if(v){e=f.a.c
x=e.r
e=e.ax
u=B.a([],y.T)
for(t=0;t<4;++t){s=F.bJ[t]
r=new D.e(f.a.c.b.b)
q=s.a
u.push(new N.dZ([r.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),r.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",k),r.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",j),r.i(i,h,"\u8a2d\u5b9a",g)][q],new B.c4(I.abr[q],l,l,l,l,l,l,l,l,l,l,l,l,l),l,!0,l))}p=Bd.uU(w,new A.mkY(f),u,!1,O.bn,l,l,new A.mkZ(f),l,new A.ml9(f),x.a,e==null)}else{e=B.d("Stint",l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
x=B.a([],y.f)
for(u=y.E,t=0;t<4;++t){s=F.bJ[t]
r=s.a
q=I.abr[r]
o=new D.e(f.a.c.b.b)
x.push(new E.a1H(new H.aB(s,u),new B.c4(q,l,l,l,l,l,l,l,l,l,l,l,l,l),new B.M([o.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),o.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",k),o.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",j),o.i(i,h,"\u8a2d\u5b9a",g)][r],l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)))}u=f.a.c
p=new E.bVM(x,u.r.a,new A.mlk(f),w,l,e,u.ax==null,l)}e=B.a([],y.cD)
for(x=H.a0(B.a([new B.v(f.x,O.aG),new B.v(f.y,O.bt),new B.v(f.z,O.bt),new B.v(f.Q,O.aG)],y.U),0,y.b),u=J.Q(x.a),x=x.b,r=new H.a1(u,x);r.B();){q=r.c
q=q>=0?new B.v(x+q,u.gG()):B.N(B.a_())
n=q.a
m=q.b
q=f.a.c.b.b
e.push(new E.a9W(m.a,new D.e(q).gkx()[n].a,new B.M(new D.e(q).gkx()[n].b,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),m.b))}f=f.a.c
return E.o9Q(p,f.gqe(),f.cy,e)},
$S:142}
A.mkX.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fh(F.bl)
return null},
$S:0}
A.ml9.prototype={
$1(d){return this.a.bq(F.bJ[d])},
$S:2}
A.mkY.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.c
o.toString
o=E.bC(o)
x=(o==null?$.bz():o).a
o=f.a
w=o.k(0,C.Y)
v=w?x.id:x.db
u=E.CU(x)
t=w||o.k(0,C.B)?1:0
s=E.a9K(u.Jt(o.k(0,C.u)?x.ok:q,t),x,w,!1)
u=F.bJ[f.c]
t=y.p
r=G.C(B.a([B.ne(e.b,new B.bc(17,q,q,q,q,v,q,q,q),q),new E.ur(w,q,5,q)],t),C.h,q,C.b,C.f,3,q,q)
p=p.c
p.toString
p=E.bC(p)
return E.oh(new B.n(I.cqd,B.h(B.a([r,B.d(e.a,q,q,q,q,q,q,q,q,q,(p==null?$.bz():p).c.x.u(v),C.a1,q,q,q,q)],t),C.h,q,C.b,C.f,0,C.c),q),s,new H.aB(u,y.E),q,!1,C.n,q)},
$S:z+49}
A.mkZ.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=B.a([],y.p)
for(x=e.b,w=y.I,v=y.w,u=this.a,t=y.v,s=0;s<4;++s){r=F.bJ[s]
q=new D.e(u.a.c.b.b)
p=r.a
q=[q.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),q.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),q.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),q.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][p]
o=u.c.q(t)
o=o==null?l:o.w.c
if(o==null)o=$.bz()
n=d.q(w).w
m=B.X(d,C.z,v)
m=m==null?l:m.w
m=m==null?l:m.gS()
if(m==null)m=C.y
k.push(new G.bt(C.i.cd(Z.kG(l,new B.bS(q,l,l,C.a3,l,l,l,l,l,l,o.c.x),n,m)+12),C.aa,x[p],l))}return E.biB(H.es(!0,G.C(k,C.h,l,C.b,C.j,2,l,l),!0,!1,C.G,!0,!1),Y.b2)},
$S:z+50}
A.mlk.prototype={
$1(d){return this.a.bq(F.bJ[d])},
$S:2}
A.iwG.prototype={
$2(d,e){var x,w,v,u,t=null,s=E.bC(d),r=(s==null?$.bz():s).c.r,q=this.a.c,p=q.toUpperCase()!==q.toLowerCase()
if(p)x=r
else{s=r.r
x=r.Aj((s==null?12:s)+1,0)}w=p?q.toUpperCase():q
s=B.b6(t,t,t,t,t,t,t,t,t,x,w)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?t:u.gS()
if(Z.kG(t,s,v,u==null?C.y:u)+12<=e.b)return E.nF8(B.d(q,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))
return B.J(t,t,t,new B.n(B1.cp,B.h(B.a([B.d(w,t,t,t,t,t,t,q,t,t,x,t,t,t,t,t),K.E9],y.p),C.k,t,C.b,C.j,4,C.c),t),!1,t,t,t,t,t,!1,t,!1,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)},
$S:9}
A.l0F.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfC().b,u=new A.l0G(w,v),t=new A.l0H(w,v),s=t.$1(C.ag),r=t.$1(C.J),q=x
switch(v.a.a){case 0:break
case 1:q=C.ag
break
case 2:q=C.J
break}return E.o9d(q,new A.l0A(w,v),r,!1,x,new B.m8(v.b.b,x,x),I.dWM,x,new A.l0B(u),new A.l0C(u),M.hU,s,"Stint")},
$S:z+51}
A.l0G.prototype={
$1(d){var x=this.a
return new A.cq_(x.gfC(),new A.l0E(x,this.b),x.f)},
$S:7}
A.l0E.prototype={
$1(d){var x=this.b
new A.l0D(this.a,d,x).$0()
x.V()},
$S:z+52}
A.l0D.prototype={
$0(){var x=this.b
this.a.e=x.j(0,A6.oj)
this.c.c=x.j(0,W.ik)},
$S:0}
A.l0H.prototype={
$1(d){var x=this.b,w=E.oxm(x.r,x.f,d)
if(x.c)return w.lS(W.ik)
if(this.a.e)return w.lS(A6.oj)
return w},
$S:z+53}
A.l0B.prototype={
$1(d){return B.a([A.nJL(this.a)],y.V)},
$S:159}
A.l0C.prototype={
$1(d){return A.nJL(this.a)},
$S:108}
A.l0A.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.X(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.y}else q=new B.c6(q)
q=r.pe(!0,q)
r=this.a
x=B.aA(y.C,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a1(0,new B.cI(C.cV,!u,!1,!1,u,C.aP),new A.l0y(r))}e.toString
return new L.hE(s,B.hI(Bo.E9(new B4.hv(x,e,t),new A.l0z(r)),q),t)},
$S:z+54}
A.l0z.prototype={
$0(){var x=this.a.f.gbe()
return x==null?null:x.ii()},
$S:0}
A.l0y.prototype={
$0(){var x=this.a.f.gbe()
return x==null?null:x.ht()},
$S:0}
A.mAU.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:134}
A.l3q.prototype={
$1(d){return d.gff()===this.a.gff()},
$S:329}
A.hD3.prototype={
$3(d,e,f){var x,w,v,u,t=null,s=e.k(0,C.I),r=e.k(0,C.B),q=this.b,p=E.CU(q),o=this.a,n=o.x,m=r?1:0,l=s?B.A(q.cx,q.e,0.5):t,k=s?0.4:1
if(s)x=q.dx
else x=q.db
w=p.Tj(l,E.qn(q,e),x,k,n/2,m)
m=this.c
v=new X.w(B.a([null,m.at.U],y.ap),e)
k=E.KY(d,v.gds())
x=E.xH(v,w)
q=w.d
l=m.a
u=q==null?l.db:q
u=m.z.PQ(l,u)
m=u
m=B.a([B.bu(o.d,new B.bc(n*0.38,t,t,t,t,q,t,m,t))],y.p)
return new N.bm(k,O.a4,B.b8(E.oh(new B.ac(C.H,t,C.a_,C.m,m,t),x,t,t,!0,C.n,t),n,t),t)},
$S:z+36};(function installTearOffs(){var x=a._instance_0u,w=a.installInstanceTearOff,v=a._instance_1u
var u
x(u=A.cmZ.prototype,"giC","ci",3)
w(u,"gkB",0,0,null,["$1","$0"],["di","kC"],30,0,0)
v(u,"gcoT","coU",18)
v(u=A.bui.prototype,"gkb","d3",44)
x(u,"gir","ht",6)
x(u,"giy","ek",3)
x(u,"glf","ii",3)
x(A.cun.prototype,"giK","m",6)})();(function inheritance(){var x=a.mixinHard,w=a.inheritMany,v=a.inherit
w(B.k,[A.cmU,A.aZM,A.aZs,A.bUV,A.cq_])
w(B.m,[A.cmZ,A.esf,A.cnM,A.bui,A.ehx])
w(B.dX,[A.lh2,A.lh3,A.lgX,A.li7,A.li4,A.lhu,A.ipE,A.mfA,A.mf_,A.me6,A.mem,A.lgH,A.lgE,A.lgp,A.lgm,A.le6,A.lfg,A.lfe,A.lfu,A.js4,A.mrX,A.lSX,A.lSU,A.lSy,A.lSO,A.lTw,A.iCz,A.iCy,A.m7_,A.m5c,A.m67,A.m_g,A.m3k,A.m3d,A.m3f,A.m3g,A.lZ8,A.mi8,A.mmc,A.mkZ,A.iwG,A.l0F,A.l0A])
w(B.dc,[A.lhk,A.lhl,A.lgW,A.lhh,A.lhr,A.lhs,A.lhD,A.lhO,A.lhZ,A.li_,A.li0,A.li1,A.li2,A.li3,A.lht,A.ipF,A.ipB,A.meh,A.krZ,A.lgO,A.lgN,A.lgK,A.lgx,A.lgw,A.lgq,A.lgr,A.lfQ,A.lfN,A.lg6,A.lg2,A.lg8,A.le5,A.le8,A.le9,A.lfV,A.lfG,A.lff,A.leV,A.leQ,A.leW,A.leP,A.leX,A.leO,A.leY,A.leL,A.leZ,A.leA,A.lf_,A.lez,A.lf0,A.ley,A.lfA,A.lfm,A.lfz,A.lfn,A.js2,A.js5,A.js3,A.ll4,A.lST,A.lSx,A.lSw,A.lSC,A.lSB,A.lSS,A.lSJ,A.lSK,A.lSL,A.lSN,A.lSM,A.lTl,A.lTm,A.lTn,A.iCA,A.iCv,A.iCw,A.iCx,A.m5d,A.m5e,A.m7t,A.lZc,A.lZb,A.lZd,A.m3c,A.m3o,A.m3n,A.m3j,A.m3l,A.m3m,A.m3b,A.m3e,A.lZ9,A.lZt,A.mnW,A.mmI,A.mmH,A.mmJ,A.mmF,A.mnB,A.moy,A.moe,A.ml9,A.mkY,A.mlk,A.l0G,A.l0E,A.l0H,A.l0B,A.l0C,A.mAU,A.l3q,A.hD3])
w(B.dW,[A.lh8,A.lh9,A.lgT,A.lhe,A.lhq,A.ipG,A.ipA,A.ipC,A.ipD,A.mfC,A.mfX,A.lfK,A.lfD,A.lgf,A.lg7,A.lg1,A.lea,A.leb,A.lec,A.lg0,A.lfH,A.lfh,A.lfv,A.lfw,A.lSW,A.lSY,A.lSV,A.lSD,A.lSA,A.lSE,A.lSQ,A.lSR,A.lSI,A.lSH,A.lSG,A.lSF,A.lTe,A.lTd,A.lTc,A.m7Q,A.m5B,A.m5M,A.m5X,A.m3h,A.m3i,A.lZu,A.mmG,A.mmK,A.mmL,A.mmM,A.mod,A.mkX,A.l0D,A.l0z,A.l0y])
w(B.i,[A.c0I,A.dVo,A.c8u,A.dtO,A.et7,A.a2i,A.Kx,A.d4V,A.d5J])
v(A.cmQ,B.h9)
v(A.cun,E.aPA)
v(A.emM,A.cun)
v(A.emB,E.N9)
v(A.eip,B.e1)
v(A.ehy,E.b3Z)
x(A.cun,L.R3)})()
B.cF(b.typeUniverse,JSON.parse('{"cmU":{"k":[],"b":[]},"aZM":{"k":[],"b":[]},"aZs":{"k":[],"b":[]},"cnM":{"m":["aZs"]},"bui":{"m":["cq_"]},"Kx":{"i":[],"b":[]},"bUV":{"k":[],"b":[]},"cq_":{"k":[],"b":[]},"cmZ":{"m":["cmU"]},"c0I":{"i":[],"b":[]},"dVo":{"i":[],"b":[]},"esf":{"m":["aZM"]},"c8u":{"i":[],"b":[]},"emM":{"aPA":["by"],"kp":["by"],"Y":[],"kp.R":"by"},"emB":{"N9":["by"],"cG":["by"]},"dtO":{"i":[],"b":[]},"et7":{"i":[],"b":[]},"a2i":{"i":[],"b":[]},"ehx":{"m":["bUV"]},"eip":{"e1":["FP"],"e1.T":"FP"},"ehy":{"FP":[]},"d4V":{"i":[],"b":[]},"d5J":{"i":[],"b":[]}}'))
var y=(function rtii(){var x=B.L
return{m:x("cC<t>"),h:x("eY"),k:x("aZ"),I:x("e8"),J:x("o<fN>"),R:x("o<fy>"),B:x("o<dA>"),c:x("o<c0>"),T:x("o<dZ>"),U:x("o<+(dR<m<k>>,jF)>"),r:x("o<+act,label(~(),l)>"),V:x("o<da<@>>"),s:x("o<l>"),u:x("o<I2>"),z:x("o<VX>"),_:x("o<N9<by>>"),W:x("o<QY>"),f:x("o<a1H>"),A:x("o<Ki>"),j:x("o<Kj<er>>"),L:x("o<Kj<ep>>"),P:x("o<q7<eY>>"),Q:x("o<q7<rz>>"),Y:x("o<q7<ef>>"),o:x("o<q7<l>>"),a:x("o<q7<e2>>"),cz:x("o<q7<e0>>"),b9:x("o<q7<t>>"),aN:x("o<W2<l>>"),d:x("o<a1M>"),aj:x("o<a9U>"),cD:x("o<a9W>"),S:x("o<fM>"),p:x("o<b>"),ap:x("o<bj?>"),n:x("dA"),bs:x("aq<fr>"),cl:x("aq<m<k>>"),cd:x("aq<cnM>"),t:x("aq<bui>"),w:x("eZ"),K:x("a8"),aw:x("er"),by:x("rz"),b:x("+(dR<m<k>>,jF)"),F:x("+act,label(~(),l)"),a5:x("+date,end,id,note,project,start(aZ,x,l,+(l,l,l,l),l,x)"),C:x("hd"),X:x("ef"),N:x("l"),ch:x("I2"),cr:x("FP"),cy:x("Kj<er>"),Z:x("Kj<ep>"),D:x("q7<eY>"),aB:x("q7<rz>"),aq:x("q7<ef>"),c9:x("q7<l>"),g:x("q7<e2>"),bD:x("q7<e0>"),db:x("q7<t>"),a2:x("W2<l>"),G:x("by"),cC:x("ep"),cL:x("e2"),b3:x("e0"),be:x("br<t>"),E:x("aB<wa>"),O:x("aB<l>"),cb:x("aB<l?>"),l:x("b"),x:x("aE<f?>"),as:x("aE<D?>"),e:x("aE<aH?>"),v:x("bmU"),y:x("y"),i:x("t"),q:x("x"),d1:x("f?"),cM:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
I.cof=new B.ak(3,0,15,0)
I.cqd=new B.K(1,7,1,7)
I.dlo=new B.j(58116,"Lucide","lucide_icons_flutter",!1)
I.dE6=new B.c4(Ai.m5,24,null,null,null,null,null,null,null,null,null,null,null,B0.p5)
I.dFs=new B.c4(Ap.ps,24,null,null,null,null,null,null,null,null,null,null,null,Aa.b5B)
I.abr=x([Be.aaD,Ai.m5,Ap.ps,B2.Gg],B.L("o<j>"))
I.bkA=new A.eip()
I.dWM=x([I.bkA],B.L("o<e1<@>>"))
I.dYG=x([],y.r)
I.eZ1=new B.u(null,56,null,null)
I.ahc=new E.aPy(null,16,null)
I.e1Z=x([I.ahc,I.ahc,I.ahc],y.p)
I.ces=new B.c3(C.w,C.b,C.j,C.k,null,C.c,null,12,I.e1Z,null)
I.f3B=new E.bVV(I.ces,null,!1,null)
I.flU=new H.aB("today-feed-group",y.O)
I.fvf=new E.ciS(1,"toggle")
I.fwc=new A.cmQ(0,"done")
I.fwf=new A.cmQ(1,"move")
I.fwi=new A.cmQ(2,"delete")})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pJm","oDu",()=>{var w=E.oy1(),v=N.nzt("packages/lucide_icons_flutter/Lucide")
v.SG($.Ys().i7("packages/lucide_icons_flutter/assets/lucide.ttf"))
return B.A_(B.a([w,v.tm()],B.L("o<b4<~>>")),y.H)})
x($,"pIw","oCH",()=>{var w,v,u,t,s=B.a([],B.L("o<p0>"))
for(w=$.nPD(),v=w.length,u=0;u<w.length;w.length===v||(0,B.F)(w),++u){t=w[u]
s.push(L.wB(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["d7+maoUUaa2GRD/vdTJmMGve5oc="]=a.current})($__dart_deferred_initializers__);