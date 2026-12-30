SCRIPT_NAME = "BPDetection_v5.py"
AUTHOR_NAME = "Mohsin Sheikh"
PROJECT_NAME= "Crack_Algorithm"

import cv2
import numpy as np
import h5py 

class Points:
	def __init__(self, row, col):
		self.row = row
		self.col = col
		self.parent = None
		self.starting_point = False
		#special_point: branch_point = 1; end_point = 2; normal_point = 0
		self.special_point = 0
		self.visited = False


class Strand:
	def __init__(self):
		self.points = []
		self.distance = 0
		self.start_point = None
		self.end_point = None

def detect_neighbour_points(image, current_node): 
	temp_list = []
	count = 0
	row = current_node.row
	col = current_node.col
	for i in range(max(row - 1, 0), min(row + 2, image.shape[0])):
		for j in range(max(col - 1, 0), min(col + 2, image.shape[1])):
			if (image[i][j] != 255) and (image[i][j] != 0):
				print image[i][j]
			if image[i][j] == 255 and not (i == row and j == col):
				count += 1
				temp_list.append((i,j))
	return temp_list, count

def get_points_matfile(input_file):
	branch_points = []
	end_points = []
	f = h5py.File(input_file,'r') 
	if 'branchPts' in f.keys():
		temp = f['branchPts']
		for i in range(temp.shape[1]):
			branch_points.append((int(temp[0][i])-1,int(temp[1][i])-1))
	if 'endPts' in f.keys():
		temp = f['endPts']
		for i in range(temp.shape[1]):
			end_points.append((int(temp[0][i])-1,int(temp[1][i])-1))
	return branch_points, end_points

