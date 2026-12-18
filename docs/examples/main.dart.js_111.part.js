((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
nVZ(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.dn([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
oIi(d,e,f){var x
A:{if(D.cc===d||D.oG===d){x=e-f
break A}if(D.tZ===d){x=e-0.5857864376269049*f
break A}if(D.ae9===d||D.aea===d){x=e
break A}if(D.aeb===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
nkq(d,e){var x,w=B.mB(d,e,0.3333333333333333)
w.toString
x=B.mB(d,e,0.6666666666666666)
x.toString
return new B.dn([d,w,x,e])},
nSK(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
for(x=0;x<f;){w=x*n
v=d.$1(w)
u=d.$1(w)
w=e.$1(w)
t=w.a
w=w.b
s=u.a
u=u.b;++x
r=x*n
q=d.$1(r)
p=e.$1(r)
o=p.a
p=p.b
l.push(new B.dn([v,new B.p(s+t*m,u+w*m),new B.p(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
njw(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.nSK(new A.m5A(),new A.m5B(),2)
case 5:return A.nSK(new A.m5C(),new A.m5D(),2)
case 1:return D.dTS
case 2:return B.a([A.nkq(C.kc,C.dj)],y.e)
case 3:return B.a([A.nkq(C.kc,G.A1),A.nkq(G.A1,C.dj)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.cH(x)))
v=new A.m5E()
u=B.a([C.kc],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.p(v.$2(1-(t-1)/x,e),r))
u.push(new B.p(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mB(s,p,0.3333333333333333)
o.toString
n=B.mB(s,p,0.6666666666666666)
n.toString
x.push(new B.dn([s,o,n,p]))}return x}},
oOU(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aL(d,y.S)
for(x=y.e;f.length<8;){for(w=0,v=-1,u=0;u<f.length;++u){t=f[u].a
s=t[3]
t=t[0]
r=s.a-t.a
t=s.b-t.b
q=Math.sqrt(r*r+t*t)
if(q>v+1e-9){v=q
w=u}}t=f[w].a
p=t[0]
o=t[1]
n=t[2]
m=t[3]
t=o.a
s=o.b
r=(p.a+t)/2
l=(p.b+s)/2
k=n.a
j=n.b
t=(t+k)/2
s=(s+j)/2
k=(k+m.a)/2
j=(j+m.b)/2
i=(r+t)/2
h=(l+s)/2
t=(t+k)/2
s=(s+j)/2
g=new B.p((i+t)/2,(h+s)/2)
C.d.lz(f,w)
C.d.a1E(f,w,B.a([new B.dn([p,new B.p(r,l),new B.p(i,h),g]),new B.dn([g,new B.p(t,s),new B.p(k,j),m])],x))}return f},
nWk(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.eF(8,D.eH6,!1,y.S)
for(x=y.e,w=J.cw(d),v=0;v<6;++v){u=D.UX[v]
t=w.v(d,u.a)
if(t===0)continue
s=A.oOU(A.njw(u,e,f))
r=B.a([],x)
for(q=0;q<8;++q){p=h[q].a
o=p[0]
n=s[q].a
m=n[0]
l=p[1]
k=n[1]
j=p[2]
i=n[2]
p=p[3]
n=n[3]
r.push(new B.dn([new B.p(o.a+m.a*t,o.b+m.b*t),new B.p(l.a+k.a*t,l.b+k.b*t),new B.p(j.a+i.a*t,j.b+i.b*t),new B.p(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
m9V(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.UX[x]===d?1:0)
return w},
nkp(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cw(d),w=J.cw(e),v=0;v<x.gag(d);++v)u.push(x.v(d,v)+(w.v(e,v)-x.v(d,v))*f)
return u},
aa5(d){var x,w,v
for(x=J.cw(d),w=0,v=1;v<x.gag(d);++v)if(x.v(d,v)>x.v(d,w))w=v
return D.UX[w]},
ewy(d){var x,w,v,u=A.aa5(d).a
for(x=J.cw(d),w=0;w<x.gag(d);++w){v=x.v(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
rJ(d,e,f,g,h){var x=null
return new A.mk(h,x,d,f,e?D.b_C:D.Dn,x,x,x,0,g)},
Tt(d){var x,w,v,u=null
A:{if(d instanceof A.mk){x=d
break A}if(d instanceof B.cj){w=d.a
v=d.b
x=A.rJ(v,!1,u,w,D.cc)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.rJ(v,!1,u,w,D.oG)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.rJ(v,!1,u,w,D.tZ)
break A}if(d instanceof B.lk){w=d.a
x=A.rJ(C.bo,!0,u,w,D.cc)
break A}x=u
break A}return x},
nGY(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.nkp(d.gabX(),e.gabX(),f)
if(d.garw()||e.garw()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.nkp(d.axL(v),e.axL(v),f))
u=C.d.cK(w,new A.h4A())
t=B.fp(d.a,e.a,f)
s=A.aa5(x)
r=A.aa5(w[0])
q=A.aa5(w[1])
p=A.aa5(w[2])
o=A.aa5(w[3])
n=B.q4(d.d,e.d,f)
n.toString
m=A.nVZ(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bn(l,e.e,f)
else l=f<0.5?l:e.e
k=A.ewy(x)
if(u)w=null
j=B.oS(d.x,e.x,f)
i=B.bn(d.y,e.y,f)
i.toString
return new A.mk(s,new A.cXr(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.fp(d.a,e.a,f)
t=A.aa5(x)
s=B.q4(d.d,e.d,f)
s.toString
r=A.nVZ(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bn(q,e.e,f)
else q=f<0.5?q:e.e
p=A.ewy(x)
o=B.oS(d.x,e.x,f)
n=B.bn(d.y,e.y,f)
n.toString
return new A.mk(t,null,s,q,r,p,null,o,n,w)},
opR(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bv(d[x],e[x]))return!1
return!0},
LH:function LH(d,e){this.a=d
this.b=e},
m5A:function m5A(){},
m5B:function m5B(){},
m5C:function m5C(){},
m5D:function m5D(){},
m5E:function m5E(){},
cXr:function cXr(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
h4J:function h4J(){},
mk:function mk(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.a=m},
h4F:function h4F(){},
h4A:function h4A(){},
h4E:function h4E(){},
h4B:function h4B(d,e){this.a=d
this.b=e},
h4D:function h4D(d,e,f){this.a=d
this.b=e
this.c=f},
h4C:function h4C(d,e){this.a=d
this.b=e},
h4z:function h4z(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
h4G:function h4G(){},
lx:function lx(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
h4H:function h4H(d){this.a=d},
h4I:function h4I(){},
dU0:function dU0(){},
dU1:function dU1(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[300],A)
D=c[881]
E=c[599]
G=c[921]
H=c[333]
F=c[382]
A.LH.prototype={
aa(){return"RawCornerStyle."+this.b}}
A.cXr.prototype={
gau6(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gaT(d){return C.d.cK(this.gau6(),new A.h4J())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.cXr&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga7(d){var x=this
return B.aH(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
lM(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.aD(s,", ")+")"},
N(d){return this.lM()}}
A.mk.prototype={
gzW(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gabX(){var x=this.r
return x==null?A.m9V(this.b):x},
garw(){if(this.w==null){var x=this.c
x=x==null?null:x.gaT(0)
x=x===!1}else x=!0
return x},
axL(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gau6()[d]
if(w!=null)return A.m9V(w)
return this.gabX()},
ga9E(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.cc){w=x.c
w=w==null?null:C.d.cK(w.gau6(),new A.h4F())
w=w!==!1}return w},
aCK(d,e){var x=this,w=x.x
return new A.mk(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.H:w).E(0,d),Math.max(x.y,e),x.a)},
pW(d){return this.aCK(d,0)},
geP(){var x=this.a.ghD()
return new B.K(x,x,x,x)},
a_(d){var x,w=this,v=w.a.a_(d),u=w.d.bp(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bp(0,d)
return new A.mk(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
adm(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.Dn
return new A.mk(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
b7(d){var x=null
return this.adm(x,x,x,d,x)},
jf(d){var x=null
return this.adm(d,x,x,x,x)},
azR(d,e){return this.adm(d,e,null,null,null)},
jE(d,e){var x=A.Tt(d)
if(x!=null)return A.nGY(x,this,e)
return this.rS(d,e)},
jL(d,e){var x=A.Tt(d)
if(x!=null)return A.nGY(this,x,e)
return this.rT(d,e)},
b4n(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a1(a4),a1=d.x,a2=a1==null?null:a1.a1(a4)
if(a2==null)a2=C.H
x=a3.au(-a5)
w=new A.h4E()
v=new A.h4C(new A.h4B(d,w),new A.h4D(d,Math.max(x.gaG()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.D
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.garw()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.axL(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.eF(4,d.gabX(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].rm(0,C.as)
o=g[1].rm(0,C.as)
f=g[2].rm(0,C.as)
e=B.rH(x,g[3].rm(0,C.as),f,a1,o).E4()
return new B.bz(x,B.a([new B.aj(e.e,e.f),new B.aj(e.r,e.w),new B.aj(e.x,e.y),new B.aj(e.z,e.Q)],y.K),m)},
YK(d,e,f){var x=this.b4n(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.rH(x.a,w[3],t,v,u)},
cgd(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.p(e,d),new B.p(a0,d),new B.p(a0,a1),new B.p(e,a1)],y.g)
a1=$.B()
e=B.a([],y.v)
x=new B.ab(a1.r,C.P,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.h4z(a2,v,s,r)
p=q.$1(C.kc)
u=p.a
t=p.b
if(v===0){u=new B.bp(u,t)
e.push(u)
t=x.f
if(t!=null)u.bE(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.am(u,t)
e.push(u)
t=x.f
if(t!=null)u.bE(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.njw(a1,s,r):A.nWk(w,s,r)
else{n=a5[v]
o=A.ewy(n)==null?A.njw(A.aa5(n),s,r):A.nWk(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.H)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.o4(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bE(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.K(new B.dc())
return x},
AI(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.ga9E()){x=new B.ab($.B().r,C.P,null,null,B.a([],y.v))
x.K(new B.eD(p.YK(d,e,f)))
return x}x=$.o83()
B.nd(p)
w=x.a.get(p)
if(w==null){w=B.az(y.z,y.i)
x.a2(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bz(new B.E(v,t),e,f)
r=w.v(0,s)
if(r==null){if(w.gag(w)>=8)w.bY(0)
q=p.b4n(new B.y(0,0,0+v,0+t),e,f)
r=p.cgd(q.a,q.b,q.c)
w.a2(0,s,r)}return r.bL(new B.p(x,u))},
cu(d,e){return this.AI(d,e,0)},
hP(d){return this.cu(d,null)},
fV(d,e){return this.AI(d,e,this.a.ghD())},
lX(d){return this.fV(d,null)},
goU(){return!0},
m1(d,e,f,g){if(this.ga9E())d.cb(this.YK(e,g,0),f)
else d.ab(this.AI(e,g,0),f)},
uA(d,e,f){return this.m1(d,e,f,null)},
ft(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b_)return
x=t.b
if(x===0){if(u.ga9E())d.cb(u.YK(e,f,0),t.kZ())
else d.ab(u.AI(e,f,0),t.kZ())
return}if(u.ga9E()){x=u.YK(e,f,-t.guQ())
w=u.YK(e,f,t.ghD())
$.B()
v=B.F()
v.r=t.a.gt()
d.wf(x,w,v)
return}d.ab(u.AI(e,f,-(x*t.d)/2),t.kZ())},
J(d,e){return this.ft(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.mk&&e.a.i(0,x.a)&&e.b===x.b&&J.G(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.bv(e.r,x.r)&&A.opR(e.w,x.w)&&J.G(e.x,x.x)&&e.y===x.y},
ga7(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.d2(v)
x=w.w
if(x==null)x=null
else x=B.d2(new B.q8(x,new A.h4G(),B.aN(x).l("q8<1,a8?>")))
return B.aH(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gzW())x="full"
else{w=u.d
x=t.length===0?w.N(0):w.N(0)+", full at "+C.d.aD(t,", ")}t=u.c
v=t==null||t.gaT(0)?"":" "+t.lM()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.N(0)+")"}}
A.lx.prototype={
hJ(d){var x,w=this
switch(d.a){case 0:x=0
break
case 1:x=w.b
break
case 2:x=w.c
break
case 3:x=w.d
break
case 4:x=w.e
break
case 5:x=w.f
break
case 6:x=1/0
break
default:x=null}return x},
bbX(d,e){var x,w,v,u=this,t=null,s=d===E.bb
if(s||d===E.b5)x=C.bo
else{x=u.hJ(d)
x=B.fo(new B.aj(x,x))}w=s?D.b_C:D.Dn
v=s?u.r:t
return new A.mk(u.a,t,x,v,w,u.w,t,t,0,e)},
CZ(d){return this.bbX(d,C.p)},
ayI(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.b5
x=d.b
if(x==null)x=E.b5
w=d.c
if(w==null)w=E.b5
v=d.d
if(v==null)v=E.b5
if(i===x&&x===w&&w===v)return k.bbX(i,e)
u=new A.h4H(k)
t=new A.h4I()
s=C.d.k(B.a([i,x,w,v],y.U),E.bb)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.mk(k.a,j,new H.ip(r,q,p,u),l,new B.dn([o,n,m,t]),k.w,j,j,0,e)},
oz(d){return this.ayI(d,C.p)},
r8(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.lx(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
IA(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.lx(v,u,t,s,r,q,x.r,w)},
bcZ(d){var x=null
return this.IA(x,d,x,x,x,x)},
bd9(d){var x=null
return this.IA(x,x,x,x,d,x)},
bd4(d){var x=null
return this.IA(x,x,x,d,x,x)},
bd2(d){var x=null
return this.IA(x,x,d,x,x,x)},
bcY(d){var x=null
return this.IA(d,x,x,x,x,x)},
bdb(d){var x=null
return this.IA(x,x,x,x,x,d)},
adn(d,e,f,g,h){return this.IA(d,e,f,g,h,null)},
a0e(d,e,f,g){return this.IA(null,d,e,f,g,null)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.lx&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bv(e.w,w.w)
else x=!0
return x},
ga7(d){var x=this,w=x.w
if(w==null)w=null
else w=B.d2(w)
return B.aH(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.dU0.prototype={}
A.dU1.prototype={}
var z=a.updateTypes(["A(LH?)","aj(m8)","r(m8)"])
A.m5A.prototype={
$1(d){return new B.p(1-Math.sin(d),1-Math.cos(d))},
$S:242}
A.m5B.prototype={
$1(d){return new B.p(-Math.cos(d),Math.sin(d))},
$S:242}
A.m5C.prototype={
$1(d){return new B.p(Math.cos(d),Math.sin(d))},
$S:242}
A.m5D.prototype={
$1(d){return new B.p(-Math.sin(d),Math.cos(d))},
$S:242}
A.m5E.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cl(e*d)/e},
$S:15}
A.h4J.prototype={
$1(d){return d==null},
$S:z+0}
A.h4F.prototype={
$1(d){return d==null||d===D.cc},
$S:z+0}
A.h4A.prototype={
$1(d){return A.ewy(d)==null},
$S:1626}
A.h4E.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cw(d),w=0,v=0;v<6;++v){u=D.UX[v]
t=x.v(d,u.a)
if(t!==0)w+=t*A.oIi(u,e,f)}return w},
$S:725}
A.h4B.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:725}
A.h4D.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.f7(this.c.$3(d,x,e)),0))},
$S:1628}
A.h4C.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.aj(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.G(g,0,1)
if(g===0)return w
x=this.b
x=B.a_u(w,new B.aj(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1629}
A.h4z.prototype={
$1(d){var x=this,w=x.b
return x.a[w].av(0,D.e01[w].bp(0,d.a*x.c)).av(0,D.dNN[w].bp(0,d.b*x.d))},
$S:297}
A.h4G.prototype={
$1(d){return d},
$S:413}
A.h4H.prototype={
$1(d){var x
if(d===E.b5||d===E.bb)x=C.as
else{x=this.a.hJ(d)
x=new B.aj(x,x)}return x},
$S:z+1}
A.h4I.prototype={
$1(d){return d===E.bb?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.LH,B.fv)
v(B.d8,[A.m5A,A.m5B,A.m5C,A.m5D,A.h4J,A.h4F,A.h4A,A.h4E,A.h4B,A.h4C,A.h4z,A.h4G,A.h4H,A.h4I])
v(B.dV,[A.m5E,A.h4D])
v(B.a8,[A.dU1,A.dU0])
w(A.cXr,A.dU1)
w(A.mk,B.d0)
w(A.lx,A.dU0)
x(A.dU0,B.bu)
x(A.dU1,B.bu)})()
B.cz(b.typeUniverse,JSON.parse('{"mk":{"d0":[],"eR":[]}}'))
var y=(function rtii(){var x=B.L
return{_:x("pF"),b:x("o<W<r>>"),g:x("o<p>"),v:x("o<ep>"),K:x("o<aj>"),U:x("o<m8>"),e:x("o<+(p,p,p,p)>"),s:x("o<l>"),n:x("o<r>"),m:x("o<LH?>"),H:x("W<r>"),i:x("js"),z:x("+(E,n2?,r)"),S:x("+(p,p,p,p)"),Q:x("rO")}})();(function constants(){var x=a.makeConstList
D.tZ=new A.LH(2,"bevel")
D.cc=new A.LH(0,"round")
D.Dn=new B.dn([0,0,0,0])
D.dNN=x([C.kc,C.dj,F.Mg,F.o0],y.g)
D.oG=new A.LH(1,"continuous")
D.ae9=new A.LH(3,"notch")
D.aea=new A.LH(4,"step")
D.aeb=new A.LH(5,"concave")
D.UX=x([D.cc,D.oG,D.tZ,D.ae9,D.aea,D.aeb],B.L("o<LH>"))
D.eju=new B.p(0.72,0)
D.ejX=new B.p(0.44,0)
D.aTt=new B.p(0.22,0.22)
D.eGZ=new B.dn([C.kc,D.eju,D.ejX,D.aTt])
D.eiA=new B.p(0,0.44)
D.eiU=new B.p(0,0.72)
D.eH0=new B.dn([D.aTt,D.eiA,D.eiU,C.dj])
D.dTS=x([D.eGZ,D.eH0],y.e)
D.e01=x([C.dj,F.Mg,F.o0,C.kc],y.g)
D.tY=new A.lx(D.cc,4,8,12,16,28,null,null)
D.b_C=new B.dn([1,1,1,1])
D.eH6=new B.dn([C.J,C.J,C.J,C.J])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pb1","o83",()=>B.q9("RawCornerBorder paths"))})()};
(a=>{a["1Lz4kqM9U8R6Kd01Z93sIU2GxPs="]=a.current})($__dart_deferred_initializers__);