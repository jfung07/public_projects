#include <R.h>
#include <Rmath.h>

double nrd(double *data, int *n){
	double sum = 0.0;
	double mean;
	double var = 0.0;
	int i;
	int j;
	for(i = 0; i < *n; i++){
		sum += data[i];
	}
	mean = sum / *n;
	for(j = 0; j < *n; j++){
		var += (data[j] - mean) * (data[j] - mean);
	}
	double sd = sqrt(var / (*n - 1.0));
	return 1.06 * sd * pow(*n, -0.2);
}

void kde2 (double *x, int *n, double *g, int *m, double *y)
/* x will be the vector of data of length n,
 g will be the vector of m gridpoints,
 and y will be a vector of length m, of estimations
 from gridpoint i to the n observations.
*/
{
	int i;
	int j;
	double a;
	double bw = nrd(x, n);
	for(i = 0; i < *m; i++){
		a = 0.0;
		for(j=0; j < *n; j++){
			a += exp(-0.5 * ((g[i] - x[j])/bw) * ((g[i] - x[j])/bw));
		}
		y[i] = (1.0 / (sqrt(2 * M_PI) * (*n) * bw)) * a;
	}
}