def main():
	image = cv2.imread('Weirdest_crack_01.bmp', cv2.IMREAD_GRAYSCALE)
	cv2.imwrite('input_image.jpg',image)
	branch_points, end_points = get_points_matfile('Weirdest_crack_01.mat')
	# end_points = [(486,249),(167,262),(77,374),(609,524),(56,578),(101,595),(618,779),(244,935),(371,978)]
	# branch_points = [(258,356),(282,369),(167,371),(122,521),(566,545),(431,592),(399,851)]
	# end_points = [(0,4),(3,5),(5,0),(0,0)]
	# branch_points = [(3,2),(1,2)]
	# image = np.zeros((6,6), dtype = np.uint8)
	# image[0][4] = 1; image[1][3] = 1; image[1][2] = 1; image[1][1] = 1; image[0][0] = 1; image[2][2] = 1; image[3][2] = 1; image[3][4] = 1; image[3][5] = 1; image[4][1] = 1; image[5][0] = 1; image[4][3] = 1;
	strand_collection = []
	points_collection = {}
	current_strand = None
	non_visited_points = branch_points[:]
	non_visited_points.extend(end_points)
	temp = []
	temp.extend(branch_points)
	for i in temp:
		temp_reference = Points(i[0], i[1])
		points_collection[i] = temp_reference
		temp_reference.special_point = 1
	temp = []
	temp.extend(end_points)
	for i in temp:
		temp_reference = Points(i[0], i[1])
		points_collection[i] = temp_reference
		temp_reference.special_point = 2

	while non_visited_points:
		current_point = non_visited_points.pop()
		#print current_point
		if not (current_point in points_collection):
			temp = Points(current_point[0], current_point[1])
			points_collection[current_point] = temp
		current_point_reference = points_collection.get(current_point)
		if not (points_collection.get(current_point).visited):
			current_point_reference.visited = True
			neighbour_points, count = detect_neighbour_points(image, current_point_reference)
			non_visited_neighbour_points = []
			for i in neighbour_points:
				if not (i in points_collection):
					temp = Points(i[0], i[1])
					points_collection[i] = temp
				if not points_collection.get(i).visited:
					non_visited_neighbour_points.append(i)
			#case when we are at endpoint 
			if count == 1:
				#case when we reach end point from branch point
				if not non_visited_neighbour_points and current_strand is not None:
					# try:
					current_strand.points.append(current_point)
					current_strand = None
					# except:
					# 	print current_point
					# 	exit(0)
				#case when we reach an endpoint and it has neighbour as branch point which is already visited
				elif not non_visited_neighbour_points and current_strand is None:
					current_strand = Strand()
					current_strand.points.append(current_point)
					strand_collection.append(current_strand)
					# try:
					# 	if current_strand is None or current_strand.points[0] is None:
					# 		print "Moss1"
					# except:
					# 	print "got you"
					# 	print current_point
					
					for i in neighbour_points:
						if points_collection.get(i).special_point == 1:
							current_strand.points.append(i)
							current_strand = None
							break
				#case when we start at endpoint
				else:
					current_strand = Strand()
					current_strand.points.append(current_point)
					# if current_strand is None or current_strand.points[0] is None:
					# 	print "hello2"
					strand_collection.append(current_strand)
					non_visited_points.extend(non_visited_neighbour_points)
			#case when we are at middle of path
			if count == 2:
				#case when we are starting from a point with 2 neighbours. One of them would be definately a branch point
				if non_visited_neighbour_points and current_strand is None:
					current_strand = Strand()
					current_strand.points.append(current_point_reference.parent)
					current_strand.points.append(current_point)
					# if current_strand is None or current_strand.points[0] is None:
					# 	print "hello3"
					# 	print current_strand.points
					strand_collection.append(current_strand)
					#case current point is neighbour of branch point and the other neighbour is also branch point neighbour
					for i in non_visited_neighbour_points:
						if points_collection.get(i).starting_point and points_collection.get(i).parent == current_point_reference.parent:
							current_strand = None							
							non_visited_points.extend(non_visited_neighbour_points)
						else:
							non_visited_neighbour_points.remove(i)
							non_visited_points.extend(non_visited_neighbour_points)
							non_visited_points.append(i)
					# if current_point == (139, 411):
					# 	print non_visited_neighbour_points
				#case when we are at middle of path
				elif non_visited_neighbour_points and current_strand is not None:
					current_strand.points.append(current_point)
					non_visited_points.extend(non_visited_neighbour_points)
					#case when branch point is exactly after the endpoint. Thus we have 2 neighbours which are not visited 
					if len(non_visited_neighbour_points) == 2:
						for i in neighbour_points:
							if i in branch_points:
								non_visited_neighbour_points.remove(i)
								non_visited_points.extend(non_visited_neighbour_points)
								non_visited_points.append(i)
								break
				#case current point is neighbour of branch point and branch point is already visited
				elif not non_visited_neighbour_points and current_strand is not None:
					#one of the neighbour is a branch point
					for i in neighbour_points:
						if i in branch_points:
								current_point_reference.parent = i
								current_strand.points.append(i)
								current_strand = None
								break
				#case when 2 neighbours are in 
			if count > 2:
				#case current_point is branch_point and part of the strand
				if current_point_reference.special_point == 1 and current_strand is not None:
					current_strand.points.append(current_point)
					for i in neighbour_points:
						temp_reference = points_collection.get(i)
						temp_reference.starting_point = True
						temp_reference.parent = current_point
					current_strand = None
					non_visited_points.extend(non_visited_neighbour_points)
				#case current_point is branch_point and starting point of the strand
				elif current_point_reference.special_point == 1 and current_strand is None:
					current_strand = Strand()
					current_strand.points.append(current_point)
					# try:
					# 	if current_strand is None or current_strand.points[0] is None:
					# 		print "Moss4"
					# except:
					# 	print "got you5"
					# 	print current_point
					strand_collection.append(current_strand)
					for i in neighbour_points:
						temp_reference = points_collection.get(i)
						temp_reference.starting_point = True
						temp_reference.parent = current_point
					non_visited_points.extend(non_visited_neighbour_points)
				#case current_point is not branch_point and start of the strand
				elif current_point_reference.special_point != 1 and current_strand is None:
					current_strand = Strand()
					current_strand.points.append(current_point_reference.parent)
					# if current_strand is None or current_strand.points[0] is None:
					# 	print "hello6"
					# 	print current_point
					strand_collection.append(current_strand)
					current_strand.points.append(current_point)
					temp_branch_neighbours = []
					temp_non_branch_neighbours = []
					temp_branch_points = []
					for i in non_visited_neighbour_points:
						if points_collection.get(i).starting_point:
							temp_branch_neighbours.append(i)
						elif i in branch_points:
							temp_branch_points.append(i)
						else:
							temp_non_branch_neighbours.append(i)
					non_visited_points.extend(temp_branch_neighbours)
					non_visited_points.extend(temp_non_branch_neighbours)
					non_visited_points.extend(temp_branch_points)
					#case when all branch points are visited and single point is left unvisited
					if not non_visited_neighbour_points:
						for i in neighbour_points:
							if points_collection.get(i).special_point == 1 and i != current_point_reference.parent:
								current_strand.points.append(i)
								current_strand = None
								break
				#case current_point is not branch_point and it is end of strand
				elif current_point_reference.special_point != 1 and current_strand is not None:					
					# if current_point == (437, 299):
					# 	print non_visited_points
					current_strand.points.append(current_point)
					#case neighbour branch point is not visited
					branch_point_visited_flag = False
					for i in non_visited_neighbour_points:
						if i in branch_points:
							branch_point_visited_flag = True
							non_visited_neighbour_points.remove(i)
							non_visited_points.extend(non_visited_neighbour_points)
							non_visited_points.append(i)
							break
					#case neighbour branch point is visited
					#case current point has a neighbour which is not connected to branch point
					starting_point_neighbour_flag = False
					if not branch_point_visited_flag:
						for i in non_visited_neighbour_points:
							if not points_collection.get(i).starting_point:
								starting_point_neighbour_flag = True
								non_visited_neighbour_points.remove(i)
								non_visited_points.extend(non_visited_neighbour_points)
								non_visited_points.append(i)
								break
					#case when parent_point is defined for current point
					if not branch_point_visited_flag and current_point_reference.parent is not None and not starting_point_neighbour_flag:
						current_strand.points.append(current_point_reference.parent)
						current_strand = None
						non_visited_points.extend(non_visited_neighbour_points)
					#case parent point is not defined for current point
					elif not branch_point_visited_flag and current_point_reference.parent is None and not starting_point_neighbour_flag:
						non_visited_points.extend(non_visited_neighbour_points)
						for i in neighbour_points:
							temp_reference = points_collection.get(i)
							if temp_reference.parent is not None:
								if temp_reference.visited:
									current_strand.points.append(i)
									current_strand.points.append(temp_reference.parent)
									current_strand = None
								else:
									non_visited_neighbour_points.remove(i)
									non_visited_points.extend(non_visited_neighbour_points)
									non_visited_points.append(i)
								break
	adjacency_graph = {}
	# print strand_collection[0].points
	for i in strand_collection:
		if i.points[0] in adjacency_graph:
			adjacency_graph[i.points[0]].append(i.points[len(i.points)-1])
		else:
			adjacency_graph[i.points[0]] = [i.points[len(i.points)-1]]
		if i.points[len(i.points)-1] in adjacency_graph:
			adjacency_graph[i.points[len(i.points)-1]].append(i.points[len(i.points)-1])
		else:
			adjacency_graph[i.points[len(i.points)-1]] = [i.points[0]]
	# for key in adjacency_graph.keys():
	# 	print key,adjacency_graph[key]
	adjacency_graph_without_duplicates = {}
	for i in adjacency_graph.keys():
		adjacency_graph_without_duplicates[i] = []
		for j in adjacency_graph[i]:
			if i is not j:
				adjacency_graph_without_duplicates[i].append(j)
	for key in adjacency_graph_without_duplicates.keys():
		print key,adjacency_graph_without_duplicates[key]

	output_image = np.zeros(image.shape, dtype = np.uint8)
	for i in strand_collection:
		# print "Strand {}".format(i.points[0]) 
		for j in i.points:
			# print j
			output_image[j[0]][j[1]] = 255
	cv2.imwrite('output_image.jpg',output_image)

if __name__ == "__main__":
	main()	





