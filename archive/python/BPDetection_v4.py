SCRIPT_NAME = "BPDetection_v4.py"
AUTHOR_NAME = "Mohsin Sheikh"
PROJECT_NAME= "Crack_Algorithm"

import cv2

class Strand:
	def __init__(self):
		self.points = []
		self.distance = 0

class ParentPoints:
	def __init__(self, row, col):
		self.row = row
		self.col = col
		self.parent = None

def detect_neighbour_points(image, current_node, visited_matrix): 
	temp_list = []
	count = 0
	row = current_node[0]
	col = current_node[1]
	for i in range(max(row - 1, 0), min(row + 2, image.shape[0])):
		for j in range(max(col - 1, 0), min(col + 2, image.shape[1])):
			if image[i][j] == 255 and not (i == row and j == col):
				count += 1
				if (not visited_matrix[i][j]):
					temp_list.append((i,j))
	return temp_list, count

def main():
	image = cv2.imread('Weird_crack.bmp', cv2.IMREAD_GRAYSCALE)
	end_points = [(486,249),(167,262),(77,374),(609,524),(56,578),(101,595),(618,779),(244,935),(371,978)]
	branch_points = [(258,356),(282,369),(167,371),(122,521),(566,545),(431,592),(399,851)]
	non_visited_points = end_points[:]
	visited_matrix = [[False for i in range(image.shape[1])] for j in range(image.shape[0])]
	parent_points = [] # collection of points which are neigbours of branch point
	
	strand_collection = []
	current_strand = None
	while non_visited_points:
		current_point = non_visited_points.pop()
		# print current_point
		# print "poped"
		if not visited_matrix[current_point[0]][current_point[1]]:
			visited_matrix[current_point[0]][current_point[1]] = True
			neighbour_points, count = detect_neighbour_points(image, current_point, visited_matrix)
			if count == 1:
				#case where we are starting from end points
				if current_strand is None:
					current_strand = Strand()
					strand_collection.append(current_strand)
					current_strand.points.append(current_point)
					non_visited_points.extend(neighbour_points)
				#case when we are ending towards 
				else:
					current_strand.points.append(current_point)
					# for j in current_strand.points:
					# 	print j
					current_strand = None
			if count > 2:
				branch_point_flag = False
				if current_point in branch_points:
					branch_point_flag = True
				#case when we are ending to branch point and the point is not branch point					
				if not branch_point_flag and current_strand is not None:
					current_strand.points.append(current_point)
					for i in neighbour_points:
						if i in branch_points:
							neighbour_points.remove(i)
							non_visited_points.extend(neighbour_points)
							non_visited_points.append(i)
							break
				#case when we are ending to branch point
				if branch_point_flag and current_strand is not None:
					current_strand.points.append(current_point)
					# for j in current_strand.points:
					# 	print j
					current_strand = None
					for i in neighbour_points:
						temp = ParentPoints(i[0], i[1])
						temp.parent = current_point
						parent_points.append(temp)
					non_visited_points.extend(neighbour_points)
				#case when new point is neighbour of branch point
				if not branch_point_flag and current_strand is None:
					for i in parent_points:
						if current_point[0] == i.row and current_point[1] == i.col:
							current_strand = Strand()
							strand_collection.append(current_strand)							
							current_strand.points.append(i.parent)
							current_strand.points.append(current_point)
							parent_points.remove(i)
							non_visited_points.extend(neighbour_points)

			if count == 2:
				#case when we are in straight line and not starting 
				if current_strand is not None:
					current_strand.points.append(current_point)
					non_visited_points.extend(neighbour_points)
				else:
					for i in parent_points:
						if current_point[0] == i.row and current_point[1] == i.col:
							current_strand = Strand()
							strand_collection.append(current_strand)							
							current_strand.points.append(i.parent)
							current_strand.points.append(current_point)
							parent_points.remove(i)
							non_visited_points.extend(neighbour_points)
	for i in strand_collection:
		print "Strand {}".format(i.points[0]) 
		for j in i.points:
			print j

if __name__ == "__main__":
	main()
