((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
nTL(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.dI([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
oFU(d,e,f){var x
A:{if(D.cb===d||D.oF===d){x=e-f
break A}if(D.tW===d){x=e-0.5857864376269049*f
break A}if(D.adP===d||D.adQ===d){x=e
break A}if(D.adR===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
nii(d,e){var x,w=B.mA(d,e,0.3333333333333333)
w.toString
x=B.mA(d,e,0.6666666666666666)
x.toString
return new B.dI([d,w,x,e])},
nQw(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.dI([v,new B.p(s+t*m,u+w*m),new B.p(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
nhq(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.nQw(new A.m3O(),new A.m3P(),2)
case 5:return A.nQw(new A.m3Q(),new A.m3R(),2)
case 1:return D.dT8
case 2:return B.a([A.nii(C.kb,C.dk)],y.e)
case 3:return B.a([A.nii(C.kb,G.zY),A.nii(G.zY,C.dk)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.cG(x)))
v=new A.m3S()
u=B.a([C.kb],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.p(v.$2(1-(t-1)/x,e),r))
u.push(new B.p(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mA(s,p,0.3333333333333333)
o.toString
n=B.mA(s,p,0.6666666666666666)
n.toString
x.push(new B.dI([s,o,n,p]))}return x}},
oMu(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aL(d,y.S)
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
C.d.a1y(f,w,B.a([new B.dI([p,new B.p(r,l),new B.p(i,h),g]),new B.dI([g,new B.p(t,s),new B.p(k,j),m])],x))}return f},
nU6(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.eE(8,D.eGc,!1,y.S)
for(x=y.e,w=J.cv(d),v=0;v<6;++v){u=D.UO[v]
t=w.v(d,u.a)
if(t===0)continue
s=A.oMu(A.nhq(u,e,f))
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
r.push(new B.dI([new B.p(o.a+m.a*t,o.b+m.b*t),new B.p(l.a+k.a*t,l.b+k.b*t),new B.p(j.a+i.a*t,j.b+i.b*t),new B.p(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
m82(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.UO[x]===d?1:0)
return w},
nih(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cv(d),w=J.cv(e),v=0;v<x.gaf(d);++v)u.push(x.v(d,v)+(w.v(e,v)-x.v(d,v))*f)
return u},
a9O(d){var x,w,v
for(x=J.cv(d),w=0,v=1;v<x.gaf(d);++v)if(x.v(d,v)>x.v(d,w))w=v
return D.UO[w]},
evk(d){var x,w,v,u=A.a9O(d).a
for(x=J.cv(d),w=0;w<x.gaf(d);++w){v=x.v(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
rI(d,e,f,g,h){var x=null
return new A.mk(h,x,d,f,e?D.b_d:D.Dk,x,x,x,0,g)},
Tp(d){var x,w,v,u=null
A:{if(d instanceof A.mk){x=d
break A}if(d instanceof B.ci){w=d.a
v=d.b
x=A.rI(v,!1,u,w,D.cb)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.rI(v,!1,u,w,D.oF)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.rI(v,!1,u,w,D.tW)
break A}if(d instanceof B.ll){w=d.a
x=A.rI(C.bo,!0,u,w,D.cb)
break A}x=u
break A}return x},
nEK(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.nih(d.gabP(),e.gabP(),f)
if(d.gark()||e.gark()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.nih(d.axv(v),e.axv(v),f))
u=C.d.cJ(w,new A.h3e())
t=B.fp(d.a,e.a,f)
s=A.a9O(x)
r=A.a9O(w[0])
q=A.a9O(w[1])
p=A.a9O(w[2])
o=A.a9O(w[3])
n=B.q3(d.d,e.d,f)
n.toString
m=A.nTL(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bm(l,e.e,f)
else l=f<0.5?l:e.e
k=A.evk(x)
if(u)w=null
j=B.oS(d.x,e.x,f)
i=B.bm(d.y,e.y,f)
i.toString
return new A.mk(s,new A.cWq(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.fp(d.a,e.a,f)
t=A.a9O(x)
s=B.q3(d.d,e.d,f)
s.toString
r=A.nTL(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bm(q,e.e,f)
else q=f<0.5?q:e.e
p=A.evk(x)
o=B.oS(d.x,e.x,f)
n=B.bm(d.y,e.y,f)
n.toString
return new A.mk(t,null,s,q,r,p,null,o,n,w)},
onu(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bu(d[x],e[x]))return!1
return!0},
LD:function LD(d,e){this.a=d
this.b=e},
m3O:function m3O(){},
m3P:function m3P(){},
m3Q:function m3Q(){},
m3R:function m3R(){},
m3S:function m3S(){},
cWq:function cWq(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
h3n:function h3n(){},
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
h3j:function h3j(){},
h3e:function h3e(){},
h3i:function h3i(){},
h3f:function h3f(d,e){this.a=d
this.b=e},
h3h:function h3h(d,e,f){this.a=d
this.b=e
this.c=f},
h3g:function h3g(d,e){this.a=d
this.b=e},
h3d:function h3d(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
h3k:function h3k(){},
ly:function ly(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
h3l:function h3l(d){this.a=d},
h3m:function h3m(){},
dT5:function dT5(){},
dT6:function dT6(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[299],A)
D=c[880]
E=c[598]
G=c[920]
H=c[332]
F=c[381]
A.LD.prototype={
aa(){return"RawCornerStyle."+this.b}}
A.cWq.prototype={
gatQ(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gaR(d){return C.d.cJ(this.gatQ(),new A.h3n())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.cWq&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga7(d){var x=this
return B.aJ(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
lJ(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.aC(s,", ")+")"},
N(d){return this.lJ()}}
A.mk.prototype={
gA0(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gabP(){var x=this.r
return x==null?A.m82(this.b):x},
gark(){if(this.w==null){var x=this.c
x=x==null?null:x.gaR(0)
x=x===!1}else x=!0
return x},
axv(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gatQ()[d]
if(w!=null)return A.m82(w)
return this.gabP()},
ga9w(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.cb){w=x.c
w=w==null?null:C.d.cJ(w.gatQ(),new A.h3j())
w=w!==!1}return w},
aCt(d,e){var x=this,w=x.x
return new A.mk(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.H:w).E(0,d),Math.max(x.y,e),x.a)},
pS(d){return this.aCt(d,0)},
geO(){var x=this.a.ghB()
return new B.K(x,x,x,x)},
Z(d){var x,w=this,v=w.a.Z(d),u=w.d.bo(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bo(0,d)
return new A.mk(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
ade(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.Dk
return new A.mk(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
b7(d){var x=null
return this.ade(x,x,x,d,x)},
jf(d){var x=null
return this.ade(d,x,x,x,x)},
azA(d,e){return this.ade(d,e,null,null,null)},
jF(d,e){var x=A.Tp(d)
if(x!=null)return A.nEK(x,this,e)
return this.rP(d,e)},
jM(d,e){var x=A.Tp(d)
if(x!=null)return A.nEK(this,x,e)
return this.rQ(d,e)},
b3S(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a_(a4),a1=d.x,a2=a1==null?null:a1.a_(a4)
if(a2==null)a2=C.H
x=a3.au(-a5)
w=new A.h3i()
v=new A.h3g(new A.h3f(d,w),new A.h3h(d,Math.max(x.gaF()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.D
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gark()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.axv(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.eE(4,d.gabP(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].rg(0,C.as)
o=g[1].rg(0,C.as)
f=g[2].rg(0,C.as)
e=B.rG(x,g[3].rg(0,C.as),f,a1,o).E9()
return new B.bC(x,B.a([new B.aj(e.e,e.f),new B.aj(e.r,e.w),new B.aj(e.x,e.y),new B.aj(e.z,e.Q)],y.K),m)},
YF(d,e,f){var x=this.b3S(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.rG(x.a,w[3],t,v,u)},
cfB(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.p(e,d),new B.p(a0,d),new B.p(a0,a1),new B.p(e,a1)],y.g)
a1=$.B()
e=B.a([],y.v)
x=new B.ab(a1.r,C.P,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.h3d(a2,v,s,r)
p=q.$1(C.kb)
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
x.e=null}if(d)o=a0?A.nhq(a1,s,r):A.nU6(w,s,r)
else{n=a5[v]
o=A.evk(n)==null?A.nhq(A.a9O(n),s,r):A.nU6(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.H)(o),++m){t=o[m].a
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
AN(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.ga9w()){x=new B.ab($.B().r,C.P,null,null,B.a([],y.v))
x.K(new B.eA(p.YF(d,e,f)))
return x}x=$.o5P()
B.nO(p)
w=x.a.get(p)
if(w==null){w=B.az(y.z,y.i)
x.a0(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bC(new B.E(v,t),e,f)
r=w.v(0,s)
if(r==null){if(w.gaf(w)>=8)w.bY(0)
q=p.b3S(new B.y(0,0,0+v,0+t),e,f)
r=p.cfB(q.a,q.b,q.c)
w.a0(0,s,r)}return r.bK(new B.p(x,u))},
ct(d,e){return this.AN(d,e,0)},
hK(d){return this.ct(d,null)},
fV(d,e){return this.AN(d,e,this.a.ghB())},
lV(d){return this.fV(d,null)},
goP(){return!0},
m_(d,e,f,g){if(this.ga9w())d.c8(this.YF(e,g,0),f)
else d.ab(this.AN(e,g,0),f)},
ux(d,e,f){return this.m_(d,e,f,null)},
ft(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b_)return
x=t.b
if(x===0){if(u.ga9w())d.c8(u.YF(e,f,0),t.kZ())
else d.ab(u.AN(e,f,0),t.kZ())
return}if(u.ga9w()){x=u.YF(e,f,-t.guN())
w=u.YF(e,f,t.ghB())
$.B()
v=B.F()
v.r=t.a.gt()
d.wk(x,w,v)
return}d.ab(u.AN(e,f,-(x*t.d)/2),t.kZ())},
J(d,e){return this.ft(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.mk&&e.a.i(0,x.a)&&e.b===x.b&&J.G(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.bu(e.r,x.r)&&A.onu(e.w,x.w)&&J.G(e.x,x.x)&&e.y===x.y},
ga7(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.d1(v)
x=w.w
if(x==null)x=null
else x=B.d1(new B.q7(x,new A.h3k(),B.aM(x).l("q7<1,a8?>")))
return B.aJ(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gA0())x="full"
else{w=u.d
x=t.length===0?w.N(0):w.N(0)+", full at "+C.d.aC(t,", ")}t=u.c
v=t==null||t.gaR(0)?"":" "+t.lJ()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.N(0)+")"}}
A.ly.prototype={
hG(d){var x,w=this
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
bbs(d,e){var x,w,v,u=this,t=null,s=d===E.bb
if(s||d===E.b5)x=C.bo
else{x=u.hG(d)
x=B.fo(new B.aj(x,x))}w=s?D.b_d:D.Dk
v=s?u.r:t
return new A.mk(u.a,t,x,v,w,u.w,t,t,0,e)},
D6(d){return this.bbs(d,C.p)},
ays(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.b5
x=d.b
if(x==null)x=E.b5
w=d.c
if(w==null)w=E.b5
v=d.d
if(v==null)v=E.b5
if(i===x&&x===w&&w===v)return k.bbs(i,e)
u=new A.h3l(k)
t=new A.h3m()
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
return new A.mk(k.a,j,new H.ip(r,q,p,u),l,new B.dI([o,n,m,t]),k.w,j,j,0,e)},
ou(d){return this.ays(d,C.p)},
r2(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.ly(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
ID(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.ly(v,u,t,s,r,q,x.r,w)},
bcu(d){var x=null
return this.ID(x,d,x,x,x,x)},
bcF(d){var x=null
return this.ID(x,x,x,x,d,x)},
bcA(d){var x=null
return this.ID(x,x,x,d,x,x)},
bcy(d){var x=null
return this.ID(x,x,d,x,x,x)},
bct(d){var x=null
return this.ID(d,x,x,x,x,x)},
bcH(d){var x=null
return this.ID(x,x,x,x,x,d)},
adf(d,e,f,g,h){return this.ID(d,e,f,g,h,null)},
a0a(d,e,f,g){return this.ID(null,d,e,f,g,null)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.ly&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bu(e.w,w.w)
else x=!0
return x},
ga7(d){var x=this,w=x.w
if(w==null)w=null
else w=B.d1(w)
return B.aJ(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.dT5.prototype={}
A.dT6.prototype={}
var z=a.updateTypes(["A(LD?)","aj(m8)","r(m8)"])
A.m3O.prototype={
$1(d){return new B.p(1-Math.sin(d),1-Math.cos(d))},
$S:252}
A.m3P.prototype={
$1(d){return new B.p(-Math.cos(d),Math.sin(d))},
$S:252}
A.m3Q.prototype={
$1(d){return new B.p(Math.cos(d),Math.sin(d))},
$S:252}
A.m3R.prototype={
$1(d){return new B.p(-Math.sin(d),Math.cos(d))},
$S:252}
A.m3S.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cj(e*d)/e},
$S:15}
A.h3n.prototype={
$1(d){return d==null},
$S:z+0}
A.h3j.prototype={
$1(d){return d==null||d===D.cb},
$S:z+0}
A.h3e.prototype={
$1(d){return A.evk(d)==null},
$S:1625}
A.h3i.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cv(d),w=0,v=0;v<6;++v){u=D.UO[v]
t=x.v(d,u.a)
if(t!==0)w+=t*A.oFU(u,e,f)}return w},
$S:721}
A.h3f.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:721}
A.h3h.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.fb(this.c.$3(d,x,e)),0))},
$S:1627}
A.h3g.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.aj(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.G(g,0,1)
if(g===0)return w
x=this.b
x=B.a_9(w,new B.aj(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1628}
A.h3d.prototype={
$1(d){var x=this,w=x.b
return x.a[w].av(0,D.e_e[w].bo(0,d.a*x.c)).av(0,D.dN3[w].bo(0,d.b*x.d))},
$S:288}
A.h3k.prototype={
$1(d){return d},
$S:449}
A.h3l.prototype={
$1(d){var x
if(d===E.b5||d===E.bb)x=C.as
else{x=this.a.hG(d)
x=new B.aj(x,x)}return x},
$S:z+1}
A.h3m.prototype={
$1(d){return d===E.bb?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.LD,B.fv)
v(B.d6,[A.m3O,A.m3P,A.m3Q,A.m3R,A.h3n,A.h3j,A.h3e,A.h3i,A.h3f,A.h3g,A.h3d,A.h3k,A.h3l,A.h3m])
v(B.dV,[A.m3S,A.h3h])
v(B.a8,[A.dT6,A.dT5])
w(A.cWq,A.dT6)
w(A.mk,B.d_)
w(A.ly,A.dT5)
x(A.dT5,B.by)
x(A.dT6,B.by)})()
B.cy(b.typeUniverse,JSON.parse('{"mk":{"d_":[],"eP":[]}}'))
var y=(function rtii(){var x=B.L
return{_:x("pE"),b:x("o<W<r>>"),g:x("o<p>"),v:x("o<eo>"),K:x("o<aj>"),U:x("o<m8>"),e:x("o<+(p,p,p,p)>"),s:x("o<l>"),n:x("o<r>"),m:x("o<LD?>"),H:x("W<r>"),i:x("js"),z:x("+(E,n2?,r)"),S:x("+(p,p,p,p)"),Q:x("rN")}})();(function constants(){var x=a.makeConstList
D.tW=new A.LD(2,"bevel")
D.cb=new A.LD(0,"round")
D.Dk=new B.dI([0,0,0,0])
D.dN3=x([C.kb,C.dk,F.Md,F.nZ],y.g)
D.oF=new A.LD(1,"continuous")
D.adP=new A.LD(3,"notch")
D.adQ=new A.LD(4,"step")
D.adR=new A.LD(5,"concave")
D.UO=x([D.cb,D.oF,D.tW,D.adP,D.adQ,D.adR],B.L("o<LD>"))
D.eiH=new B.p(0.72,0)
D.ej8=new B.p(0.44,0)
D.aT6=new B.p(0.22,0.22)
D.eG3=new B.dI([C.kb,D.eiH,D.ej8,D.aT6])
D.ehN=new B.p(0,0.44)
D.ei6=new B.p(0,0.72)
D.eG5=new B.dI([D.aT6,D.ehN,D.ei6,C.dk])
D.dT8=x([D.eG3,D.eG5],y.e)
D.e_e=x([C.dk,F.Md,F.nZ,C.kb],y.g)
D.tV=new A.ly(D.cb,4,8,12,16,28,null,null)
D.b_d=new B.dI([1,1,1,1])
D.eGc=new B.dI([C.L,C.L,C.L,C.L])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"p8C","o5P",()=>B.qr("RawCornerBorder paths"))})()};
(a=>{a["crziitapYUmKR1Xktk08zgncJNk="]=a.current})($__dart_deferred_initializers__);